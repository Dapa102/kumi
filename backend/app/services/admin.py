"""Admin console use-cases: statistics, moderation, and master data.

Every function here assumes the caller has already been authorised via
``get_current_admin``. The service layer still applies defensive checks such as
preventing an admin from removing their own access or deleting the last active
admin.
"""

from datetime import timedelta

from sqlalchemy import delete, func, or_, select
from sqlalchemy.orm import Session

from app.models import (
    Achievement,
    KumiDialog,
    Task,
    User,
    UserAchievement,
    utcnow,
)
from app.schemas import (
    AdminAchievementCreate,
    AdminAchievementUpdate,
    AdminDialogCreate,
    AdminDialogUpdate,
    AdminOverview,
    AdminStats,
    AdminTaskList,
    AdminTaskOut,
    AdminUserDetail,
    AdminUserList,
    AdminUserOut,
    AdminUserUpdate,
)
from app.services.errors import ConflictError, ForbiddenError, NotFoundError
from app.services.gamification import recalculate_streak
from app.services.security import hash_password, verify_password
from app.timezone import local_day_bounds_utc, local_today


def _count(db: Session, stmt) -> int:
    return int(db.scalar(stmt) or 0)


def _task_count_subqueries():
    total = (
        select(func.count(Task.id)).where(Task.user_id == User.id).correlate(User).scalar_subquery()
    )
    completed = (
        select(func.count(Task.id))
        .where(Task.user_id == User.id, Task.is_completed.is_(True))
        .correlate(User)
        .scalar_subquery()
    )
    return total, completed


def _to_admin_user(user: User, total_tasks: int, completed_tasks: int) -> AdminUserOut:
    return AdminUserOut(
        id=user.id,
        email=user.email,
        name=user.name,
        picture_url=user.picture_url,
        role=user.role,
        is_active=user.is_active,
        current_streak=user.current_streak,
        created_at=user.created_at,
        last_login_at=user.last_login_at,
        total_tasks=total_tasks,
        completed_tasks=completed_tasks,
    )


def _to_admin_task(task: Task, user: User) -> AdminTaskOut:
    return AdminTaskOut(
        id=task.id,
        user_id=task.user_id,
        user_email=user.email,
        user_name=user.name,
        title=task.title,
        description=task.description,
        due_time=task.due_time,
        is_completed=task.is_completed,
        completed_at=task.completed_at,
        created_at=task.created_at,
        updated_at=task.updated_at,
    )


def build_stats(db: Session, tz_offset_minutes: int) -> AdminStats:
    now = utcnow()
    week_ago = now - timedelta(days=7)
    today = local_today(tz_offset_minutes)
    day_start, day_end = local_day_bounds_utc(today, tz_offset_minutes)

    total_users = _count(db, select(func.count(User.id)))
    active_users = _count(db, select(func.count(User.id)).where(User.is_active.is_(True)))
    admin_users = _count(db, select(func.count(User.id)).where(User.role == "admin"))
    new_users_7d = _count(db, select(func.count(User.id)).where(User.created_at >= week_ago))
    active_users_7d = _count(db, select(func.count(User.id)).where(User.last_login_at >= week_ago))

    total_tasks = _count(db, select(func.count(Task.id)))
    completed_tasks = _count(db, select(func.count(Task.id)).where(Task.is_completed.is_(True)))
    pending_tasks = max(total_tasks - completed_tasks, 0)
    completion_rate = round(completed_tasks / total_tasks, 2) if total_tasks else 0.0
    completed_today = _count(
        db,
        select(func.count(Task.id)).where(
            Task.completed_at.is_not(None),
            Task.completed_at >= day_start,
            Task.completed_at < day_end,
        ),
    )

    return AdminStats(
        total_users=total_users,
        active_users=active_users,
        admin_users=admin_users,
        new_users_7d=new_users_7d,
        active_users_7d=active_users_7d,
        total_tasks=total_tasks,
        completed_tasks=completed_tasks,
        pending_tasks=pending_tasks,
        completion_rate=completion_rate,
        completed_today=completed_today,
        total_achievements=_count(db, select(func.count(Achievement.id))),
        total_dialogs=_count(db, select(func.count(KumiDialog.id))),
    )


def list_users(
    db: Session,
    *,
    query: str | None = None,
    role: str | None = None,
    is_active: bool | None = None,
    limit: int = 20,
    offset: int = 0,
) -> AdminUserList:
    conditions = []
    if query:
        needle = f"%{query.strip().lower()}%"
        conditions.append(
            or_(
                func.lower(User.email).like(needle),
                func.lower(User.name).like(needle),
            )
        )
    if role:
        conditions.append(User.role == role)
    if is_active is not None:
        conditions.append(User.is_active.is_(is_active))

    total = _count(db, select(func.count(User.id)).where(*conditions))

    total_tasks, completed_tasks = _task_count_subqueries()
    rows = db.execute(
        select(
            User,
            total_tasks.label("total_tasks"),
            completed_tasks.label("completed_tasks"),
        )
        .where(*conditions)
        .order_by(User.created_at.desc(), User.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()

    return AdminUserList(
        items=[
            _to_admin_user(user, int(total or 0), int(completed or 0))
            for user, total, completed in rows
        ],
        total=total,
    )


def _load_user(db: Session, user_id: int) -> tuple[User, int, int]:
    total_tasks, completed_tasks = _task_count_subqueries()
    row = db.execute(
        select(
            User,
            total_tasks.label("total_tasks"),
            completed_tasks.label("completed_tasks"),
        ).where(User.id == user_id)
    ).first()
    if row is None:
        raise NotFoundError("Pengguna tidak ditemukan.")
    user, total, completed = row
    return user, int(total or 0), int(completed or 0)


def get_user_detail(db: Session, user_id: int) -> AdminUserDetail:
    user, total_tasks, completed_tasks = _load_user(db, user_id)
    recent_tasks = db.scalars(
        select(Task)
        .where(Task.user_id == user.id)
        .order_by(Task.created_at.desc(), Task.id.desc())
        .limit(10)
    ).all()

    base = _to_admin_user(user, total_tasks, completed_tasks)
    return AdminUserDetail(
        **base.model_dump(),
        recent_tasks=[_to_admin_task(task, user) for task in recent_tasks],
    )


def update_user(
    db: Session,
    *,
    acting_admin: User,
    user_id: int,
    payload: AdminUserUpdate,
) -> AdminUserOut:
    user, total_tasks, completed_tasks = _load_user(db, user_id)

    removing_admin = user.role == "admin" and (payload.role == "user" or payload.is_active is False)
    if removing_admin:
        if user.id == acting_admin.id:
            raise ForbiddenError("Tidak dapat menurunkan atau menonaktifkan akun sendiri.")
        active_admins = _count(
            db,
            select(func.count(User.id)).where(User.role == "admin", User.is_active.is_(True)),
        )
        if active_admins <= 1:
            raise ForbiddenError("Minimal satu admin aktif harus tetap tersedia.")

    if payload.role is not None:
        user.role = payload.role
    if payload.is_active is not None:
        user.is_active = payload.is_active

    db.commit()
    db.refresh(user)
    return _to_admin_user(user, total_tasks, completed_tasks)


def list_tasks(
    db: Session,
    *,
    query: str | None = None,
    status: str = "all",
    user_id: int | None = None,
    limit: int = 20,
    offset: int = 0,
) -> AdminTaskList:
    conditions = []
    if query:
        needle = f"%{query.strip().lower()}%"
        conditions.append(
            or_(
                func.lower(Task.title).like(needle),
                func.lower(User.email).like(needle),
                func.lower(User.name).like(needle),
            )
        )
    if status == "pending":
        conditions.append(Task.is_completed.is_(False))
    elif status == "completed":
        conditions.append(Task.is_completed.is_(True))
    if user_id is not None:
        conditions.append(Task.user_id == user_id)

    base = select(Task).join(User, Task.user_id == User.id)
    total = _count(
        db,
        select(func.count(Task.id))
        .select_from(Task)
        .join(User, Task.user_id == User.id)
        .where(*conditions),
    )
    rows = db.execute(
        base.where(*conditions)
        .add_columns(User)
        .order_by(Task.created_at.desc(), Task.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()

    return AdminTaskList(
        items=[_to_admin_task(task, user) for task, user in rows],
        total=total,
    )


def delete_task(db: Session, *, task_id: int, tz_offset_minutes: int = 0) -> None:
    task = db.get(Task, task_id)
    if task is None:
        raise NotFoundError("Tugas tidak ditemukan.")
    user = db.get(User, task.user_id)
    was_completed = task.is_completed

    db.delete(task)
    db.flush()
    if was_completed and user is not None:
        recalculate_streak(db, user, tz_offset_minutes=tz_offset_minutes)
    db.commit()


def build_overview(db: Session, tz_offset_minutes: int) -> AdminOverview:
    return AdminOverview(
        stats=build_stats(db, tz_offset_minutes),
        recent_users=list_users(db, limit=5).items,
        recent_tasks=list_tasks(db, limit=5).items,
    )


def _get_achievement(db: Session, achievement_id: int) -> Achievement:
    record = db.get(Achievement, achievement_id)
    if record is None:
        raise NotFoundError("Badge tidak ditemukan.")
    return record


def list_achievements(db: Session) -> list[Achievement]:
    return list(db.scalars(select(Achievement).order_by(Achievement.id)).all())


def create_achievement(db: Session, payload: AdminAchievementCreate) -> Achievement:
    if db.scalar(select(Achievement.id).where(Achievement.code == payload.code)):
        raise ConflictError("Kode badge sudah digunakan.")
    record = Achievement(
        code=payload.code,
        name=payload.name,
        description=payload.description,
        icon=payload.icon,
        criteria_type=payload.criteria_type,
        criteria_value=payload.criteria_value,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def update_achievement(
    db: Session, achievement_id: int, payload: AdminAchievementUpdate
) -> Achievement:
    record = _get_achievement(db, achievement_id)
    duplicate = db.scalar(
        select(Achievement.id).where(
            Achievement.code == payload.code, Achievement.id != achievement_id
        )
    )
    if duplicate:
        raise ConflictError("Kode badge sudah digunakan.")

    record.code = payload.code
    record.name = payload.name
    record.description = payload.description
    record.icon = payload.icon
    record.criteria_type = payload.criteria_type
    record.criteria_value = payload.criteria_value
    db.commit()
    db.refresh(record)
    return record


def delete_achievement(db: Session, achievement_id: int) -> None:
    record = _get_achievement(db, achievement_id)
    # Explicit cleanup keeps SQLite (used by tests) consistent with the
    # ON DELETE CASCADE used by MariaDB.
    db.execute(delete(UserAchievement).where(UserAchievement.achievement_id == achievement_id))
    db.delete(record)
    db.commit()


def _get_dialog(db: Session, dialog_id: int) -> KumiDialog:
    record = db.get(KumiDialog, dialog_id)
    if record is None:
        raise NotFoundError("Dialog tidak ditemukan.")
    return record


def list_dialogs(db: Session) -> list[KumiDialog]:
    return list(db.scalars(select(KumiDialog).order_by(KumiDialog.id)).all())


def create_dialog(db: Session, payload: AdminDialogCreate) -> KumiDialog:
    record = KumiDialog(
        context=payload.context,
        text=payload.text,
        is_active=payload.is_active,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def update_dialog(db: Session, dialog_id: int, payload: AdminDialogUpdate) -> KumiDialog:
    record = _get_dialog(db, dialog_id)
    record.context = payload.context
    record.text = payload.text
    record.is_active = payload.is_active
    db.commit()
    db.refresh(record)
    return record


def delete_dialog(db: Session, dialog_id: int) -> None:
    record = _get_dialog(db, dialog_id)
    db.delete(record)
    db.commit()


def ensure_admin_user(db: Session, *, email: str, password: str, name: str) -> User:
    """Create or promote the configured bootstrap admin.

    Running this on every startup is idempotent. The password hash is only
    rewritten when the configured password no longer matches, so rotating
    ``ADMIN_PASSWORD`` in the environment takes effect on the next restart.
    """
    normalized_email = email.strip().lower()
    user = db.scalar(select(User).where(User.email == normalized_email))

    if user is None:
        user = User(
            email=normalized_email,
            name=name.strip() or "Admin Kumi",
            password_hash=hash_password(password),
            role="admin",
            is_active=True,
        )
        db.add(user)
    else:
        user.role = "admin"
        user.is_active = True
        if not user.password_hash or not verify_password(password, user.password_hash):
            user.password_hash = hash_password(password)

    db.commit()
    db.refresh(user)
    return user

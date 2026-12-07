"""Task use-cases shared by the REST router and GraphQL resolvers."""

from datetime import UTC, date, datetime

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.models import Task, User, utcnow
from app.schemas import (
    EarnedAchievement,
    GamificationResult,
    TaskComplete,
    TaskCompleteResponse,
    TaskCreate,
    TaskList,
    TaskOut,
    TaskUpdate,
)
from app.services.errors import NotFoundError, ValidationError
from app.services.gamification import evaluate_achievements, recalculate_streak
from app.timezone import local_day_bounds_utc


def to_utc_naive(value: datetime) -> datetime:
    """Normalize incoming datetimes to naive UTC, which is what the DB stores."""
    if value.tzinfo is None:
        return value
    return value.astimezone(UTC).replace(tzinfo=None)


def _reject_past_due(due: datetime) -> None:
    if due <= utcnow():
        raise ValidationError(fields={"due_time": "Tenggat harus di masa depan"})


def get_owned_task(db: Session, user_id: int, task_id: int) -> Task:
    task = db.scalar(select(Task).where(Task.id == task_id, Task.user_id == user_id))
    if task is None:
        raise NotFoundError("Tugas tidak ditemukan.")
    return task


def list_tasks(
    db: Session,
    user_id: int,
    *,
    date_filter: date | None = None,
    status: str = "all",
    limit: int = 50,
    offset: int = 0,
    tz_offset_minutes: int = 0,
) -> TaskList:
    conditions = [Task.user_id == user_id]

    if date_filter is not None:
        start, end = local_day_bounds_utc(date_filter, tz_offset_minutes)
        conditions.append(Task.due_time >= start)
        conditions.append(Task.due_time < end)

    if status == "pending":
        conditions.append(Task.is_completed.is_(False))
    elif status == "completed":
        conditions.append(Task.is_completed.is_(True))

    total = db.scalar(select(func.count(Task.id)).where(*conditions)) or 0
    items = db.scalars(
        select(Task)
        .where(*conditions)
        .order_by(Task.due_time.asc(), Task.id.asc())
        .limit(limit)
        .offset(offset)
    ).all()

    return TaskList(items=[TaskOut.model_validate(task) for task in items], total=total)


def create_task(db: Session, user: User, payload: TaskCreate) -> TaskOut:
    due = to_utc_naive(payload.due_time)
    _reject_past_due(due)

    task = Task(
        user_id=user.id,
        title=payload.title,
        description=payload.description,
        due_time=due,
    )
    db.add(task)
    db.commit()
    db.refresh(task)
    return TaskOut.model_validate(task)


def get_task(db: Session, user: User, task_id: int) -> TaskOut:
    return TaskOut.model_validate(get_owned_task(db, user.id, task_id))


def update_task(db: Session, user: User, task_id: int, payload: TaskUpdate) -> TaskOut:
    task = get_owned_task(db, user.id, task_id)

    due = to_utc_naive(payload.due_time)
    # Only validate when the due time actually changes. This lets a user fix the
    # title of an overdue task without having to invent a new deadline.
    if not task.is_completed and due != task.due_time:
        _reject_past_due(due)

    task.title = payload.title
    task.description = payload.description
    task.due_time = due
    task.updated_at = utcnow()
    db.commit()
    db.refresh(task)
    return TaskOut.model_validate(task)


def delete_task(db: Session, user: User, task_id: int, *, tz_offset_minutes: int = 0) -> None:
    task = get_owned_task(db, user.id, task_id)
    was_completed = task.is_completed
    db.delete(task)
    db.flush()

    if was_completed:
        recalculate_streak(db, user, tz_offset_minutes=tz_offset_minutes)

    db.commit()


def complete_task(
    db: Session,
    user: User,
    task_id: int,
    payload: TaskComplete | None = None,
    *,
    tz_offset_minutes: int = 0,
) -> TaskCompleteResponse:
    task = get_owned_task(db, user.id, task_id)

    target = (
        payload.is_completed
        if payload and payload.is_completed is not None
        else not task.is_completed
    )

    if target:
        task.is_completed = True
        if task.completed_at is None:
            task.completed_at = utcnow()
    else:
        task.is_completed = False
        task.completed_at = None

    task.updated_at = utcnow()
    db.flush()

    previous_streak = user.current_streak
    recalculate_streak(db, user, tz_offset_minutes=tz_offset_minutes)
    awarded = evaluate_achievements(db, user)

    db.commit()
    db.refresh(task)
    db.refresh(user)

    return TaskCompleteResponse(
        **TaskOut.model_validate(task).model_dump(),
        gamification=GamificationResult(
            current_streak=user.current_streak,
            streak_increased=user.current_streak > previous_streak,
            new_achievements=[
                EarnedAchievement(
                    id=achievement.id,
                    code=achievement.code,
                    name=achievement.name,
                    description=achievement.description,
                    icon=achievement.icon,
                    earned_at=earned_at,
                )
                for achievement, earned_at in awarded
            ],
        ),
    )

"""Profile and statistics use-cases shared by REST and GraphQL."""

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.models import Task, User
from app.schemas import UserProfile, UserStats, UserUpdate
from app.services.gamification import evaluate_achievements, recalculate_streak
from app.timezone import local_day_bounds_utc, local_today


def build_profile(db: Session, user: User, tz_offset_minutes: int) -> UserProfile:
    total_tasks = db.scalar(select(func.count(Task.id)).where(Task.user_id == user.id)) or 0
    completed_tasks = (
        db.scalar(
            select(func.count(Task.id)).where(Task.user_id == user.id, Task.is_completed.is_(True))
        )
        or 0
    )

    today = local_today(tz_offset_minutes)
    streak_changed = recalculate_streak(db, user, today=today, tz_offset_minutes=tz_offset_minutes)
    awarded = evaluate_achievements(db, user)
    # Only write when something actually changed. Reading the home/profile
    # screen should not commit on every request.
    if streak_changed or awarded:
        db.commit()
        db.refresh(user)

    day_start, day_end = local_day_bounds_utc(today, tz_offset_minutes)
    completed_today = (
        db.scalar(
            select(func.count(Task.id)).where(
                Task.user_id == user.id,
                Task.completed_at.is_not(None),
                Task.completed_at >= day_start,
                Task.completed_at < day_end,
            )
        )
        or 0
    )

    rate = round(completed_tasks / total_tasks, 2) if total_tasks else 0.0

    return UserProfile(
        id=user.id,
        email=user.email,
        name=user.name,
        picture_url=user.picture_url,
        role=user.role,
        current_streak=user.current_streak,
        last_completed_date=user.last_completed_date,
        created_at=user.created_at,
        stats=UserStats(
            total_tasks=total_tasks,
            completed_tasks=completed_tasks,
            completed_today=completed_today,
            completion_rate=rate,
        ),
    )


def update_profile(
    db: Session, user: User, payload: UserUpdate, tz_offset_minutes: int
) -> UserProfile:
    user.name = payload.name
    db.commit()
    db.refresh(user)
    return build_profile(db, user, tz_offset_minutes)

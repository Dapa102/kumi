"""Achievement listing shared by REST and GraphQL."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import Achievement, User, UserAchievement
from app.schemas import AchievementList, AchievementWithStatus
from app.services.gamification import evaluate_achievements, recalculate_streak


def list_achievements(db: Session, user: User, *, tz_offset_minutes: int = 0) -> AchievementList:
    streak_changed = recalculate_streak(db, user, tz_offset_minutes=tz_offset_minutes)
    awarded = evaluate_achievements(db, user)
    if streak_changed or awarded:
        db.commit()

    earned_map = {
        row.achievement_id: row.earned_at
        for row in db.scalars(
            select(UserAchievement).where(UserAchievement.user_id == user.id)
        ).all()
    }

    achievements = db.scalars(select(Achievement).order_by(Achievement.id)).all()
    items = [
        AchievementWithStatus(
            id=achievement.id,
            code=achievement.code,
            name=achievement.name,
            description=achievement.description,
            icon=achievement.icon,
            earned=achievement.id in earned_map,
            earned_at=earned_map.get(achievement.id),
        )
        for achievement in achievements
    ]
    return AchievementList(items=items, total=len(items))

"""Strawberry type definitions for the Kumi GraphQL API."""

from datetime import UTC, date, datetime
from enum import Enum

import strawberry

from app.models import Task, User
from app.schemas import (
    AchievementList,
    AchievementWithStatus,
    AuthResponse,
    DialogOut,
    EarnedAchievement,
    TaskCompleteResponse,
    TaskList,
    TaskOut,
    UserProfile,
    UserPublic,
    UserStats,
)


def _serialize_datetime(value: datetime) -> str:
    if value.tzinfo is None:
        value = value.replace(tzinfo=UTC)
    return value.astimezone(UTC).isoformat().replace("+00:00", "Z")


def _parse_datetime(value: str) -> datetime:
    return datetime.fromisoformat(value.replace("Z", "+00:00"))


DateTimeZ = strawberry.scalar(
    name="DateTime",
    description="ISO 8601 UTC timestamp ending in Z.",
    serialize=_serialize_datetime,
    parse_value=_parse_datetime,
)


@strawberry.enum
class TaskStatus(Enum):
    ALL = "all"
    PENDING = "pending"
    COMPLETED = "completed"


@strawberry.enum
class DialogContext(Enum):
    MORNING = "morning"
    AFTERNOON = "afternoon"
    NIGHT = "night"
    TASK_DONE = "task_done"
    IDLE = "idle"


@strawberry.type
class UserStatsType:
    total_tasks: int
    completed_tasks: int
    completed_today: int
    completion_rate: float


@strawberry.type
class UserType:
    id: int
    email: str
    name: str
    picture_url: str | None
    role: str
    current_streak: int
    created_at: datetime


@strawberry.type
class UserProfileType(UserType):
    last_completed_date: date | None
    stats: UserStatsType


@strawberry.type
class TaskType:
    id: int
    title: str
    description: str | None
    due_time: datetime
    is_completed: bool
    completed_at: datetime | None
    created_at: datetime
    updated_at: datetime


@strawberry.type
class TaskListType:
    items: list[TaskType]
    total: int


@strawberry.type
class AchievementType:
    id: int
    code: str
    name: str
    description: str
    icon: str
    earned: bool
    earned_at: datetime | None


@strawberry.type
class AchievementListType:
    items: list[AchievementType]
    total: int


@strawberry.type
class EarnedAchievementType:
    id: int
    code: str
    name: str
    description: str
    icon: str
    earned_at: datetime


@strawberry.type
class GamificationType:
    current_streak: int
    streak_increased: bool
    new_achievements: list[EarnedAchievementType]


@strawberry.type
class TaskCompleteType:
    task: TaskType
    gamification: GamificationType


@strawberry.type
class DialogType:
    id: int
    context: str
    text: str


@strawberry.type
class AuthPayload:
    access_token: str
    token_type: str
    expires_in: int
    is_new_user: bool
    user: UserType


@strawberry.type
class DeleteTaskPayload:
    success: bool
    deleted_id: int


@strawberry.type
class HomeDashboardType:
    profile: UserProfileType
    tasks: TaskListType
    achievements: AchievementListType
    dialog: DialogType | None


# --- Converters -----------------------------------------------------------


def user_stats_to_type(stats: UserStats) -> UserStatsType:
    return UserStatsType(
        total_tasks=stats.total_tasks,
        completed_tasks=stats.completed_tasks,
        completed_today=stats.completed_today,
        completion_rate=stats.completion_rate,
    )


def user_public_to_type(user: UserPublic) -> UserType:
    return UserType(
        id=user.id,
        email=user.email,
        name=user.name,
        picture_url=user.picture_url,
        role=user.role,
        current_streak=user.current_streak,
        created_at=user.created_at,
    )


def user_model_to_type(user: User) -> UserType:
    return UserType(
        id=user.id,
        email=user.email,
        name=user.name,
        picture_url=user.picture_url,
        role=user.role,
        current_streak=user.current_streak,
        created_at=user.created_at,
    )


def profile_to_type(profile: UserProfile) -> UserProfileType:
    return UserProfileType(
        id=profile.id,
        email=profile.email,
        name=profile.name,
        picture_url=profile.picture_url,
        role=profile.role,
        current_streak=profile.current_streak,
        created_at=profile.created_at,
        last_completed_date=profile.last_completed_date,
        stats=user_stats_to_type(profile.stats),
    )


def task_to_type(task: TaskOut | Task) -> TaskType:
    return TaskType(
        id=task.id,
        title=task.title,
        description=task.description,
        due_time=task.due_time,
        is_completed=task.is_completed,
        completed_at=task.completed_at,
        created_at=task.created_at,
        updated_at=task.updated_at,
    )


def task_list_to_type(tasks: TaskList) -> TaskListType:
    return TaskListType(
        items=[task_to_type(task) for task in tasks.items],
        total=tasks.total,
    )


def achievement_to_type(achievement: AchievementWithStatus) -> AchievementType:
    return AchievementType(
        id=achievement.id,
        code=achievement.code,
        name=achievement.name,
        description=achievement.description,
        icon=achievement.icon,
        earned=achievement.earned,
        earned_at=achievement.earned_at,
    )


def achievement_list_to_type(achievements: AchievementList) -> AchievementListType:
    return AchievementListType(
        items=[achievement_to_type(item) for item in achievements.items],
        total=achievements.total,
    )


def earned_achievement_to_type(achievement: EarnedAchievement) -> EarnedAchievementType:
    return EarnedAchievementType(
        id=achievement.id,
        code=achievement.code,
        name=achievement.name,
        description=achievement.description,
        icon=achievement.icon,
        earned_at=achievement.earned_at,
    )


def task_complete_to_type(result: TaskCompleteResponse) -> TaskCompleteType:
    return TaskCompleteType(
        task=task_to_type(result),
        gamification=GamificationType(
            current_streak=result.gamification.current_streak,
            streak_increased=result.gamification.streak_increased,
            new_achievements=[
                earned_achievement_to_type(item) for item in result.gamification.new_achievements
            ],
        ),
    )


def dialog_to_type(dialog: DialogOut) -> DialogType:
    return DialogType(id=dialog.id, context=dialog.context, text=dialog.text)


def auth_to_type(result: AuthResponse) -> AuthPayload:
    return AuthPayload(
        access_token=result.access_token,
        token_type=result.token_type,
        expires_in=result.expires_in,
        is_new_user=result.is_new_user,
        user=user_public_to_type(result.user),
    )

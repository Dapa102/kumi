"""Schemas for the admin operations console (REST only)."""

from typing import Literal

from pydantic import BaseModel, EmailStr, Field, field_validator, model_validator

from app.schemas.common import DialogContext, ORMModel, UtcDateTime

AdminRole = Literal["user", "admin"]
AchievementCriteria = Literal["total_completed", "streak"]


class AdminStats(BaseModel):
    total_users: int
    active_users: int
    admin_users: int
    new_users_7d: int
    active_users_7d: int
    total_tasks: int
    completed_tasks: int
    pending_tasks: int
    completion_rate: float
    completed_today: int
    total_achievements: int
    total_dialogs: int


class AdminUserOut(ORMModel):
    id: int
    email: EmailStr
    name: str
    picture_url: str | None = None
    role: str
    is_active: bool
    current_streak: int
    created_at: UtcDateTime
    last_login_at: UtcDateTime | None = None
    total_tasks: int = 0
    completed_tasks: int = 0


class AdminUserList(BaseModel):
    items: list[AdminUserOut]
    total: int


class AdminTaskOut(BaseModel):
    id: int
    user_id: int
    user_email: EmailStr
    user_name: str
    title: str
    description: str | None = None
    due_time: UtcDateTime
    is_completed: bool
    completed_at: UtcDateTime | None = None
    created_at: UtcDateTime
    updated_at: UtcDateTime


class AdminTaskList(BaseModel):
    items: list[AdminTaskOut]
    total: int


class AdminUserDetail(AdminUserOut):
    recent_tasks: list[AdminTaskOut] = Field(default_factory=list)


class AdminOverview(BaseModel):
    stats: AdminStats
    recent_users: list[AdminUserOut]
    recent_tasks: list[AdminTaskOut]


class AdminUserUpdate(BaseModel):
    role: AdminRole | None = None
    is_active: bool | None = None

    @model_validator(mode="after")
    def at_least_one_change(self) -> "AdminUserUpdate":
        if self.role is None and self.is_active is None:
            raise ValueError("Kirim minimal satu perubahan.")
        return self


class AdminAchievementOut(ORMModel):
    id: int
    code: str
    name: str
    description: str
    icon: str
    criteria_type: str
    criteria_value: int
    created_at: UtcDateTime


class AdminAchievementCreate(BaseModel):
    code: str = Field(min_length=3, max_length=50, pattern=r"^[a-z0-9_]+$")
    name: str = Field(min_length=1, max_length=100)
    description: str = Field(min_length=1, max_length=255)
    icon: str = Field(min_length=1, max_length=50)
    criteria_type: AchievementCriteria
    criteria_value: int = Field(ge=1, le=1_000_000)

    @field_validator("code", "name", "description", "icon")
    @classmethod
    def strip_text(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Nilai tidak boleh kosong.")
        return cleaned


class AdminAchievementUpdate(AdminAchievementCreate):
    pass


class AdminDialogOut(ORMModel):
    id: int
    context: str
    text: str
    is_active: bool
    created_at: UtcDateTime


class AdminDialogCreate(BaseModel):
    context: DialogContext
    text: str = Field(min_length=1, max_length=255)
    is_active: bool = True

    @field_validator("text")
    @classmethod
    def text_not_blank(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Teks dialog wajib diisi.")
        return cleaned


class AdminDialogUpdate(AdminDialogCreate):
    pass

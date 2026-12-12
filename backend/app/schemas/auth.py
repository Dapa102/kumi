from pydantic import BaseModel, EmailStr, Field, field_validator

from app.schemas.common import ORMModel, UtcDateTime


class GoogleAuthRequest(BaseModel):
    id_token: str = Field(min_length=20, max_length=4096)


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    name: str = Field(min_length=1, max_length=100)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()

    @field_validator("name")
    @classmethod
    def normalize_name(cls, value: str) -> str:
        normalized = value.strip()
        if not normalized:
            raise ValueError("Nama wajib diisi.")
        return normalized


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class UserPublic(ORMModel):
    id: int
    email: EmailStr
    name: str
    picture_url: str | None = None
    role: str = "user"
    is_active: bool = True
    current_streak: int
    created_at: UtcDateTime


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int
    is_new_user: bool
    user: UserPublic

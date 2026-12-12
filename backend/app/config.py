from functools import lru_cache

from pydantic import EmailStr, TypeAdapter, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

_EMAIL_ADAPTER = TypeAdapter(EmailStr)


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Kumi API"
    app_version: str = "1.0.0"
    debug: bool = False

    database_url: str = "sqlite:///./kumi.db"
    jwt_secret: str = ""
    jwt_algorithm: str = "HS256"
    jwt_expire_days: int = 7

    google_client_id: str = ""
    cors_origins: str = "http://localhost:8080"

    # Bootstrap admin for the operations console. Leave empty to disable the
    # automatic provisioning. When set, the account is created (or promoted)
    # on startup and the configured password is enforced.
    admin_email: str = ""
    admin_password: str = ""
    admin_name: str = "Admin Kumi"

    # Seed achievements/dialogs on startup (idempotent). Disable in tests.
    auto_seed: bool = True

    # Run Alembic migrations on startup. Disable in tests, which manage their
    # own schema.
    auto_migrate: bool = True

    # Simple per-process rate limiting (requests per minute).
    rate_limit_per_minute: int = 120
    auth_rate_limit_per_minute: int = 10

    # Fallback offset in minutes when the client does not send X-Timezone-Offset.
    default_tz_offset_minutes: int = 0

    @model_validator(mode="after")
    def validate_jwt_secret(self) -> "Settings":
        if len(self.jwt_secret) < 32:
            raise ValueError(
                "JWT_SECRET wajib diisi minimal 32 karakter. "
                "Jalankan `openssl rand -hex 32` lalu isi di .env."
            )

        self.admin_email = self.admin_email.strip().lower()
        self.admin_name = self.admin_name.strip() or "Admin Kumi"
        if self.admin_email:
            try:
                _EMAIL_ADAPTER.validate_python(self.admin_email)
            except ValueError as exc:
                raise ValueError(
                    "ADMIN_EMAIL bukan alamat email yang valid. Gunakan domain "
                    "nyata (mis. admin@kumi.dev), bukan .local/.test."
                ) from exc
        if self.admin_email or self.admin_password:
            if not self.admin_email or not self.admin_password:
                raise ValueError(
                    "ADMIN_EMAIL dan ADMIN_PASSWORD harus diisi bersamaan "
                    "untuk mengaktifkan akun admin awal."
                )
            if len(self.admin_password) < 8:
                raise ValueError("ADMIN_PASSWORD minimal 8 karakter.")
            if len(self.admin_password) < 12 and not self.debug:
                raise ValueError(
                    "ADMIN_PASSWORD minimal 12 karakter. Kata sandi pendek "
                    "hanya diizinkan saat DEBUG=true untuk pengembangan."
                )
        return self


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()


def cors_origin_list() -> list[str]:
    """Parse comma separated origins. `*` allows all; empty disables CORS."""
    raw = settings.cors_origins.strip()
    if raw == "*":
        return ["*"]
    if raw == "":
        return []
    return [origin.strip() for origin in raw.split(",") if origin.strip()]

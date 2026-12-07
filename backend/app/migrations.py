"""Run Alembic migrations programmatically (used at API startup)."""

from pathlib import Path

from alembic.config import Config

from alembic import command
from app.config import settings


def run_migrations() -> None:
    backend_dir = Path(__file__).resolve().parents[1]
    config = Config(str(backend_dir / "alembic.ini"))
    config.set_main_option("script_location", str(backend_dir / "alembic"))
    # Alembic treats `%` as interpolation syntax.
    config.set_main_option("sqlalchemy.url", settings.database_url.replace("%", "%%"))
    command.upgrade(config, "head")

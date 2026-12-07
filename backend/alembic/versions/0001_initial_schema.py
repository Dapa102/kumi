"""initial schema

Creates the Kumi tables and upgrades databases created before email/password
authentication existed (adds ``users.password_hash`` and makes
``users.google_id`` nullable).

Revision ID: 0001_initial_schema
Revises:
Create Date: 2026-12-07
"""

from __future__ import annotations

from collections.abc import Sequence

import sqlalchemy as sa
from sqlalchemy import inspect

from alembic import op
from app import models  # noqa: F401  (registers all tables)
from app.database import Base

revision: str = "0001_initial_schema"
down_revision: str | None = None
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    bind = op.get_bind()
    inspector = inspect(bind)

    if not inspector.has_table("users"):
        # Fresh database: create the complete current schema.
        Base.metadata.create_all(bind=bind)
        return

    # Existing database created before password auth. Apply the delta first,
    # then make sure any newer tables exist as well.
    columns = {column["name"]: column for column in inspector.get_columns("users")}

    if "password_hash" not in columns:
        op.add_column(
            "users",
            sa.Column("password_hash", sa.String(length=255), nullable=True),
        )

    google_id = columns.get("google_id")
    if google_id is not None and not google_id["nullable"]:
        with op.batch_alter_table("users") as batch:
            batch.alter_column(
                "google_id",
                existing_type=sa.String(length=64),
                nullable=True,
            )

    Base.metadata.create_all(bind=bind)


def downgrade() -> None:
    Base.metadata.drop_all(bind=op.get_bind())

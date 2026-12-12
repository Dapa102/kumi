"""admin role, account status, and last login

Revision ID: 0002_admin_fields
Revises: 0001_initial_schema
Create Date: 2026-12-12
"""

from __future__ import annotations

from collections.abc import Sequence

import sqlalchemy as sa
from sqlalchemy import inspect

from alembic import op

revision: str = "0002_admin_fields"
down_revision: str | None = "0001_initial_schema"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    bind = op.get_bind()
    inspector = inspect(bind)
    if not inspector.has_table("users"):
        return

    columns = {column["name"] for column in inspector.get_columns("users")}

    with op.batch_alter_table("users") as batch:
        if "role" not in columns:
            batch.add_column(
                sa.Column("role", sa.String(length=20), nullable=False, server_default="user")
            )
        if "is_active" not in columns:
            batch.add_column(
                sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true())
            )
        if "last_login_at" not in columns:
            batch.add_column(sa.Column("last_login_at", sa.DateTime(), nullable=True))

    indexes = {index["name"] for index in inspect(bind).get_indexes("users")}
    if "ix_users_role" not in indexes:
        op.create_index("ix_users_role", "users", ["role"])


def downgrade() -> None:
    bind = op.get_bind()
    inspector = inspect(bind)
    if not inspector.has_table("users"):
        return

    indexes = {index["name"] for index in inspector.get_indexes("users")}
    if "ix_users_role" in indexes:
        op.drop_index("ix_users_role", table_name="users")

    columns = {column["name"] for column in inspect(bind).get_columns("users")}
    with op.batch_alter_table("users") as batch:
        if "last_login_at" in columns:
            batch.drop_column("last_login_at")
        if "is_active" in columns:
            batch.drop_column("is_active")
        if "role" in columns:
            batch.drop_column("role")

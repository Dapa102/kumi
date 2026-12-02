"""Kumi dialog selection shared by REST and GraphQL."""

import random
from datetime import timedelta

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import DIALOG_CONTEXTS, KumiDialog, User
from app.schemas import DialogOut
from app.services.errors import NotFoundError, ValidationError
from app.timezone import utcnow


def context_from_hour(hour: int) -> str:
    if 5 <= hour < 12:
        return "morning"
    if 12 <= hour < 18:
        return "afternoon"
    return "night"


def get_dialog(
    db: Session,
    user: User,
    *,
    context: str | None = None,
    exclude_id: int | None = None,
    tz_offset_minutes: int = 0,
) -> DialogOut:
    del user  # auth is required, dialog content is not user specific

    if context is None:
        local_hour = (utcnow() + timedelta(minutes=tz_offset_minutes)).hour
        context = context_from_hour(local_hour)

    if context not in DIALOG_CONTEXTS:
        raise ValidationError(
            fields={
                "context": "Nilai harus salah satu dari: " + ", ".join(DIALOG_CONTEXTS),
            }
        )

    candidates = db.scalars(
        select(KumiDialog).where(KumiDialog.context == context, KumiDialog.is_active.is_(True))
    ).all()

    if not candidates:
        raise NotFoundError("Dialog tidak tersedia.")

    if exclude_id is not None and len(candidates) > 1:
        candidates = [dialog for dialog in candidates if dialog.id != exclude_id]

    return DialogOut.model_validate(random.choice(candidates))

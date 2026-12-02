from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user
from app.models import User
from app.schemas import DialogOut
from app.services import dialog as dialog_service
from app.timezone import get_tz_offset_minutes

router = APIRouter(prefix="/api/v1/kumi", tags=["kumi"])


@router.get("/dialog", response_model=DialogOut)
def get_dialog(
    context: str | None = Query(default=None),
    exclude_id: int | None = Query(default=None, ge=1),
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DialogOut:
    return dialog_service.get_dialog(
        db,
        current_user,
        context=context,
        exclude_id=exclude_id,
        tz_offset_minutes=tz_offset,
    )

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user
from app.models import User
from app.schemas import AchievementList
from app.services import achievements as achievements_service
from app.timezone import get_tz_offset_minutes

router = APIRouter(prefix="/api/v1/achievements", tags=["achievements"])


@router.get("", response_model=AchievementList)
def list_achievements(
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AchievementList:
    return achievements_service.list_achievements(db, current_user, tz_offset_minutes=tz_offset)

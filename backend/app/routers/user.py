from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user
from app.models import User
from app.schemas import UserProfile, UserUpdate
from app.services import profile as profile_service
from app.timezone import get_tz_offset_minutes

router = APIRouter(prefix="/api/v1/user", tags=["user"])


@router.get("/profile", response_model=UserProfile)
def get_profile(
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserProfile:
    return profile_service.build_profile(db, current_user, tz_offset)


@router.put("/profile", response_model=UserProfile)
def update_profile(
    payload: UserUpdate,
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserProfile:
    return profile_service.update_profile(db, current_user, payload, tz_offset)

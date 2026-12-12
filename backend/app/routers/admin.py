"""Admin operations console REST API.

All routes require a JWT whose account has ``role == "admin"``. The operations
console in ``webapp/`` (Laravel) uses these endpoints; the mobile app never does.
"""

from typing import Literal

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_admin
from app.models import User
from app.schemas import (
    AdminAchievementCreate,
    AdminAchievementOut,
    AdminAchievementUpdate,
    AdminDialogCreate,
    AdminDialogOut,
    AdminDialogUpdate,
    AdminOverview,
    AdminTaskList,
    AdminUserDetail,
    AdminUserList,
    AdminUserOut,
    AdminUserUpdate,
)
from app.services import admin as admin_service
from app.timezone import get_tz_offset_minutes

router = APIRouter(prefix="/api/v1/admin", tags=["admin"])


@router.get("/overview", response_model=AdminOverview)
def overview(
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminOverview:
    return admin_service.build_overview(db, tz_offset)


@router.get("/users", response_model=AdminUserList)
def list_users(
    q: str | None = Query(default=None, max_length=100),
    role: Literal["user", "admin"] | None = Query(default=None),
    active: bool | None = Query(default=None),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminUserList:
    return admin_service.list_users(
        db,
        query=q,
        role=role,
        is_active=active,
        limit=limit,
        offset=offset,
    )


@router.get("/users/{user_id}", response_model=AdminUserDetail)
def get_user(
    user_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminUserDetail:
    return admin_service.get_user_detail(db, user_id)


@router.patch("/users/{user_id}", response_model=AdminUserOut)
def update_user(
    user_id: int,
    payload: AdminUserUpdate,
    db: Session = Depends(get_db),
    current_admin: User = Depends(get_current_admin),
) -> AdminUserOut:
    return admin_service.update_user(
        db,
        acting_admin=current_admin,
        user_id=user_id,
        payload=payload,
    )


@router.get("/tasks", response_model=AdminTaskList)
def list_tasks(
    q: str | None = Query(default=None, max_length=100),
    task_status: str = Query(default="all", alias="status", pattern="^(all|pending|completed)$"),
    user_id: int | None = Query(default=None, ge=1),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminTaskList:
    return admin_service.list_tasks(
        db,
        query=q,
        status=task_status,
        user_id=user_id,
        limit=limit,
        offset=offset,
    )


@router.delete("/tasks/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(
    task_id: int,
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> Response:
    admin_service.delete_task(db, task_id=task_id, tz_offset_minutes=tz_offset)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/achievements", response_model=list[AdminAchievementOut])
def list_achievements(
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> list[AdminAchievementOut]:
    return [
        AdminAchievementOut.model_validate(record) for record in admin_service.list_achievements(db)
    ]


@router.post(
    "/achievements",
    response_model=AdminAchievementOut,
    status_code=status.HTTP_201_CREATED,
)
def create_achievement(
    payload: AdminAchievementCreate,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminAchievementOut:
    return AdminAchievementOut.model_validate(admin_service.create_achievement(db, payload))


@router.put("/achievements/{achievement_id}", response_model=AdminAchievementOut)
def update_achievement(
    achievement_id: int,
    payload: AdminAchievementUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminAchievementOut:
    return AdminAchievementOut.model_validate(
        admin_service.update_achievement(db, achievement_id, payload)
    )


@router.delete("/achievements/{achievement_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_achievement(
    achievement_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> Response:
    admin_service.delete_achievement(db, achievement_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/dialogs", response_model=list[AdminDialogOut])
def list_dialogs(
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> list[AdminDialogOut]:
    return [AdminDialogOut.model_validate(record) for record in admin_service.list_dialogs(db)]


@router.post(
    "/dialogs",
    response_model=AdminDialogOut,
    status_code=status.HTTP_201_CREATED,
)
def create_dialog(
    payload: AdminDialogCreate,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminDialogOut:
    return AdminDialogOut.model_validate(admin_service.create_dialog(db, payload))


@router.put("/dialogs/{dialog_id}", response_model=AdminDialogOut)
def update_dialog(
    dialog_id: int,
    payload: AdminDialogUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> AdminDialogOut:
    return AdminDialogOut.model_validate(admin_service.update_dialog(db, dialog_id, payload))


@router.delete("/dialogs/{dialog_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_dialog(
    dialog_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(get_current_admin),
) -> Response:
    admin_service.delete_dialog(db, dialog_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)

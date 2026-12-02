from datetime import date

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user
from app.models import User
from app.schemas import (
    TaskComplete,
    TaskCompleteResponse,
    TaskCreate,
    TaskList,
    TaskOut,
    TaskUpdate,
)
from app.services import tasks as task_service
from app.timezone import get_tz_offset_minutes

router = APIRouter(prefix="/api/v1/tasks", tags=["tasks"])


@router.get("", response_model=TaskList)
def list_tasks(
    date_filter: date | None = Query(default=None, alias="date"),
    task_status: str = Query(default="all", alias="status", pattern="^(all|pending|completed)$"),
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TaskList:
    return task_service.list_tasks(
        db,
        current_user.id,
        date_filter=date_filter,
        status=task_status,
        limit=limit,
        offset=offset,
        tz_offset_minutes=tz_offset,
    )


@router.post("", response_model=TaskOut, status_code=status.HTTP_201_CREATED)
def create_task(
    payload: TaskCreate,
    response: Response,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TaskOut:
    task = task_service.create_task(db, current_user, payload)
    response.headers["Location"] = f"/api/v1/tasks/{task.id}"
    return task


@router.get("/{task_id}", response_model=TaskOut)
def get_task(
    task_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TaskOut:
    return task_service.get_task(db, current_user, task_id)


@router.put("/{task_id}", response_model=TaskOut)
def update_task(
    task_id: int,
    payload: TaskUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TaskOut:
    return task_service.update_task(db, current_user, task_id, payload)


@router.delete("/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(
    task_id: int,
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Response:
    task_service.delete_task(db, current_user, task_id, tz_offset_minutes=tz_offset)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.patch("/{task_id}/complete", response_model=TaskCompleteResponse)
def complete_task(
    task_id: int,
    payload: TaskComplete | None = None,
    tz_offset: int = Depends(get_tz_offset_minutes),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TaskCompleteResponse:
    return task_service.complete_task(
        db,
        current_user,
        task_id,
        payload,
        tz_offset_minutes=tz_offset,
    )

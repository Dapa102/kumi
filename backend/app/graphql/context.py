"""GraphQL context and authentication helpers.

The GraphQL layer shares the same JWT and timezone contract as REST. Resolvers
resolve the current user from the ``Authorization`` header exactly once per
request instead of relying on FastAPI route dependencies.
"""

from fastapi import Depends, Request
from sqlalchemy.orm import Session
from strawberry.fastapi.context import BaseContext

from app.config import settings
from app.database import get_db
from app.models import User
from app.services.security import InvalidToken, TokenExpired, decode_access_token


class GraphQLContext(BaseContext):
    def __init__(
        self,
        request: Request,
        db: Session,
        user: User | None,
        tz_offset_minutes: int,
        auth_error: str | None = None,
    ) -> None:
        super().__init__()
        self.request = request
        self.db = db
        self.user = user
        self.tz_offset_minutes = tz_offset_minutes
        self.auth_error = auth_error


def _parse_timezone_offset(request: Request) -> int:
    raw = request.headers.get("X-Timezone-Offset")
    if raw is None:
        return settings.default_tz_offset_minutes
    try:
        value = int(raw)
    except ValueError:
        return settings.default_tz_offset_minutes
    if value < -720 or value > 840:
        return settings.default_tz_offset_minutes
    return value


async def get_context(
    request: Request,
    db: Session = Depends(get_db),
) -> GraphQLContext:
    user: User | None = None
    auth_error: str | None = None

    header = request.headers.get("Authorization", "")
    if header.lower().startswith("bearer "):
        token = header[7:].strip()
        try:
            user = db.get(User, decode_access_token(token))
            if user is None:
                auth_error = "UNAUTHORIZED"
        except TokenExpired:
            auth_error = "TOKEN_EXPIRED"
        except InvalidToken:
            auth_error = "UNAUTHORIZED"

    return GraphQLContext(
        request=request,
        db=db,
        user=user,
        tz_offset_minutes=_parse_timezone_offset(request),
        auth_error=auth_error,
    )

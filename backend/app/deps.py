from datetime import UTC, date, datetime

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User
from app.services.security import InvalidToken, TokenExpired, decode_access_token

bearer_scheme = HTTPBearer(auto_error=False)


def _unauthorized(code: str, message: str) -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail={"code": code, "message": message},
        headers={"WWW-Authenticate": "Bearer"},
    )


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise _unauthorized("UNAUTHORIZED", "Autentikasi diperlukan.")

    try:
        user_id = decode_access_token(credentials.credentials)
    except TokenExpired as exc:
        raise _unauthorized("TOKEN_EXPIRED", "Sesi berakhir, silakan masuk kembali.") from exc
    except InvalidToken as exc:
        raise _unauthorized("UNAUTHORIZED", "Autentikasi diperlukan.") from exc

    user = db.get(User, user_id)
    if user is None:
        raise _unauthorized("UNAUTHORIZED", "Autentikasi diperlukan.")
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "ACCOUNT_DISABLED", "message": "Akun ini dinonaktifkan."},
        )
    return user


def get_current_admin(current_user: User = Depends(get_current_user)) -> User:
    """Allow only accounts whose database role is ``admin``.

    The role is read from the database on every request so revoking it takes
    effect immediately, even when the user still holds a valid JWT.
    """
    if current_user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "FORBIDDEN", "message": "Akses khusus admin."},
        )
    return current_user


def utc_today() -> date:
    return datetime.now(UTC).date()

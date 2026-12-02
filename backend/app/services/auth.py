"""Google sign-in use-case shared by REST and GraphQL."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import User
from app.schemas import AuthResponse, UserPublic
from app.services.errors import EmailNotVerifiedError, InvalidGoogleTokenError
from app.services.security import (
    EmailNotVerified,
    InvalidGoogleToken,
    create_access_token,
    verify_google_token,
)


def login_with_google(db: Session, id_token: str) -> AuthResponse:
    try:
        info = verify_google_token(id_token)
    except EmailNotVerified as exc:
        raise EmailNotVerifiedError() from exc
    except InvalidGoogleToken as exc:
        raise InvalidGoogleTokenError() from exc

    user = db.scalar(select(User).where(User.google_id == info.google_id))
    is_new_user = user is None

    if user is None:
        user = User(
            google_id=info.google_id,
            email=info.email,
            name=info.name,
            picture_url=info.picture_url,
        )
        db.add(user)
    else:
        # Keep the name the user may have edited; refresh contact data from Google.
        user.email = info.email
        user.picture_url = info.picture_url

    db.commit()
    db.refresh(user)

    token, expires_in = create_access_token(user.id)
    return AuthResponse(
        access_token=token,
        expires_in=expires_in,
        is_new_user=is_new_user,
        user=UserPublic.model_validate(user),
    )

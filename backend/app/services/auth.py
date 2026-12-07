"""Authentication use-cases shared by REST and GraphQL."""

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.models import User
from app.schemas import AuthResponse, UserPublic
from app.services.errors import (
    EmailAlreadyRegisteredError,
    EmailNotVerifiedError,
    InvalidCredentialsError,
    InvalidGoogleTokenError,
)
from app.services.security import (
    EmailNotVerified,
    InvalidGoogleToken,
    create_access_token,
    hash_password,
    verify_google_token,
    verify_password,
)


def _auth_response(user: User, *, is_new_user: bool) -> AuthResponse:
    token, expires_in = create_access_token(user.id)
    return AuthResponse(
        access_token=token,
        expires_in=expires_in,
        is_new_user=is_new_user,
        user=UserPublic.model_validate(user),
    )


def register_with_password(db: Session, *, email: str, name: str, password: str) -> AuthResponse:
    existing = db.scalar(select(User).where(User.email == email))
    if existing is not None:
        raise EmailAlreadyRegisteredError()

    user = User(
        google_id=None,
        email=email,
        name=name,
        password_hash=hash_password(password),
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError as exc:
        db.rollback()
        raise EmailAlreadyRegisteredError() from exc

    db.refresh(user)
    return _auth_response(user, is_new_user=True)


def login_with_password(db: Session, *, email: str, password: str) -> AuthResponse:
    user = db.scalar(select(User).where(User.email == email))
    if user is None or not user.password_hash:
        raise InvalidCredentialsError()
    if not verify_password(password, user.password_hash):
        raise InvalidCredentialsError()
    return _auth_response(user, is_new_user=False)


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
        # Do not silently link a Google identity to an existing password account:
        # password sign-up does not verify email ownership, so linking by email
        # alone would allow account takeover.
        email_owner = db.scalar(select(User).where(User.email == info.email))
        if email_owner is not None:
            raise EmailAlreadyRegisteredError(
                "Email ini sudah terdaftar. Masuk dengan email dan password."
            )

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

    try:
        db.commit()
    except IntegrityError as exc:
        db.rollback()
        raise EmailAlreadyRegisteredError(
            "Email ini sudah terdaftar. Masuk dengan email dan password."
        ) from exc

    db.refresh(user)
    return _auth_response(user, is_new_user=is_new_user)

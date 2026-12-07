"""Domain errors shared by REST and GraphQL adapters.

Services raise these errors instead of FastAPI's HTTPException so the same
business logic can be exposed through REST and GraphQL without leaking one
transport's semantics into the other.
"""

from __future__ import annotations


class ServiceError(Exception):
    status_code: int = 400
    code: str = "BAD_REQUEST"
    message: str = "Permintaan tidak dapat diproses."

    def __init__(
        self,
        message: str | None = None,
        fields: dict[str, str] | None = None,
    ) -> None:
        self.message = message or self.message
        self.fields = fields
        super().__init__(self.message)


class ValidationError(ServiceError):
    status_code = 422
    code = "VALIDATION_ERROR"
    message = "Data tidak valid."


class NotFoundError(ServiceError):
    status_code = 404
    code = "NOT_FOUND"
    message = "Data tidak ditemukan."


class UnauthorizedError(ServiceError):
    status_code = 401
    code = "UNAUTHORIZED"
    message = "Autentikasi diperlukan."


class EmailAlreadyRegisteredError(ServiceError):
    status_code = 409
    code = "EMAIL_ALREADY_REGISTERED"
    message = "Email sudah terdaftar."


class InvalidCredentialsError(ServiceError):
    status_code = 401
    code = "INVALID_CREDENTIALS"
    message = "Email atau password salah."


class InvalidGoogleTokenError(ServiceError):
    status_code = 401
    code = "INVALID_GOOGLE_TOKEN"
    message = "Token Google tidak valid."


class EmailNotVerifiedError(ServiceError):
    status_code = 401
    code = "EMAIL_NOT_VERIFIED"
    message = "Email Google belum terverifikasi."

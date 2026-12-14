import pytest

from app.config import Settings


def _settings(**overrides: object) -> Settings:
    values: dict[str, object] = {
        "jwt_secret": "x" * 32,
        "admin_email": "admin@kumi.dev",
        "admin_password": "password",
    }
    values.update(overrides)
    return Settings(**values)


def test_debug_allows_short_admin_password() -> None:
    settings = _settings(debug=True)

    assert settings.admin_password == "password"


def test_production_requires_twelve_character_admin_password() -> None:
    with pytest.raises(ValueError, match="minimal 12 karakter"):
        _settings(debug=False)


def test_password_shorter_than_eight_rejected_even_in_debug() -> None:
    with pytest.raises(ValueError, match="minimal 8 karakter"):
        _settings(debug=True, admin_password="short")


def test_production_accepts_twelve_character_password() -> None:
    settings = _settings(debug=False, admin_password="password1234")

    assert settings.admin_password == "password1234"


def test_special_use_admin_email_rejected() -> None:
    with pytest.raises(ValueError, match="ADMIN_EMAIL bukan alamat email"):
        _settings(admin_email="admin@kumi.local")

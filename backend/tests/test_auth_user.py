from datetime import UTC, datetime, timedelta

from app.services.security import create_access_token, decode_access_token


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"
    assert body["database"] == "ok"


def test_profile_returns_stats(client, auth_headers):
    response = client.get("/api/v1/user/profile", headers=auth_headers)
    assert response.status_code == 200
    body = response.json()
    assert body["email"] == "rani@example.com"
    assert body["stats"]["total_tasks"] == 0
    assert body["stats"]["completion_rate"] == 0.0


def test_update_profile_name(client, auth_headers):
    response = client.put(
        "/api/v1/user/profile", json={"name": "  Rani P.  "}, headers=auth_headers
    )
    assert response.status_code == 200
    assert response.json()["name"] == "Rani P."


def test_update_profile_rejects_blank_name(client, auth_headers):
    response = client.put("/api/v1/user/profile", json={"name": "   "}, headers=auth_headers)
    assert response.status_code == 422
    assert "name" in response.json()["detail"]["fields"]


def test_profile_requires_token(client):
    assert client.get("/api/v1/user/profile").status_code == 401


def test_auth_login_is_rate_limited(client):
    from app.config import settings

    payload = {"email": "nobody@example.com", "password": "wrong-password"}
    responses = [
        client.post("/api/v1/auth/login", json=payload)
        for _ in range(settings.auth_rate_limit_per_minute + 1)
    ]

    assert responses[-1].status_code == 429
    assert responses[-1].json()["detail"]["code"] == "RATE_LIMITED"
    assert responses[-1].headers["Retry-After"] == "60"


def test_profile_rejects_bad_token(client):
    response = client.get("/api/v1/user/profile", headers={"Authorization": "Bearer not-a-token"})
    assert response.status_code == 401
    assert response.json()["detail"]["code"] == "UNAUTHORIZED"


def test_profile_rejects_expired_token(client, user):
    import jwt

    from app.config import settings

    expired = jwt.encode(
        {
            "sub": str(user.id),
            "iat": datetime.now(UTC) - timedelta(hours=1),
            "exp": datetime(2020, 1, 1, tzinfo=UTC),
        },
        settings.jwt_secret,
        algorithm=settings.jwt_algorithm,
    )
    response = client.get("/api/v1/user/profile", headers={"Authorization": f"Bearer {expired}"})
    assert response.status_code == 401
    assert response.json()["detail"]["code"] == "TOKEN_EXPIRED"


def test_token_roundtrip(user):
    token, expires_in = create_access_token(user.id)
    assert expires_in > 0
    assert decode_access_token(token) == user.id


def test_google_login_rejects_invalid_token(client):
    response = client.post("/api/v1/auth/google", json={"id_token": "x" * 40})
    assert response.status_code == 401
    assert response.json()["detail"]["code"] == "INVALID_GOOGLE_TOKEN"


def _register(client, email: str = "baru@example.com", name: str = "Baru"):
    return client.post(
        "/api/v1/auth/register",
        json={"email": email, "password": "rahasia123", "name": name},
    )


def test_register_with_password_creates_authenticated_user(client):
    response = _register(client, name="  Baru  ")
    assert response.status_code == 201

    body = response.json()
    assert body["is_new_user"] is True
    assert body["user"]["email"] == "baru@example.com"
    assert body["user"]["name"] == "Baru"

    profile = client.get(
        "/api/v1/user/profile",
        headers={"Authorization": f"Bearer {body['access_token']}"},
    )
    assert profile.status_code == 200


def test_register_rejects_duplicate_email(client, user):
    response = _register(client, email="rani@example.com")
    assert response.status_code == 409
    assert response.json()["detail"]["code"] == "EMAIL_ALREADY_REGISTERED"


def test_register_rejects_short_password(client):
    response = client.post(
        "/api/v1/auth/register",
        json={"email": "pendek@example.com", "password": "123", "name": "Pendek"},
    )
    assert response.status_code == 422
    assert "password" in response.json()["detail"]["fields"]


def test_login_with_password(client):
    assert _register(client).status_code == 201

    response = client.post(
        "/api/v1/auth/login",
        json={"email": "baru@example.com", "password": "rahasia123"},
    )
    assert response.status_code == 200
    body = response.json()
    assert body["is_new_user"] is False
    assert body["user"]["email"] == "baru@example.com"


def test_login_rejects_wrong_password(client):
    assert _register(client).status_code == 201

    response = client.post(
        "/api/v1/auth/login",
        json={"email": "baru@example.com", "password": "password-salah"},
    )
    assert response.status_code == 401
    assert response.json()["detail"]["code"] == "INVALID_CREDENTIALS"


def test_login_rejects_unknown_email(client):
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "tidak-ada@example.com", "password": "rahasia123"},
    )
    assert response.status_code == 401
    assert response.json()["detail"]["code"] == "INVALID_CREDENTIALS"

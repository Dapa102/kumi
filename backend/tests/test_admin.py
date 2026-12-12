from datetime import UTC, datetime, timedelta

from app.models import Task


def _future(days: int = 1) -> str:
    return (datetime.now(UTC) + timedelta(days=days)).isoformat().replace("+00:00", "Z")


def test_admin_endpoints_require_authentication(client):
    response = client.get("/api/v1/admin/overview")
    assert response.status_code == 401
    assert response.json()["detail"]["code"] == "UNAUTHORIZED"


def test_regular_user_is_forbidden(client, auth_headers):
    response = client.get("/api/v1/admin/overview", headers=auth_headers)
    assert response.status_code == 403
    assert response.json()["detail"]["code"] == "FORBIDDEN"


def test_overview_returns_platform_statistics(client, admin_headers, user, db_session):
    db_session.add(
        Task(
            user_id=user.id,
            title="Tugas selesai",
            due_time=datetime.now(UTC).replace(tzinfo=None) + timedelta(days=1),
            is_completed=True,
            completed_at=datetime.now(UTC).replace(tzinfo=None),
        )
    )
    db_session.commit()

    response = client.get("/api/v1/admin/overview", headers=admin_headers)
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["stats"]["total_users"] == 2
    assert body["stats"]["admin_users"] == 1
    assert body["stats"]["total_tasks"] == 1
    assert body["stats"]["completed_tasks"] == 1
    assert body["stats"]["completion_rate"] == 1.0
    assert len(body["recent_users"]) >= 1


def test_admin_can_search_and_filter_users(client, admin_headers, user):
    response = client.get(
        "/api/v1/admin/users",
        params={"q": "rani", "role": "user", "active": "true"},
        headers=admin_headers,
    )
    assert response.status_code == 200
    body = response.json()
    assert body["total"] == 1
    assert body["items"][0]["email"] == "rani@example.com"
    assert body["items"][0]["role"] == "user"


def test_admin_can_deactivate_user_and_disabled_user_cannot_login(client, admin_headers):
    registered = client.post(
        "/api/v1/auth/register",
        json={"email": "mati@example.com", "password": "rahasia123", "name": "Mati"},
    )
    assert registered.status_code == 201
    user_id = registered.json()["user"]["id"]

    updated = client.patch(
        f"/api/v1/admin/users/{user_id}",
        json={"is_active": False},
        headers=admin_headers,
    )
    assert updated.status_code == 200
    assert updated.json()["is_active"] is False

    # Existing tokens stop working immediately.
    token = registered.json()["access_token"]
    blocked = client.get(
        "/api/v1/user/profile",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert blocked.status_code == 403
    assert blocked.json()["detail"]["code"] == "ACCOUNT_DISABLED"

    login = client.post(
        "/api/v1/auth/login",
        json={"email": "mati@example.com", "password": "rahasia123"},
    )
    assert login.status_code == 403
    assert login.json()["detail"]["code"] == "ACCOUNT_DISABLED"


def test_admin_cannot_demote_or_deactivate_self(client, admin_headers, admin_user):
    demote = client.patch(
        f"/api/v1/admin/users/{admin_user.id}",
        json={"role": "user"},
        headers=admin_headers,
    )
    assert demote.status_code == 403
    assert demote.json()["detail"]["code"] == "FORBIDDEN"

    deactivate = client.patch(
        f"/api/v1/admin/users/{admin_user.id}",
        json={"is_active": False},
        headers=admin_headers,
    )
    assert deactivate.status_code == 403


def test_admin_can_list_and_delete_any_task(client, admin_headers, auth_headers):
    created = client.post(
        "/api/v1/tasks",
        json={"title": "Tugas pengguna", "due_time": _future()},
        headers=auth_headers,
    )
    assert created.status_code == 201
    task_id = created.json()["id"]

    listed = client.get("/api/v1/admin/tasks", headers=admin_headers)
    assert listed.status_code == 200
    assert listed.json()["total"] == 1
    assert listed.json()["items"][0]["user_email"] == "rani@example.com"

    deleted = client.delete(f"/api/v1/admin/tasks/{task_id}", headers=admin_headers)
    assert deleted.status_code == 204
    assert client.get(f"/api/v1/tasks/{task_id}", headers=auth_headers).status_code == 404


def test_admin_achievement_crud(client, admin_headers):
    payload = {
        "code": "task_100",
        "name": "Seratus",
        "description": "Selesaikan 100 tugas",
        "icon": "badge_hundred",
        "criteria_type": "total_completed",
        "criteria_value": 100,
    }
    created = client.post("/api/v1/admin/achievements", json=payload, headers=admin_headers)
    assert created.status_code == 201, created.text
    achievement_id = created.json()["id"]
    assert created.json()["code"] == "task_100"

    duplicate = client.post("/api/v1/admin/achievements", json=payload, headers=admin_headers)
    assert duplicate.status_code == 409
    assert duplicate.json()["detail"]["code"] == "CONFLICT"

    updated = client.put(
        f"/api/v1/admin/achievements/{achievement_id}",
        json={**payload, "name": "Seratus Sekali"},
        headers=admin_headers,
    )
    assert updated.status_code == 200
    assert updated.json()["name"] == "Seratus Sekali"

    listed = client.get("/api/v1/admin/achievements", headers=admin_headers)
    assert any(item["id"] == achievement_id for item in listed.json())

    removed = client.delete(f"/api/v1/admin/achievements/{achievement_id}", headers=admin_headers)
    assert removed.status_code == 204


def test_admin_dialog_crud(client, admin_headers):
    payload = {"context": "morning", "text": "Pagi baru, semangat baru.", "is_active": True}
    created = client.post("/api/v1/admin/dialogs", json=payload, headers=admin_headers)
    assert created.status_code == 201, created.text
    dialog_id = created.json()["id"]

    updated = client.put(
        f"/api/v1/admin/dialogs/{dialog_id}",
        json={"context": "morning", "text": "Pagi, mari mulai.", "is_active": False},
        headers=admin_headers,
    )
    assert updated.status_code == 200
    assert updated.json()["is_active"] is False

    listed = client.get("/api/v1/admin/dialogs", headers=admin_headers)
    assert any(item["id"] == dialog_id for item in listed.json())

    removed = client.delete(f"/api/v1/admin/dialogs/{dialog_id}", headers=admin_headers)
    assert removed.status_code == 204

from datetime import UTC, datetime, timedelta

from app.models import KumiDialog


def _future(days: int = 1) -> str:
    return (datetime.now(UTC) + timedelta(days=days)).isoformat().replace("+00:00", "Z")


def _gql(client, query: str, variables: dict | None = None, headers: dict | None = None) -> dict:
    response = client.post(
        "/graphql",
        json={"query": query, "variables": variables or {}},
        headers=headers or {},
    )
    assert response.status_code == 200, response.text
    return response.json()


def _errors(body: dict) -> list[dict]:
    return body.get("errors") or []


ME_QUERY = """
query Me {
  me {
    id
    email
    name
    currentStreak
    stats { totalTasks completedTasks completedToday completionRate }
  }
}
"""

CREATE_TASK = """
mutation CreateTask($input: CreateTaskInput!) {
  createTask(input: $input) {
    id
    title
    description
    dueTime
    isCompleted
  }
}
"""

TOGGLE_TASK = """
mutation Toggle($id: Int!, $isCompleted: Boolean) {
  toggleTaskComplete(id: $id, isCompleted: $isCompleted) {
    task { id isCompleted completedAt }
    gamification {
      currentStreak
      streakIncreased
      newAchievements { code name }
    }
  }
}
"""


def test_graphql_requires_authentication(client):
    body = _gql(client, "{ me { id } }")
    assert _errors(body)[0]["extensions"]["code"] == "UNAUTHORIZED"


def test_graphql_rejects_invalid_pagination(client, auth_headers):
    query = """
    query Tasks($limit: Int!, $offset: Int!) {
      tasks(limit: $limit, offset: $offset) { total }
    }
    """

    too_large = _gql(client, query, {"limit": 101, "offset": 0}, headers=auth_headers)
    assert _errors(too_large)[0]["extensions"]["code"] == "VALIDATION_ERROR"

    negative = _gql(client, query, {"limit": 10, "offset": -1}, headers=auth_headers)
    assert _errors(negative)[0]["extensions"]["code"] == "VALIDATION_ERROR"

    valid = _gql(client, query, {"limit": 100, "offset": 0}, headers=auth_headers)
    assert "errors" not in valid


def test_graphql_introspection_disabled_when_not_debug(client):
    body = _gql(client, "{ __schema { queryType { name } } }")
    assert _errors(body)


def test_graphql_me_returns_profile(client, auth_headers):
    body = _gql(client, ME_QUERY, headers=auth_headers)
    assert "errors" not in body
    me = body["data"]["me"]
    assert me["email"] == "rani@example.com"
    assert me["stats"]["totalTasks"] == 0


def test_graphql_create_and_list_tasks(client, auth_headers):
    created = _gql(
        client,
        CREATE_TASK,
        variables={
            "input": {
                "title": "Revisi Bab 3",
                "description": "Perbaiki metodologi",
                "dueTime": _future(),
            }
        },
        headers=auth_headers,
    )
    assert "errors" not in created
    task = created["data"]["createTask"]
    assert task["title"] == "Revisi Bab 3"
    assert task["isCompleted"] is False

    listed = _gql(
        client,
        """
        query Tasks {
          tasks(status: ALL) {
            total
            items { id title }
          }
        }
        """,
        headers=auth_headers,
    )
    assert listed["data"]["tasks"]["total"] == 1
    assert listed["data"]["tasks"]["items"][0]["title"] == "Revisi Bab 3"


def test_graphql_complete_awards_achievement(client, auth_headers, seed_achievements):
    created = _gql(
        client,
        CREATE_TASK,
        variables={"input": {"title": "Selesaikan", "dueTime": _future()}},
        headers=auth_headers,
    )
    task_id = created["data"]["createTask"]["id"]

    completed = _gql(
        client,
        TOGGLE_TASK,
        variables={"id": task_id, "isCompleted": True},
        headers=auth_headers,
    )
    assert "errors" not in completed
    result = completed["data"]["toggleTaskComplete"]
    assert result["task"]["isCompleted"] is True
    assert result["gamification"]["currentStreak"] == 1
    assert result["gamification"]["newAchievements"][0]["code"] == "first_steps"

    badges = _gql(
        client,
        """
        query Badges {
          achievements { items { code earned } total }
        }
        """,
        headers=auth_headers,
    )
    earned = {item["code"] for item in badges["data"]["achievements"]["items"] if item["earned"]}
    assert "first_steps" in earned


def test_graphql_task_isolation(client, auth_headers, other_headers):
    created = _gql(
        client,
        CREATE_TASK,
        variables={"input": {"title": "Milik Rani", "dueTime": _future()}},
        headers=auth_headers,
    )
    task_id = created["data"]["createTask"]["id"]

    body = _gql(
        client,
        "query One($id: Int!) { task(id: $id) { id } }",
        variables={"id": task_id},
        headers=other_headers,
    )
    assert _errors(body)[0]["extensions"]["code"] == "NOT_FOUND"


def test_graphql_update_profile(client, auth_headers):
    body = _gql(
        client,
        """
        mutation UpdateProfile($input: UpdateProfileInput!) {
          updateProfile(input: $input) { name }
        }
        """,
        variables={"input": {"name": "  Rani P.  "}},
        headers=auth_headers,
    )
    assert "errors" not in body
    assert body["data"]["updateProfile"]["name"] == "Rani P."


def test_graphql_dialog_and_home(client, auth_headers, db_session):
    db_session.add(KumiDialog(context="morning", text="Selamat pagi!", is_active=True))
    db_session.commit()

    dialog = _gql(
        client,
        "query Dialog { kumiDialog(context: MORNING) { context text } }",
        headers=auth_headers,
    )
    assert "errors" not in dialog
    assert dialog["data"]["kumiDialog"]["text"] == "Selamat pagi!"

    home = _gql(
        client,
        """
        query Home {
          home {
            profile { email }
            tasks { total items { title } }
            achievements { total }
            dialog { text }
          }
        }
        """,
        headers=auth_headers,
    )
    assert "errors" not in home
    assert home["data"]["home"]["profile"]["email"] == "rani@example.com"


def test_graphql_login_rejects_invalid_google_token(client):
    body = _gql(
        client,
        """
        mutation Login($token: String!) {
          loginWithGoogle(idToken: $token) { accessToken }
        }
        """,
        variables={"token": "x" * 40},
    )
    assert _errors(body)[0]["extensions"]["code"] == "INVALID_GOOGLE_TOKEN"


REGISTER_WITH_PASSWORD = """
mutation Register($email: String!, $password: String!, $name: String!) {
  registerWithPassword(email: $email, password: $password, name: $name) {
    accessToken
    isNewUser
    user { id email name }
  }
}
"""

LOGIN_WITH_PASSWORD = """
mutation Login($email: String!, $password: String!) {
  loginWithPassword(email: $email, password: $password) {
    accessToken
    isNewUser
    user { email }
  }
}
"""


def test_graphql_register_and_login_with_password(client):
    registered = _gql(
        client,
        REGISTER_WITH_PASSWORD,
        variables={
            "email": "graphql@example.com",
            "password": "rahasia123",
            "name": "Graph QL",
        },
    )
    assert "errors" not in registered
    payload = registered["data"]["registerWithPassword"]
    assert payload["isNewUser"] is True
    assert payload["user"]["email"] == "graphql@example.com"
    assert payload["accessToken"]

    logged_in = _gql(
        client,
        LOGIN_WITH_PASSWORD,
        variables={"email": "graphql@example.com", "password": "rahasia123"},
    )
    assert "errors" not in logged_in
    assert logged_in["data"]["loginWithPassword"]["user"]["email"] == "graphql@example.com"

    rejected = _gql(
        client,
        LOGIN_WITH_PASSWORD,
        variables={"email": "graphql@example.com", "password": "salah-sekali"},
    )
    assert _errors(rejected)[0]["extensions"]["code"] == "INVALID_CREDENTIALS"


def test_graphql_register_rejects_duplicate_email(client, user):
    body = _gql(
        client,
        REGISTER_WITH_PASSWORD,
        variables={
            "email": "rani@example.com",
            "password": "rahasia123",
            "name": "Rani",
        },
    )
    assert _errors(body)[0]["extensions"]["code"] == "EMAIL_ALREADY_REGISTERED"

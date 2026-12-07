"""Kumi GraphQL schema (hybrid: REST remains available)."""

from datetime import date, datetime
from typing import cast

import strawberry
from graphql import GraphQLError
from pydantic import ValidationError as PydanticValidationError
from strawberry.extensions import DisableIntrospection, QueryDepthLimiter
from strawberry.schema.config import StrawberryConfig
from strawberry.types import Info

from app.config import settings
from app.graphql.context import GraphQLContext
from app.graphql.types import (
    AchievementListType,
    AuthPayload,
    DateTimeZ,
    DeleteTaskPayload,
    DialogContext,
    DialogType,
    HomeDashboardType,
    TaskCompleteType,
    TaskListType,
    TaskStatus,
    TaskType,
    UserProfileType,
    achievement_list_to_type,
    auth_to_type,
    dialog_to_type,
    profile_to_type,
    task_complete_to_type,
    task_list_to_type,
    task_to_type,
)
from app.schemas import (
    GoogleAuthRequest,
    LoginRequest,
    RegisterRequest,
    TaskComplete,
    TaskCreate,
    TaskUpdate,
    UserUpdate,
)
from app.services import achievements as achievements_service
from app.services import auth as auth_service
from app.services import dialog as dialog_service
from app.services import profile as profile_service
from app.services import tasks as task_service
from app.services.errors import ServiceError
from app.timezone import local_today


@strawberry.input
class CreateTaskInput:
    title: str
    description: str | None = None
    due_time: datetime


@strawberry.input
class UpdateTaskInput:
    title: str
    description: str | None = None
    due_time: datetime


@strawberry.input
class UpdateProfileInput:
    name: str


def _context(info: Info) -> GraphQLContext:
    return cast(GraphQLContext, info.context)


def _require_user(info: Info):
    context = _context(info)
    if context.user is None:
        code = context.auth_error or "UNAUTHORIZED"
        message = (
            "Sesi berakhir, silakan masuk kembali."
            if code == "TOKEN_EXPIRED"
            else "Autentikasi diperlukan."
        )
        raise GraphQLError(message, extensions={"code": code})
    return context.user


def _service_error(exc: ServiceError) -> GraphQLError:
    extensions: dict[str, object] = {"code": exc.code}
    if exc.fields:
        extensions["fields"] = exc.fields
    return GraphQLError(exc.message, extensions=extensions)


def _pydantic_error(exc: PydanticValidationError) -> GraphQLError:
    fields: dict[str, str] = {}
    for error in exc.errors():
        location = ".".join(str(part) for part in error["loc"] if part not in ("body", "input"))
        fields[location or "body"] = error["msg"]
    return GraphQLError(
        "Data tidak valid.",
        extensions={"code": "VALIDATION_ERROR", "fields": fields},
    )


@strawberry.type
class Query:
    @strawberry.field
    def me(self, info: Info) -> UserProfileType:
        user = _require_user(info)
        context = _context(info)
        try:
            profile = profile_service.build_profile(context.db, user, context.tz_offset_minutes)
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return profile_to_type(profile)

    @strawberry.field
    def tasks(
        self,
        info: Info,
        date: date | None = None,
        status: TaskStatus = TaskStatus.ALL,
        limit: int = 50,
        offset: int = 0,
    ) -> TaskListType:
        user = _require_user(info)
        context = _context(info)
        if not 1 <= limit <= 100:
            raise GraphQLError(
                "limit harus antara 1 dan 100.",
                extensions={"code": "VALIDATION_ERROR", "fields": {"limit": "1..100"}},
            )
        if offset < 0:
            raise GraphQLError(
                "offset tidak boleh negatif.",
                extensions={"code": "VALIDATION_ERROR", "fields": {"offset": ">=0"}},
            )
        try:
            result = task_service.list_tasks(
                context.db,
                user.id,
                date_filter=date,
                status=status.value,
                limit=limit,
                offset=offset,
                tz_offset_minutes=context.tz_offset_minutes,
            )
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return task_list_to_type(result)

    @strawberry.field
    def task(self, info: Info, id: int) -> TaskType:
        user = _require_user(info)
        context = _context(info)
        try:
            task = task_service.get_task(context.db, user, id)
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return task_to_type(task)

    @strawberry.field
    def achievements(self, info: Info) -> AchievementListType:
        user = _require_user(info)
        context = _context(info)
        try:
            result = achievements_service.list_achievements(
                context.db, user, tz_offset_minutes=context.tz_offset_minutes
            )
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return achievement_list_to_type(result)

    @strawberry.field
    def kumi_dialog(
        self,
        info: Info,
        context: DialogContext | None = None,
        exclude_id: int | None = None,
    ) -> DialogType:
        user = _require_user(info)
        graphql_context = _context(info)
        try:
            dialog = dialog_service.get_dialog(
                graphql_context.db,
                user,
                context=context.value if context else None,
                exclude_id=exclude_id,
                tz_offset_minutes=graphql_context.tz_offset_minutes,
            )
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return dialog_to_type(dialog)

    @strawberry.field
    def home(
        self,
        info: Info,
        date: date | None = None,
        context: DialogContext | None = None,
    ) -> HomeDashboardType:
        user = _require_user(info)
        graphql_context = _context(info)
        day = date or local_today(graphql_context.tz_offset_minutes)

        try:
            profile = profile_service.build_profile(
                graphql_context.db, user, graphql_context.tz_offset_minutes
            )
            tasks = task_service.list_tasks(
                graphql_context.db,
                user.id,
                date_filter=day,
                status="all",
                limit=100,
                tz_offset_minutes=graphql_context.tz_offset_minutes,
            )
            achievements = achievements_service.list_achievements(
                graphql_context.db,
                user,
                tz_offset_minutes=graphql_context.tz_offset_minutes,
            )
            try:
                dialog = dialog_service.get_dialog(
                    graphql_context.db,
                    user,
                    context=context.value if context else None,
                    tz_offset_minutes=graphql_context.tz_offset_minutes,
                )
            except ServiceError:
                dialog = None
        except ServiceError as exc:
            raise _service_error(exc) from exc

        return HomeDashboardType(
            profile=profile_to_type(profile),
            tasks=task_list_to_type(tasks),
            achievements=achievement_list_to_type(achievements),
            dialog=dialog_to_type(dialog) if dialog else None,
        )


@strawberry.type
class Mutation:
    @strawberry.mutation
    def login_with_google(self, info: Info, id_token: str) -> AuthPayload:
        context = _context(info)
        try:
            payload = GoogleAuthRequest.model_validate({"id_token": id_token})
            result = auth_service.login_with_google(context.db, payload.id_token)
        except PydanticValidationError as exc:
            raise _pydantic_error(exc) from exc
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return auth_to_type(result)

    @strawberry.mutation
    def register_with_password(
        self, info: Info, email: str, password: str, name: str
    ) -> AuthPayload:
        context = _context(info)
        try:
            payload = RegisterRequest(email=email, password=password, name=name)
            result = auth_service.register_with_password(
                context.db,
                email=payload.email,
                name=payload.name,
                password=payload.password,
            )
        except PydanticValidationError as exc:
            raise _pydantic_error(exc) from exc
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return auth_to_type(result)

    @strawberry.mutation
    def login_with_password(self, info: Info, email: str, password: str) -> AuthPayload:
        context = _context(info)
        try:
            payload = LoginRequest(email=email, password=password)
            result = auth_service.login_with_password(
                context.db,
                email=payload.email,
                password=payload.password,
            )
        except PydanticValidationError as exc:
            raise _pydantic_error(exc) from exc
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return auth_to_type(result)

    @strawberry.mutation
    def create_task(self, info: Info, input: CreateTaskInput) -> TaskType:
        user = _require_user(info)
        context = _context(info)
        try:
            payload = TaskCreate.model_validate(
                {
                    "title": input.title,
                    "description": input.description,
                    "due_time": input.due_time,
                }
            )
            task = task_service.create_task(context.db, user, payload)
        except PydanticValidationError as exc:
            raise _pydantic_error(exc) from exc
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return task_to_type(task)

    @strawberry.mutation
    def update_task(self, info: Info, id: int, input: UpdateTaskInput) -> TaskType:
        user = _require_user(info)
        context = _context(info)
        try:
            payload = TaskUpdate.model_validate(
                {
                    "title": input.title,
                    "description": input.description,
                    "due_time": input.due_time,
                }
            )
            task = task_service.update_task(context.db, user, id, payload)
        except PydanticValidationError as exc:
            raise _pydantic_error(exc) from exc
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return task_to_type(task)

    @strawberry.mutation
    def delete_task(self, info: Info, id: int) -> DeleteTaskPayload:
        user = _require_user(info)
        context = _context(info)
        try:
            task_service.delete_task(
                context.db,
                user,
                id,
                tz_offset_minutes=context.tz_offset_minutes,
            )
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return DeleteTaskPayload(success=True, deleted_id=id)

    @strawberry.mutation
    def toggle_task_complete(
        self,
        info: Info,
        id: int,
        is_completed: bool | None = None,
    ) -> TaskCompleteType:
        user = _require_user(info)
        context = _context(info)
        try:
            result = task_service.complete_task(
                context.db,
                user,
                id,
                TaskComplete(is_completed=is_completed),
                tz_offset_minutes=context.tz_offset_minutes,
            )
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return task_complete_to_type(result)

    @strawberry.mutation
    def update_profile(self, info: Info, input: UpdateProfileInput) -> UserProfileType:
        user = _require_user(info)
        context = _context(info)
        try:
            payload = UserUpdate.model_validate({"name": input.name})
            profile = profile_service.update_profile(
                context.db, user, payload, context.tz_offset_minutes
            )
        except PydanticValidationError as exc:
            raise _pydantic_error(exc) from exc
        except ServiceError as exc:
            raise _service_error(exc) from exc
        return profile_to_type(profile)


def _schema_extensions() -> list[object]:
    extensions: list[object] = [lambda: QueryDepthLimiter(max_depth=12)]
    if not settings.debug:
        # Introspection is a development aid. Keep it off in production so the
        # whole schema is not advertised to anonymous clients.
        extensions.append(lambda: DisableIntrospection())
    return extensions


schema = strawberry.Schema(
    query=Query,
    mutation=Mutation,
    config=StrawberryConfig(scalar_map={datetime: DateTimeZ}),
    extensions=_schema_extensions(),
)

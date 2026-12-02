from contextlib import asynccontextmanager
from datetime import UTC, datetime

from fastapi import FastAPI, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session
from strawberry.fastapi import GraphQLRouter

from app.config import cors_origin_list, settings
from app.database import Base, SessionLocal, engine
from app.graphql.context import get_context
from app.graphql.schema import schema as graphql_schema
from app.routers import achievements, auth, kumi, tasks, user
from app.schemas import HealthOut
from app.seed import seed
from app.services.errors import ServiceError


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    if settings.auto_seed:
        seed()
    yield


app = FastAPI(
    lifespan=lifespan,
    title=settings.app_name,
    version=settings.app_version,
    docs_url="/docs" if settings.debug else None,
    redoc_url="/redoc" if settings.debug else None,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origin_list(),
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "X-Timezone-Offset"],
)

app.include_router(auth.router)
app.include_router(user.router)
app.include_router(tasks.router)
app.include_router(kumi.router)
app.include_router(achievements.router)

graphql_router = GraphQLRouter(
    graphql_schema,
    context_getter=get_context,
    graphql_ide="graphiql" if settings.debug else None,
)
app.include_router(graphql_router, prefix="/graphql")


@app.exception_handler(ServiceError)
async def service_exception_handler(request: Request, exc: ServiceError) -> JSONResponse:
    detail: dict[str, object] = {"code": exc.code, "message": exc.message}
    if exc.fields:
        detail["fields"] = exc.fields
    return JSONResponse(
        status_code=exc.status_code,
        content={"detail": detail},
    )


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(
    request: Request, exc: RequestValidationError
) -> JSONResponse:
    fields = {}
    for error in exc.errors():
        location = [str(part) for part in error["loc"] if part not in ("body", "query", "path")]
        fields[".".join(location) or "body"] = error["msg"]

    return JSONResponse(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        content={
            "detail": {
                "code": "VALIDATION_ERROR",
                "message": "Data tidak valid.",
                "fields": fields,
            }
        },
    )


@app.exception_handler(SQLAlchemyError)
async def database_exception_handler(request: Request, exc: SQLAlchemyError) -> JSONResponse:
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content={"detail": {"code": "INTERNAL_ERROR", "message": "Terjadi kesalahan pada server."}},
    )


@app.get("/health", response_model=HealthOut, tags=["health"])
def health() -> JSONResponse:
    db_status = "ok"
    db: Session | None = None
    try:
        db = SessionLocal()
        db.execute(text("SELECT 1"))
    except Exception:  # noqa: BLE001 - health must never raise
        db_status = "error"
    finally:
        if db is not None:
            db.close()

    payload = HealthOut(
        status="ok" if db_status == "ok" else "degraded",
        database=db_status,
        version=settings.app_version,
        time=datetime.now(UTC),
    )
    code = status.HTTP_200_OK if db_status == "ok" else status.HTTP_503_SERVICE_UNAVAILABLE
    return JSONResponse(status_code=code, content=payload.model_dump(mode="json"))

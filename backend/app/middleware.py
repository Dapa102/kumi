"""Request context (request IDs + logs) and a small in-process rate limiter.

The rate limiter is intentionally lightweight. It protects a single API
container from trivial abuse (for example password brute force) without adding
a Redis dependency. When the API is scaled horizontally, replace it with a
shared store or an edge rate limiter.
"""

from __future__ import annotations

import logging
import time
import uuid
from collections import defaultdict, deque

from starlette.middleware.base import BaseHTTPMiddleware
from starlette.requests import Request
from starlette.responses import JSONResponse

logger = logging.getLogger("kumi.request")

_WINDOW_SECONDS = 60.0
_hits: dict[str, deque[float]] = defaultdict(deque)


def reset_rate_limits() -> None:
    """Clear all buckets. Used by tests."""
    _hits.clear()


class RequestContextMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        request_id = request.headers.get("X-Request-ID") or uuid.uuid4().hex
        request.state.request_id = request_id
        started = time.perf_counter()
        try:
            response = await call_next(request)
        except Exception:
            elapsed = (time.perf_counter() - started) * 1000
            logger.exception(
                "%s %s failed in %.0fms request_id=%s",
                request.method,
                request.url.path,
                elapsed,
                request_id,
            )
            raise

        elapsed = (time.perf_counter() - started) * 1000
        response.headers["X-Request-ID"] = request_id
        logger.info(
            "%s %s -> %s %.0fms request_id=%s",
            request.method,
            request.url.path,
            response.status_code,
            elapsed,
            request_id,
        )
        return response


class RateLimitMiddleware(BaseHTTPMiddleware):
    def __init__(
        self,
        app,
        *,
        limit_per_minute: int = 120,
        auth_limit_per_minute: int = 10,
    ) -> None:
        super().__init__(app)
        self.limit_per_minute = limit_per_minute
        self.auth_limit_per_minute = auth_limit_per_minute

    async def dispatch(self, request: Request, call_next):
        path = request.url.path
        if request.method == "OPTIONS" or path == "/health":
            return await call_next(request)

        client = request.client.host if request.client else "unknown"
        is_auth = path.startswith("/api/v1/auth")
        bucket_key = f"{client}:{'auth' if is_auth else 'general'}"
        limit = self.auth_limit_per_minute if is_auth else self.limit_per_minute

        now = time.monotonic()
        bucket = _hits[bucket_key]
        while bucket and now - bucket[0] > _WINDOW_SECONDS:
            bucket.popleft()

        if len(bucket) >= limit:
            logger.warning("rate limit hit for %s on %s", client, path)
            return JSONResponse(
                status_code=429,
                content={
                    "detail": {
                        "code": "RATE_LIMITED",
                        "message": "Terlalu banyak permintaan. Coba lagi sebentar.",
                    }
                },
                headers={"Retry-After": "60"},
            )

        bucket.append(now)
        return await call_next(request)

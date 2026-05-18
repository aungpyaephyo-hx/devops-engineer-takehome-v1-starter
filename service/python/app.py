"""
HydraX DevOps Engineer take-home v1 — Python service stub.

Pre-wired: GET /healthz.
TODO (candidate):
  - GET /readyz   — check DB connectivity, return 200 / 503.
  - GET /v1/messages  — return last 10 rows from `messages` table.
  - POST /v1/messages — insert a message (validated; bounded length).
  - Structured JSON logging with request_id, route, status, duration_ms.
  - Generate a request_id if no inbound X-Request-Id header.

Stack: FastAPI + psycopg (pg3 binary). Keep it minimal — this is ~100 LoC,
not a framework demo.
"""
from __future__ import annotations

import os

from fastapi import FastAPI
from fastapi.responses import JSONResponse

app = FastAPI(title="messages-service")

BUILD_SHA = os.environ.get("BUILD_SHA", "unknown")


@app.get("/healthz")
def healthz() -> JSONResponse:
    """Liveness — does NOT check DB. Always 200 unless the process is dead."""
    return JSONResponse(
        status_code=200,
        content={"status": "ok", "build_sha": BUILD_SHA},
    )


# TODO (candidate): add /readyz that pings the DB and returns 200 / 503.
#
# @app.get("/readyz")
# def readyz() -> JSONResponse:
#     try:
#         with get_conn() as conn:
#             conn.execute("SELECT 1")
#         return JSONResponse(status_code=200, content={"status": "ready"})
#     except Exception as exc:
#         return JSONResponse(status_code=503, content={"status": "not_ready", "reason": str(exc)})


# TODO (candidate): add GET /v1/messages — return last 10 messages.
# TODO (candidate): add POST /v1/messages — validate body, insert, return 201.
# TODO (candidate): add structured JSON logging middleware. Generate request_id
#                   if no inbound X-Request-Id header. Log: request_id, route,
#                   status, duration_ms.


# --- TODO (candidate): DB helper ---
# Use the psycopg pool — open one at startup, close at shutdown.
# DATABASE_URL is provided via env in docker-compose.yml and at runtime via
# the ECS task definition (where the password resolves from Secrets Manager).
#
# Don't put credentials in this file.


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))

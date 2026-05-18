"""
HydraX DevOps Engineer take-home v1 — Python tests stub.

One stub test exists for /healthz to prove the test harness works.
TODO (candidate): add tests for /readyz, GET /v1/messages, POST /v1/messages.
"""
from fastapi.testclient import TestClient

from app import app

client = TestClient(app)


def test_healthz_returns_ok():
    resp = client.get("/healthz")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "ok"
    assert "build_sha" in body


# TODO (candidate): add tests for /readyz (mock DB), /v1/messages GET, /v1/messages POST.
# Include at least one negative-path test (e.g. POST with body > 1000 chars returns 400).

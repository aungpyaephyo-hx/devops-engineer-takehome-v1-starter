# `service/python/`

Python flavour of the take-home service. Stack: FastAPI + psycopg.

If you're using the TypeScript flavour, **delete this folder entirely** (and the corresponding `service: build:` line in `docker-compose.yml` should already point at `./service/python` — change it to `./service/typescript`).

## Local dev

```bash
# from this folder
python -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
DATABASE_URL=postgres://dev:dev@localhost:5432/messages PORT=8080 python app.py
```

Or via docker-compose from the project root (`make up`).

## What you write

- `/readyz` — DB connectivity check.
- `GET /v1/messages` — last 10 rows.
- `POST /v1/messages` — insert validated body.
- Structured JSON logging middleware (`request_id`, `route`, `status`, `duration_ms`).
- The `messages` table in `migrations/0001_init.sql`.
- Tests in `tests/`.
- A real multi-stage `Dockerfile` (delete the stub above when done).

Keep it ≤150 LoC of business code. This isn't a framework demo.

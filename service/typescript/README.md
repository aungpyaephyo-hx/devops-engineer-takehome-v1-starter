# `service/typescript/`

TypeScript flavour of the take-home service. Stack: Express + pg.

If you're using the Python flavour, **delete this folder entirely** (and the corresponding `service: build:` line in `docker-compose.yml` already points at `./service/python` by default — change it back if you switch).

## Local dev

```bash
# from this folder
npm install
DATABASE_URL=postgres://dev:dev@localhost:5432/messages PORT=8080 npm run dev
```

Or via docker-compose from the project root (`make up`) — but first update `docker-compose.yml`'s `service: build: context:` to `./service/typescript`.

## What you write

- `/readyz` — DB connectivity check.
- `GET /v1/messages` — last 10 rows.
- `POST /v1/messages` — insert validated body.
- Structured JSON logging middleware (`request_id`, `route`, `status`, `duration_ms`).
- The `messages` table in `migrations/0001_init.sql`.
- Tests in `tests/`.
- A real multi-stage `Dockerfile` (delete the stub above when done).

Keep it ≤150 LoC of business code. This isn't a framework demo.

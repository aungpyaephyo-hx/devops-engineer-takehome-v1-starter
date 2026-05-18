/**
 * HydraX DevOps Engineer take-home v1 — TypeScript service stub.
 *
 * Pre-wired: GET /healthz.
 * TODO (candidate):
 *   - GET /readyz   — check DB connectivity, return 200 / 503.
 *   - GET /v1/messages  — return last 10 rows from `messages` table.
 *   - POST /v1/messages — insert a message (validated; bounded length).
 *   - Structured JSON logging with request_id, route, status, duration_ms.
 *   - Generate a request_id if no inbound X-Request-Id header.
 *
 * Stack: Express + pg. Keep it minimal — ~100 LoC, not a framework demo.
 */
import express, { type Request, type Response } from "express";

const BUILD_SHA = process.env.BUILD_SHA ?? "unknown";

export function createApp(): express.Express {
  const app = express();
  app.use(express.json({ limit: "16kb" }));

  app.get("/healthz", (_req: Request, res: Response) => {
    res.status(200).json({ status: "ok", build_sha: BUILD_SHA });
  });

  // TODO (candidate): add /readyz that pings the DB and returns 200 / 503.
  //
  // app.get("/readyz", async (_req, res) => {
  //   try {
  //     await pool.query("SELECT 1");
  //     res.status(200).json({ status: "ready" });
  //   } catch (err) {
  //     res.status(503).json({ status: "not_ready", reason: String(err) });
  //   }
  // });

  // TODO (candidate): add GET /v1/messages — return last 10 messages.
  // TODO (candidate): add POST /v1/messages — validate body, insert, return 201.
  // TODO (candidate): add structured JSON logging middleware.

  return app;
}

// --- TODO (candidate): DB pool ---
// Open a pg.Pool at module load; close on SIGTERM. DATABASE_URL is provided
// via env in docker-compose.yml and at runtime via the ECS task definition
// (where the password resolves from Secrets Manager).
//
// Don't put credentials in this file.

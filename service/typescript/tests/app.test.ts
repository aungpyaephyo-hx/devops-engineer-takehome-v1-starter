/**
 * HydraX DevOps Engineer take-home v1 — TypeScript tests stub.
 *
 * One stub test exists for /healthz to prove the test harness works.
 * TODO (candidate): add tests for /readyz, GET /v1/messages, POST /v1/messages.
 */
import { describe, it, expect } from "vitest";
import request from "supertest";
import { createApp } from "../src/app";

describe("healthz", () => {
  it("returns 200 with status ok and build_sha", async () => {
    const app = createApp();
    const resp = await request(app).get("/healthz");
    expect(resp.status).toBe(200);
    expect(resp.body.status).toBe("ok");
    expect(resp.body.build_sha).toBeDefined();
  });
});

// TODO (candidate): add tests for /readyz (mock pool), /v1/messages GET, POST.
// Include at least one negative-path test (e.g. POST with body > 1000 chars returns 400).

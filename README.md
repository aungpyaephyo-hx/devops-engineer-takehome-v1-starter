# HydraX DevOps Engineer take-home — v1 starter

> **You are here:** the AWS containerised-service variant (v1) of the HydraX DevOps Engineer (Indonesia) take-home. Brief: `take-home-devops-eng-id-v1-12h.md` (sent in your invite email). Time-box: 3 working days, ~11–12 hrs.

This is a **starter repo**. The first thing to know: ~60% of the surface is already wired and **you should not rewrite it without a defended reason in `JUDGEMENT.md`**. Your time goes into the ~40% that's the actual signal we score — IAM trust scoping, secret wiring, Dockerfile hardening, the operating doc, and the AI-native discipline trail.

This README is your map. Read it once end-to-end before you start.

---

## First 15 minutes

```bash
# 1. Use this as a template (GitHub "Use this template" button) → make your fork private.
# 2. Add aungpyaephyo-hx as a read collaborator on your fork.
# 3. Clone your fork.
# 4. Pick a language — Python or TypeScript:
#    - Keep:    service/python/   OR  service/typescript/
#    - Delete:  the other folder.
# 5. Bring up the local dev loop:
make up                     # starts Postgres + the service via docker compose
curl localhost:8080/healthz # should return 200 + a build SHA
make down
```

If `make up` works and `healthz` returns 200, you're set up. Now read the brief (in your invite), then read the `# TODO` markers in this repo (one `grep -rn TODO` shows all of them).

---

## What's in this starter

### Tree

```
.
├── README.md                  ← you are here
├── Makefile                   ← target stubs; some are `@echo TODO`, fill them in
├── Dockerfile.example         ← deliberately BAD — illustrative of what NOT to ship
├── docker-compose.yml         ← local Postgres + service
├── service/
│   ├── python/                ← Python flavour (FastAPI + psycopg)
│   │   ├── app.py             ← STUB: only /healthz; you add the rest
│   │   ├── requirements.txt
│   │   ├── migrations/
│   │   │   └── 0001_init.sql  ← empty; you fill in the `messages` table
│   │   └── tests/test_app.py
│   └── typescript/            ← TypeScript flavour (Express + pg)
│       ├── src/app.ts         ← STUB: only /healthz
│       ├── src/index.ts
│       ├── package.json
│       ├── tsconfig.json
│       ├── migrations/0001_init.sql
│       └── tests/app.test.ts
├── infra/
│   ├── README.md              ← per-file what's already there + what's `# TODO`
│   ├── versions.tf            ← provider locks
│   ├── variables.tf           ← `# TODO`: github_org, github_repo (your fork)
│   ├── backend.tf             ← S3 + DynamoDB backend stub (commented)
│   ├── network.tf             ← PRE-WIRED: VPC + 2-AZ public/private subnets + NAT
│   ├── database.tf            ← PRE-WIRED: RDS Postgres + Secrets Manager
│   ├── ecr.tf                 ← PRE-WIRED: ECR repo, IMMUTABLE tags, scan-on-push
│   ├── iam.tf                 ← PRE-WIRED OIDC provider; `# TODO` the deploy-role trust policy
│   ├── observability.tf       ← PRE-WIRED: CloudWatch log group
│   ├── compute.tf             ← SKELETON — you write the ECS service, ALB, task roles
│   └── outputs.tf
└── .github/workflows/ci.yml   ← SKELETON — job placeholders you fill in
```

### "Pre-wired" vs "skeleton" vs "stub" — what we mean

- **Pre-wired** = real, working code. The VPC creates real subnets; the RDS instance is real Postgres; the OIDC provider is a real OIDC provider. **Don't rewrite unless you defend it in `JUDGEMENT.md`.** Treat it as your team's existing infra.
- **Skeleton** = the resource shape is there but key fields are `# TODO`. The compute file has the `aws_ecs_cluster` declared but no service, no task definition, no ALB target group attachment, no task role policy. You write all of that.
- **Stub** = a tiny placeholder. The Python `app.py` has one endpoint and a comment showing where to add the others. The Makefile `test` target is `@echo TODO`.

Everything tagged `# TODO` is yours to resolve. Run `grep -rn TODO .` to see all of them at once. Most are intentional — when in doubt, the marker text tells you what's expected.

---

## What you write (the ~11 hrs)

This is the work in priority order. Time estimates assume the target profile (2+ yrs DevOps, AWS-comfortable, may be first-time on OIDC + Secrets Manager ECS wiring).

| # | Surface | Where | Hours |
| - | --- | --- | ----- |
| 1 | Service code: 4 endpoints (`healthz`, `readyz`, `GET /v1/messages`, `POST /v1/messages`), structured JSON logs with `request_id`/`route`/`status`/`duration_ms`, one migration creating `messages` table | `service/{python,typescript}/` | 1.5 |
| 2 | Real `Dockerfile` (multi-stage, distroless or slim, non-root UID, `HEALTHCHECK`, ≤200 MB). **Delete `Dockerfile.example`.** | `service/{python,typescript}/Dockerfile` | 1.0 |
| 3 | Finish `infra/iam.tf` — the deploy-role trust policy `sub` claim scoped to `repo:<your-org>/<your-repo>:ref:refs/heads/main`. **The most-graded line.** | `infra/iam.tf` | 0.5–1.0 |
| 4 | Write `infra/compute.tf` — ECS Fargate service + task definition + task role + execution role (no `*` on IAM `Action`/`Resource`) + ALB target group + listener + security groups + task-def `secrets:` block resolving the RDS password from Secrets Manager | `infra/compute.tf` | 2.5–3.0 |
| 5 | Fill in `.github/workflows/ci.yml` job placeholders (lint, test, docker-build, trivy-scan, gitleaks-scan, terraform-validate). All credentials via OIDC. **No `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` anywhere.** | `.github/workflows/ci.yml` | 1.5 |
| 6 | `SPEC.md` (≤1 page), `JUDGEMENT.md` (≥1 specific catch), `WORK_LOG.md` (chronological), `RUNBOOK.md` (topology Mermaid + IAM/secrets/deploy paragraphs + **one** incident playbook + a "known gaps for production" note) | repo root | 3.0 |
| 7 | Buffer (IAM debugging, Trivy threshold tuning, AWS provider hallucinations) | — | 1.5 |
| **Total** | | | **~11** |

### Out of scope at this tier (do NOT add)

Call these out in `RUNBOOK.md` as known gaps for production:

- CloudWatch alarm + SNS topic.
- `cosign` image signing + `syft` SBOM generation.
- `backup.sh` / `restore.sh` scripts.
- A second incident playbook.
- The "update ECS task definition on every push" job in CI (push to ECR by digest is enough).

### Stretch tier (no penalty if skipped — small positive signal if shipped)

- Real `terraform apply` against your AWS account; service reachable on HTTPS at a live URL in this README's top section.
- OIDC trust policy pasted into `infra/README.md` with the branch-pinned `sub` claim visible.
- Tear the stack down within 14 days; keep the IaC.

**A wildcarded OIDC `sub` claim on the stretch tier scores worse than no deploy at all.**

---

## How we will review

| Step | What we do | What signals well |
| ---- | ---------- | ----------------- |
| 1 | Read `README` → `SPEC` → `JUDGEMENT` → `RUNBOOK` | Honest writing; specific catches in `JUDGEMENT.md`; runbook a teammate could follow |
| 2 | `make up`; hit `/healthz` and round-trip a `POST /v1/messages` then `GET /v1/messages` | Works on a fresh clone with no manual steps |
| 3 | `git log --oneline --reverse` | `SPEC.md` lands BEFORE any `.tf` or service code commit |
| 4 | Read every job in `.github/workflows/ci.yml` end to end | All credentials via OIDC; no static AWS keys; Trivy threshold defended |
| 5 | Read `infra/compute.tf` + finished `infra/iam.tf` line by line | No `*` on IAM `Action`/`Resource`; no hardcoded secrets; no `0.0.0.0/0` ingress outside the ALB; `sub` claim branch-pinned not `repo:*` |
| 6 | Walk your one incident playbook with you on the call | You can actually run the commands you wrote |

Failure modes that override the rubric:

- skipped `SPEC.md`
- skipped `JUDGEMENT.md`
- `*` in IAM policies
- secret hardcoded in any file (including the diff history — `git log -p | grep -i secret`)
- wildcarded OIDC `sub` claim
- CI red on the latest `main` commit without a written explanation

---

## Conventions

- **AWS region:** `ap-southeast-1` (Singapore) preferred. `us-east-1` accepted if defended in `JUDGEMENT.md`.
- **Resource naming:** prefix `dout-` (devops-take-home, short to fit AWS name limits). Override `name_prefix` in `terraform.tfvars` if you like.
- **Tagging:** `default_tags` is set in `infra/versions.tf` — every resource gets `Project=devops-eng-id-take-home`, `ManagedBy=terraform`. Add more in your own resources as needed.
- **Commit style:** atomic, named commits beat one dump. Use real `git log` discipline — it's reviewed.
- **AI use:** expected and encouraged. Disclose your tool stack in `JUDGEMENT.md`. We screen *against* undisclosed agent use.

---

## What this starter is NOT

- **Not a production reference.** This is a take-home starter. Some choices are explicitly simplified for scope (single root Terraform config, one log group, no Config/GuardDuty/CloudTrail wiring). A "what I would change for production" paragraph in `infra/README.md` is part of the rubric.
- **Not a full landing zone.** That's the v1 *compact* (15–20 hr) variant, which has you build the modules from scratch — and the senior `DevSecOps Lead` brief beyond that. This 12h variant is the **first 30 days** of the role: ship a service into infra that exists.
- **Not your final shape.** You will fork it, change it, and submit your fork. Just don't rewrite the pre-wired pieces without explicitly defending it.

---

## Questions during the take-home

You may ask questions. Email `aungpyaephyo-hx`. We will reply once per question, in writing, and copy it to your fork's `WORK_LOG.md` ourselves so it's audit-able. We will not give hints or help debug.

---

## Submitting

1. Push everything to your private fork.
2. Confirm `aungpyaephyo-hx` is a read collaborator.
3. Reply to the invite email with the fork URL.
4. We will schedule a 30-min walkthrough call within 5 working days. **No live-coding** — defend choices.

Good luck.

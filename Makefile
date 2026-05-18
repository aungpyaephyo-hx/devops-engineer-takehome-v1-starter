# HydraX DevOps Engineer take-home v1 starter — Makefile
#
# Targets prefixed with @echo are TODOs you should implement.
# Everything else is wired and should work on a fresh clone.

SHELL := /bin/bash

.PHONY: help up down logs ps test lint migrate seed build docker-build plan validate fmt clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

# --- Local dev loop (works out of the box) ---

up: ## Bring up Postgres + the service via docker compose
	docker compose up -d --build
	@echo "Service should be on http://localhost:8080 — try: curl localhost:8080/healthz"

down: ## Tear down docker compose
	docker compose down -v

logs: ## Tail service logs
	docker compose logs -f service

ps: ## docker compose ps
	docker compose ps

# --- Service-level targets (TODO: implement) ---

test: ## Run unit tests
	@echo "TODO: implement — should run pytest (Python) or jest/vitest (TypeScript)"
	@exit 1

lint: ## Run linters
	@echo "TODO: implement — should run ruff (Python) or eslint + tsc --noEmit (TypeScript)"
	@exit 1

migrate: ## Apply database migrations
	@echo "TODO: implement — should apply service/<lang>/migrations/*.sql"
	@exit 1

seed: ## Seed test data
	@echo "TODO (optional): implement if useful for local dev"

build: ## Compile the service (if applicable)
	@echo "TODO: implement — Python may no-op; TypeScript should run tsc"

docker-build: ## Build the service container
	@echo "TODO: implement — multi-stage, distroless/slim base, non-root UID, HEALTHCHECK, ≤200 MB"
	@exit 1

# --- Terraform targets (work once you've configured AWS creds + variables.tf) ---

fmt: ## terraform fmt
	cd infra && terraform fmt -recursive

validate: ## terraform init + validate
	cd infra && terraform init -backend=false && terraform validate

plan: ## terraform plan
	cd infra && terraform init && terraform plan -var-file=terraform.tfvars

apply: ## terraform apply (manual review required)
	cd infra && terraform init && terraform apply -var-file=terraform.tfvars

destroy: ## terraform destroy
	cd infra && terraform destroy -var-file=terraform.tfvars

clean: ## Remove local artefacts
	rm -rf infra/.terraform infra/.terraform.lock.hcl
	docker compose down -v 2>/dev/null || true

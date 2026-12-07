# Module 0: Foundation Improvement Plan

## 1. Objective

Convert the existing two-repository backend/frontend setup into the repeatable monorepo foundation required by the platform specification.

## 2. Current Baseline

- `lergga-server` and `lergga-client` are separate pnpm projects with independent lockfiles.
- The backend already has Express 5, strict TypeScript, Zod, Pino, pg, pg-boss, Vitest, ESLint, Prettier, Husky, health routes, Swagger, RLS transaction handling and Migration 001.
- The frontend already has Nuxt 4, Vue 3, Tailwind, Vitest and a shared layout shell.
- There is no workspace manifest or Turborepo configuration at the project root.
- The repository root has no Docker Compose file or visible `.github/workflows` CI configuration.
- ADR 001 and ADR 002 exist under `lergga-server/docs/ADR/`; the required UI-kit/database ADR set is incomplete.

## 3. Required Improvements

1. Add a root pnpm workspace and package scripts that run server/client lint, typecheck, test and build.
2. Add Turborepo task definitions and shared task dependencies/caching.
3. Add a Docker Compose stack for PostgreSQL 16, MinIO, and MailHog, plus root setup scripts.
4. Add one-root environment contract and `.env.example` files for backend and frontend.
5. Complete a real CI workflow for both projects: install, lint, typecheck, unit tests, integration tests, builds, dependency scan and secret scan.
6. Add missing ADRs for the UI kit and database tooling if not already documented elsewhere.
7. Document first-clone setup in the root README and add a bootstrap/seed script that creates a tenant and first Super Admin.
8. Verify clean clone, migration rollback, seed, backend startup, frontend startup and health/readiness checks.

## 4. Concrete File Targets

- Add `pnpm-workspace.yaml`, `turbo.json`, root `package.json`, `docker-compose.yml`.
- Add `.github/workflows/ci.yml` or equivalent project CI.
- Update the root `README.md`.
- Add or update `lergga-server/.env.example`, `lergga-client/.env.example`.
- Review `lergga-server/src/core/config/env.ts` and `lergga-server/src/core/database/transaction.ts`.
- Review `lergga-server/src/app.ts`, `lergga-server/src/modules/health/health.routes.ts`, and OpenAPI setup.
- Add ADRs in `lergga-server/docs/ADR/`.

## 5. Step Sequence

1. P0.S1 Complete monorepo and shared command setup.
2. P0.S2 Complete local infrastructure and environment validation.
3. P0.S3 Audit the API skeleton and close middleware gaps.
4. P0.S4 Verify migrations, RLS context, pool shutdown and transaction rollback.
5. P0.S5 Move or expose genuinely shared types/contracts to prevent backend/frontend drift.
6. P0.S6 Verify the web shell, typed API client and error states.
7. P0.S7 Implement CI and supply-chain/security checks.
8. P0.S8 Finalize documentation and ADR sign-off.

## 6. Acceptance and Gate P0

- A clean clone reaches a running app in under 15 minutes using the README.
- PostgreSQL 16, MinIO and MailHog start through one Compose command.
- Required environment variables fail fast at boot.
- Health live/ready endpoints and `/api/docs` work.
- Migration up/down and seed execution succeed.
- CI lint, typecheck, unit, integration, build and scans are green.

# Lergga

<p align="left">
  <img src="docs/assets/logo.png" alt="Lergga logo" width="200">
</p>

## 1. Project title and description

**Lergga** is a multi-tenant investment operations platform for fund and financial-services staff. It combines identity and access management, governance, investor and KYC workflows, accounting, investment operations, treasury, compliance, HR, notifications, and reporting in a modular TypeScript workspace.

The Nuxt 4 staff application and Express 5/PostgreSQL backend are maintained in a pnpm workspace alongside shared contracts. A live hosted demo is available at **https://lergga-cient.vercel.app** (see [Section 44](#44-installation-or-demonstration-instructions) for demo login details). This case study is not evidence that the full platform is certified for production use.

## 2. Project overview and background

Investment organizations coordinate sensitive operational work across many teams and systems. A platform for this environment must isolate tenants, preserve financial history, route approvals, record actions, and support regulated document and compliance workflows.

Lergga was built as an end-to-end reference implementation of those concerns. The repository includes 64 database migrations, 24 backend modules, 253 documented OpenAPI paths, 55 Vue route views, a shared workspace package, generated API types, demo data seeding scripts, unit and integration tests, browser tests, and CI checks.

## 3. Business problem being solved

The core problem is to provide operational software that is trustworthy enough for high-value financial decisions without relying only on application-level conventions.

- Prevent one organization or user from reading or changing another organization's records.
- Separate request and approval responsibilities for sensitive actions.
- Keep financial postings reversible and audit evidence tamper-evident.
- Centralize identity, role, document, notification, compliance, and treasury workflows.
- Provide a consistent API and interface across a growing set of operational modules.

## 4. Target users and stakeholders

Primary users include:

- Administrators
- Compliance officers and AML analysts
- Relationship managers
- Fund managers and fund accountants
- Accountants and finance approvers
- Treasury operators and petty-cash custodians
- HR managers
- Auditors and internal reviewers

Stakeholders include executive sponsors, operations teams, compliance and risk teams, finance teams, security reviewers, implementation partners, and platform engineers.

## 5. Project objectives

- Establish database-enforced tenant isolation.
- Implement secure authentication, MFA, refresh-token rotation, and role-based authorization.
- Create append-only audit evidence and maker-checker approval workflows.
- Build reusable storage, notification, document, queue, validation, and error-handling services.
- Model accounting and investment domains with decimal-safe financial values.
- Generate and verify the OpenAPI contract from the backend.
- Automate quality checks and migration validation in CI.
- Maintain a modular architecture that can grow one domain at a time.

## 6. My role and responsibilities

I served as the primary full-stack engineer and technical owner. My responsibilities included:

- Designing the modular monolith, database, API, and shared contract boundaries.
- Implementing tenant isolation, identity, MFA, RBAC, audit, and maker-checker workflows.
- Designing append-only migrations and financial data constraints.
- Building domain modules and reusable storage, notification, queue, and validation services.
- Building staff-facing Nuxt routes and permission-aware interfaces.
- Writing unit, integration, and browser tests.
- Implementing CI guards and API-contract verification.
- Creating local and production infrastructure configuration and operating scripts.

## 7. Team structure and collaboration

The repository is most accurately represented as a small senior-engineering ownership model rather than a large named delivery team:

```text
Product / domain owner
        |
        v
Full-stack platform engineer
   |              |
Backend/API    Frontend/UX
   |              |
Database / security / DevOps concerns
        |
        v
Review, test, and CI gates
```

Named team members and external decision makers are omitted unless they are represented by repository evidence.

## 8. Technology stack

| Layer | Technologies |
|---|---|
| Frontend | Nuxt 4, Vue 3, TypeScript, Pinia, Tailwind CSS 4 |
| Backend | Node.js 22, Express 5, TypeScript 5 |
| Database | PostgreSQL 16, `node-pg-migrate` |
| Authentication | Argon2id, JWT, rotating refresh tokens, TOTP MFA |
| Validation | Zod |
| Queue | BullMQ backed by Redis 7 |
| Shared contracts | `@lergga/shared` pnpm workspace package |
| Logging | Pino and Pino HTTP |
| API contract | OpenAPI, Swagger UI, `openapi-typescript` |
| Storage | Local, S3-compatible, and memory providers |
| Testing | Vitest, Supertest, Playwright, Testing Library, fast-check |
| Tooling | pnpm workspaces, Turborepo, ESLint, Prettier |
| Infrastructure | Docker Compose, GitHub Actions |

## 9. Core application modules and features

Backend modules include:

- Authentication and MFA
- Users and roles
- Approvals
- Audit
- Documents and signatures
- Notifications and reminders
- Investors and KYC
- Risk and screening
- CRM
- General ledger
- Investments and NAV
- Treasury
- HR
- Compliance
- Analytics
- Suitability
- Data protection
- Tenant administration
- Storage and health

The frontend provides 55 Vue route views covering staff workspaces for tenant and user/role administration, governance and approvals, audit and hash-chain verification, investors and categories, KYC, AML screening/monitoring/watchlist, risk questionnaires, suitability, data protection, documents and e-signatures, notifications and reminders, analytics and exports, CRM, HR, general ledger, investments, treasury (including petty cash, AP, AR, budgets, and FX), security/MFA settings, and dashboards, alongside public marketing and legal pages.

<!-- Screenshot to add here — product dashboard (`docs/assets/case-study-dashboard.png`): Capture the staff dashboard in a desktop browser view. Frame the shot to show the navigation, portfolio or operational summary cards, and a recent approvals/activity panel. Populate it with synthetic data; hide tenant names, account identifiers, and any real financial values. -->

## 10. System architecture

```mermaid
flowchart LR
    U[Staff browser] --> C[Nuxt 4 application]
    C -->|Bearer JWT and OpenAPI contract| A[Express API]
    A --> M[Route and validation middleware]
    M --> S[Controllers and services]
    S --> R[Repositories]
    R --> P[(PostgreSQL 16)]
    S --> J[BullMQ workers]
    J --> Rds[(Redis 7)]
    S --> O[Storage providers]
    S --> N[Notification adapters]
    O --> L[Local filesystem]
    O --> X[S3-compatible object storage]
    N --> E[SMTP or email adapter]
```

The backend is a modular monolith: modules keep explicit boundaries, but a single deployable API owns the shared platform infrastructure and database.

## 11. Architecture decisions and trade-offs

| Decision | Benefit | Trade-off |
|---|---|---|
| Modular monolith | Strong boundaries without distributed-system complexity | Requires discipline to prevent cross-module coupling |
| PostgreSQL RLS | Tenant isolation at the database boundary | Session context and role configuration are operationally sensitive |
| Append-only audit | Detectable history and stronger accountability | Storage and verification costs grow with audit volume |
| Maker-checker | Separation of duties for sensitive actions | More workflow latency and state to manage |
| Redis/BullMQ jobs | Retries, scheduling, workers, and dead-letter routing | Requires Redis availability and operational monitoring |
| OpenAPI generation | Prevents API/client contract drift | Generated artifacts require CI and review discipline |

## 12. Frontend architecture

- Nuxt 4 file-based routing, layouts, and server routes (e.g., `/api/contact`).
- Vue 3 Composition API.
- Pinia for state that needs a shared store.
- Composables for API access, session state, permissions, and UI concerns.
- Route middleware for authenticated and guest journeys.
- Backend-derived permissions for navigation and action visibility.
- Access and refresh token handling kept in memory where possible.
- Standard API success/error envelopes normalized at the client boundary.
- Generated TypeScript types derived from the backend OpenAPI document.
- Vitest/Testing Library for units and Playwright for browser workflows.

## 13. Backend architecture

The server follows:

```text
Routes -> middleware -> controllers -> services -> repositories -> PostgreSQL
```

- Routes bind validation, authentication, authorization, and controllers.
- Controllers extract validated input and serialize responses.
- Services own business rules and transaction boundaries.
- Repositories execute tenant-aware SQL.
- Core infrastructure supplies configuration, jobs, storage, logging, security, and API contracts.

## 14. API architecture and documentation

The API uses `/api/v1` and standardized envelopes:

```json
{
  "data": {},
  "meta": {
    "page": 1,
    "pageSize": 20,
    "total": 1
  }
}
```

Error responses are normalized:

```json
{
  "error": {
    "code": "NOT_FOUND",
    "message": "The requested resource was not found",
    "details": {},
    "requestId": "req-example"
  }
}
```

Swagger UI is available at `/api/docs` (disabled by default in production unless `ENABLE_SWAGGER_IN_PROD=true`), and `lergga-server/openapi.json` (253 paths) is generated for the frontend contract. `pnpm api:check` verifies generated artifacts do not drift.

## 15. Database design and ER diagrams

Core entities are grouped around tenant, identity, governance, documents, investors, accounting, investment operations, treasury, HR, compliance, and analytics.

```mermaid
erDiagram
    TENANTS ||--o{ USERS : owns
    TENANTS ||--o{ ROLES : owns
    USERS ||--o{ USER_ROLES : has
    ROLES ||--o{ USER_ROLES : assigned
    ROLES ||--o{ ROLE_PERMISSIONS : contains
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : grants

    TENANTS ||--o{ DOCUMENTS : owns
    DOCUMENTS ||--o{ DOCUMENT_VERSIONS : has
    TENANTS ||--o{ APPROVAL_REQUESTS : owns
    APPROVAL_REQUESTS ||--o{ APPROVAL_DECISIONS : has

    TENANTS ||--o{ INVESTORS : owns
    INVESTORS ||--o{ INVESTOR_PROFILES : has
    TENANTS ||--o{ JOURNAL_ENTRIES : owns
    JOURNAL_ENTRIES ||--o{ JOURNAL_LINES : contains
```

## 16. Database relationships and constraints

- Tenant-owned business tables carry `tenant_id` and foreign keys to `tenants`.
- Tenants own users, roles, permissions, documents, investors, and financial records.
- Junction tables represent user-role and role-permission relationships.
- Journal entries relate to one or more journal lines.
- Document entities can own versions, legal holds, integrity checks, and signatures.
- Approval requests own decisions and payload snapshots.
- Migration constraints include primary keys, foreign keys, enums/check constraints, uniqueness, and timestamps.
- Posted journal records use database triggers to reject updates, deletes, and post-posting line inserts.

## 17. Database indexing and optimization

The migrations include targeted indexes for lookup, tenant filtering, foreign keys, status, and time-based operations. Recommended index management is:

- Measure with `EXPLAIN (ANALYZE, BUFFERS)` before adding an index.
- Preserve indexes that support tenant plus status, type, and date predicates.
- Add composite indexes to match real query predicates and ordering.
- Avoid redundant indexes on low-cardinality columns unless workloads justify them.
- Verify write-cost impact for audit, journal, and notification volumes.
- Add pagination indexes that match stable sort keys.

Because runtime data is not included, no benchmark is claimed here.

## 18. Authentication and authorization

Authentication includes:

- Argon2id password hashing.
- Short-lived JWT access tokens.
- Refresh tokens stored as hashes with rotation and reuse-family revocation.
- TOTP MFA and recovery codes.
- Password reset and email verification flows.
- Account lockout after repeated failures.
- Authentication middleware that derives tenant context from verified token claims.

Authorization is enforced in middleware and in database RLS policies.

## 19. Role-based access control (RBAC)

Permissions follow `module.resource.action` keys. Middleware supports:

- `requirePermission`
- `requireAnyPermission`
- `requireAllPermissions`

Roles map to permissions through junction tables. System permissions and system roles are protected from tenant modification. A last-active-Super-Admin invariant prevents a tenant from removing its only administrative owner.

<!-- Screenshot to add here — role permissions (`docs/assets/case-study-role-permissions.png`): Capture the role-management page with one fictional role selected and its permission list or matrix visible. Show a few enabled and disabled permissions so the access-control view is understandable; exclude real user and tenant details. -->

## 20. Core business workflows

Representative flows include:

```mermaid
sequenceDiagram
    actor Maker
    actor Approver
    participant API
    participant DB
    Maker->>API: Submit sensitive action
    API->>DB: Create approval request and audit event
    DB-->>API: Pending
    Approver->>API: Approve request
    API->>DB: Record decision and verify policy
    alt Threshold reached
        DB->>DB: Execute registered handler transactionally
        DB-->>API: Approved and executed
    else Threshold not reached
        DB-->>API: Approved, still pending
    end
```

<!-- Screenshot to add here — approval workflow (`docs/assets/case-study-approval-workflow.png`): Capture a single approval-request detail page. Include the request summary, its pending/approved state, the maker-to-approver steps, and the decision timeline. Use fictional names and IDs, and remove sensitive payload details. -->

Other sequences include login/MFA, password reset, document upload and integrity verification, KYC screening, journal posting, and e-signature completion.

## 21. Key engineering implementations

- Transaction-local PostgreSQL tenant context with a non-superuser runtime role assertion (`lergga_app`) and version-compatible view security policies.
- Tenant RLS on tenant-owned tables.
- Append-only, hash-chained audit events.
- Immutable posted journal triggers (blocking updates, deletes, and post-posting line inserts).
- Redis-backed tenant-scoped idempotency and distributed rate limiting.
- Refresh-token reuse detection.
- TOTP and recovery-code implementation.
- Maker-checker policy engine.
- Pluggable storage providers.
- File MIME and magic-byte validation.
- Notification, reminder, document-integrity, screening, and async analytics export (PDF/XLSX/CSV) workers.
- Google Service Account RS256 OAuth2 token exchange with automatic refresh for FCM push notifications.
- OpenAPI export and generated frontend types.
- Reproducible demo data seeding scripts (`seed:demo`, `seed:demo:reset`, `seed:demo:prod`, and `seed:demo:prod:reset`).
- Migration and permission route guards in CI.

## 22. Technical deep dives

### Tenant context

The verified JWT supplies tenant identity. The database transaction helper sets `app.tenant_id` before queries and clears it after commit or rollback. RLS compares tenant-owned data against that transaction-local setting.

### Audit chain

An audit event includes a hash of its data and the previous event hash. Update and delete operations are blocked with a database trigger. Verification walks the chain and identifies the first broken link.

### Storage

The storage abstraction supports put, get, delete, existence, metadata, and signed URL operations. Adapters cover local disk, S3-compatible services, and memory-backed tests.

### Financial data

PostgreSQL `numeric` columns and decimal-aware application dependencies avoid floating-point financial arithmetic. Corrections use reversing entries rather than edits or deletes.

### Journal posting

The ledger controller validates line account and currency data, accepts an idempotency key from the body or `Idempotency-Key` header, and evaluates whether manual journal posting requires approval. Draft journals use a separate create-void lifecycle. Posted journals are reversed through a dedicated reversal endpoint with a reversal date and optional reason. Period overrides are detected from the authenticated user's permissions.

## 23. Third-party integrations

The implementation defines adapters for:

- PostgreSQL
- S3/MinIO or compatible object storage
- SMTP/MailHog
- Email, SMS, push, and in-app notifications
- ClamAV-compatible antivirus scanning
- Redis 7 + BullMQ jobs

Integration defaults include Docker Compose services for PostgreSQL, Redis, MinIO, and MailHog. External production credentials should be supplied through a secrets manager and never committed.

## 24. Transaction management and data consistency

Database mutations run within ambient transactions where the audit event and business action must remain atomic. Tenant context is set transaction-locally. Approvals and execution handlers run in their service-defined transaction boundaries.

Consistent patterns include:

- `runInTransactionWithTenant`
- Append audit events inside the same transaction
- Reject invalid state transitions
- Use constraints and triggers for invariants
- Reverse posted journals instead of mutating history

## 25. Background jobs and queue processing

Redis 7 and BullMQ are used for notification, document integrity, reminder, screening, analytics refresh, and async analytics export (PDF, XLSX, and CSV artifact generation) workers. Workers are isolated in modules and support delays, retries, recurring schedules, and dead-letter routing.

Operational concerns include:

- Idempotent handlers
- Retry and failure visibility
- Transactional job creation where practical
- Tenant context attached to worker work
- Dedicated monitoring for stuck or failed jobs

## 26. Error handling and logging

The API has shared error classes and middleware that map failures to the standard error envelope. Pino emits structured logs; request middleware adds correlation IDs.

Logs should exclude passwords, access/refresh tokens, MFA codes, private keys, and unnecessary PII. Denied authorization decisions are auditable, and request references help users and support staff correlate a failure.

## 27. Application security considerations

- Helmet security headers, HSTS configuration, and `trust proxy` support.
- CORS allowlists.
- Tiered Redis-backed IP rate limits and tenant-scoped idempotency keys.
- 1 MB JSON/URL-encoded body limits.
- Argon2id passwords and short-lived JWTs.
- Refresh-token family revocation.
- MFA and recovery codes.
- Transaction-local tenant RLS enforced with a startup non-superuser database role assertion (`lergga_app`).
- Immutable and append-only audit/financial records (including posted journal line insert immutability).
- Compliance read audits and compliance hold controls.
- File validation through declared MIME type, magic bytes, and signed URLs.
- Zod validation at request boundaries.
- TLS/STARTTLS SMTP transport support and FCM push OAuth2 service-account authentication (with silent mock fallbacks disallowed in production).
- Swagger UI disabled by default in production (`ENABLE_SWAGGER_IN_PROD=true` opt-in).
- Dependency audit and secret scanning in CI.
- Environment validation that fails fast (including enforcing `STORAGE_PROVIDER=s3` and explicit `CORS_ORIGIN` in production).

## 28. Performance and scalability considerations

Current strengths include centralized SQL access, explicit pagination, permission caching, generated contracts, and worker-based background processing.

Before horizontal scale, validate:

- PostgreSQL connection pooling and RLS transaction behavior.
- Index plans for tenant, status, date, and relation-heavy queries.
- Queue throughput and retry policy.
- Object-storage and document-size limits.
- Cache invalidation for tenant and permission state.
- Audit and notification volume growth.
- P95/P99 latency and database wait metrics.
- Horizontal worker concurrency and idempotency.

No production load benchmark or capacity claim is included in this repository snapshot.

## 29. Testing strategy and examples

The test strategy combines:

- Unit and property-based tests (`fast-check`) for services, double-entry ledger invariants, crypto, validation, and adapters.
- Integration tests for PostgreSQL transactions and tenant isolation.
- Penetration-style tests for privilege escalation and cross-tenant access.
- Security guards for transactionally recorded audit events and permission routes.
- Migration guards for tenant isolation.
- Browser tests for critical staff workflows.
- API contract drift checks.

Representative commands:

```bash
pnpm test:unit
pnpm test:integration
pnpm --filter lergga-client test:e2e
pnpm guard:audit
pnpm guard:routes
pnpm guard:migrations
```

Repository snapshot: 113 backend test source files and 10 client test source files (7 Vitest unit/component tests and 3 Playwright browser specs) were found.

## 30. CI/CD pipeline

GitHub Actions provisions PostgreSQL 16 and Redis 7 and runs:

1. Frozen pnpm dependency installation.
2. Ephemeral test credentials and non-bypass application database role (`lergga_app`) creation.
3. Migration up/down/up verification and application schema/table grants.
4. Audit, route, and migration guards.
5. OpenAPI contract drift verification.
6. Lint and strict typecheck.
7. Unit and integration tests.
8. Frontend and backend builds.
9. Dependency audit (`pnpm audit --audit-level high`).
10. Secret scanning (`gitleaks`).

The CI aggregates step outcomes and fails if any quality gate fails.

## 31. Deployment architecture

A typical production topology is:

```mermaid
flowchart LR
    Internet --> LB[Load balancer or reverse proxy]
    LB --> W[Nuxt application instances]
    LB --> A[Express API instances]
    A --> PG[(PostgreSQL primary)]
    PG --> PR[(Read replica, optional)]
    A --> B[(Redis 7 + BullMQ)]
    A --> S[(S3-compatible object storage)]
    A --> M[SMTP provider]
    A --> AV[Antivirus service]
```

Deployment should run migrations before serving a new application version, use separate secrets for each environment, and apply database backup and restore procedures.

## 32. Infrastructure and server configuration overview

Local Compose services (`docker-compose.yml`) provide PostgreSQL, Redis, MinIO, and MailHog. The production Compose stack (`docker-compose.prod.yml`) builds multi-stage images for the Express API server and Nuxt 4 client alongside Redis 7 and MinIO, connecting to an external PostgreSQL database using the non-superuser `lergga_app` role (two-role setup with a separate migration/admin role). The backend requires:

- PostgreSQL connection settings (non-superuser `lergga_app` runtime role, plus optional `DATABASE_ADMIN_URL` for migrations/bootstrapping).
- Redis connection settings.
- JWT, refresh-token, export-signing, and storage-signing secrets.
- An encryption master key.
- CORS origins (explicit allowlist required in production) and optional `TRUST_PROXY_HOPS`.
- Storage provider settings (`STORAGE_PROVIDER=s3` enforced in production).
- SMTP settings (with TLS/STARTTLS support).
- Optional antivirus and environment-driven SMS/push notification configuration (including FCM service-account OAuth2 credentials).

The example environment file describes local configuration names. Production environments should use managed secrets and TLS.

## 33. Monitoring, maintenance and backups

Minimum operational telemetry should include:

- API health and readiness.
- Request latency and error-rate dashboards.
- Database connection, lock, replication, and disk metrics.
- Queue depth, failed jobs, retries, and worker liveness.
- Audit-chain verification status.
- Storage integrity failures.
- Backup age and restore-test status.

Infrastructure scripts cover:

- [Database backup](infra/scripts/backup-postgres.sh)
- [Database restore](infra/scripts/restore-postgres.sh)
- [Launch smoke test](infra/scripts/smoke-test.sh)

Backups should be encrypted, retained according to policy, isolated from the application credentials, and periodically restored into a test environment.

## 34. Engineering challenges encountered

Representative challenges include:

- Maintaining tenant isolation across every tenant-owned table.
- Preventing security and governance bypasses in both route and database layers.
- Keeping audit evidence atomic with business mutations.
- Applying dual control without unsafe self-approval or duplicate voting.
- Ensuring financial values avoid floating-point arithmetic.
- Preventing migration drift after append-only releases.
- Keeping generated API contracts aligned with runtime responses.
- Designing storage validation against disguised or malicious files.

## 35. Problem-solving approaches and solutions

- Added tenant-context helpers and RLS migration guards.
- Used database triggers to enforce audit and journal immutability.
- Centralized permission middleware and permission-key registries.
- Added approval policy validation and registered execution handlers.
- Used decimal-safe types and database numeric columns.
- Used append-only migrations and migration up/down/up CI verification.
- Generated API types and checked them in CI.
- Added magic-byte and executable-signature validation for uploads.
- Added integration and penetration-style tests around real database behavior.

## 36. Important technical decisions and trade-offs

- PostgreSQL RLS adds operational complexity but provides stronger isolation than API filtering alone.
- A modular monolith improves delivery speed and transaction boundaries but must avoid repository-level cross-module coupling.
- Redis 7 and BullMQ provide dedicated retries, scheduling, and dead-letter routing, but add an operational dependency compared to a database-backed queue.
- Append-only audit and immutable journals improve evidence but increase storage and require explicit correction workflows.
- In-memory frontend tokens reduce persistent XSS exposure but require careful refresh and session recovery behavior.
- Strict validation improves trust but requires versioning and user-facing error handling for evolving contracts.

## 37. Measurable outcomes and project impact

Repository-backed measures:

- 64 database migrations.
- 24 backend modules.
- 253 documented OpenAPI paths.
- 55 Vue route views.
- 113 backend test source files.
- 10 client test source files (7 Vitest + 3 Playwright E2E).
- Migration reversal, audit, route, API-contract, lint, typecheck, test, build, dependency, and secret checks in CI.

The repository does not contain production traffic, uptime, cost, incident, or adoption metrics. Those values should not be inferred or presented as achieved outcomes.

## 38. Screenshots and UI demonstrations

No screenshots are currently committed. The descriptions above specify what to capture and where each screenshot belongs in the case study. UI routes also exist for login, MFA, tenant administration, role permissions, audit, investors, KYC, compliance, suitability, data protection, documents, notifications, reminders, signatures, CRM, treasury, HR, ledger, investments, and analytics.

Before publishing screenshots, use only test or synthetic data. Remove tenant names, email addresses, IDs, MFA values, tokens, and organization branding.

## 39. System architecture diagrams

The primary system and deployment diagrams appear in the architecture and deployment sections. Additional diagrams should be added only after they are derived from the deployed implementation.

## 40. Database ER diagrams

The sanitized Mermaid ER diagram is provided above. A detailed physical ERD would require adding schema documentation with only approved field names and no credentials or real customer data.

## 41. Workflow and sequence diagrams

The maker-checker sequence and system architecture diagrams demonstrate key flows. Additional sequence diagrams can cover:

- Login and MFA challenge.
- Password reset and session termination.
- Upload, scan, quarantine, and approved purge.
- KYC case and AML screening.
- Journal draft, approval, posting, and reversal.
- Notification creation, queue delivery, retry, and acknowledgement.

## 42. Sanitized code examples

Tenant transaction helper:

```ts
await runInTransactionWithTenant(tenantId, async (client) => {
  await client.query(
    "INSERT INTO audit_events (tenant_id, event_type) VALUES ($1, $2)",
    [tenantId, "users.updated"],
  );
});
```

Standard permission middleware:

```ts
router.patch(
  "/users/:id",
  authenticate,
  requirePermission("users.user.update"),
  validate(updateUserSchema),
  usersController.update,
);
```

## 43. API request and response examples

Login request:

```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "operator@example.test",
  "password": "<redacted>"
}
```

Success response:

```json
{
  "data": {
    "accessToken": "<redacted>",
    "mfaRequired": false
  }
}
```

Approval decision request:

```http
POST /api/v1/approvals/requests/request-example/decide
Authorization: Bearer <redacted>

{
  "decision": "approve",
  "comment": "Approved after review"
}
```

## 44. Installation or demonstration instructions

### Live demo

A hosted demo environment seeded with synthetic data (`Meridian Capital Partners`, tenant slug: `meridian-capital`) is available at:

- **URL:** https://lergga-cient.vercel.app
- **Password (all demo accounts):** `MeridianDemo2026!`

| Role | Email | Persona |
|---|---|---|
| Super Admin | `admin@meridiancapital.demo` | Elena Vance (Managing Partner & CEO) |
| Tenant Admin | `ops.admin@meridiancapital.demo` | Marcus Thorne (Chief Operating Officer) |
| Fund Manager | `cio@meridiancapital.demo` | David Okafor (Chief Investment Officer) |
| Fund Accountant | `fund.acct@meridiancapital.demo` | Priya Nair (Senior Fund Accountant) |
| Compliance Officer | `compliance@meridiancapital.demo` | Claire Beaumont (Chief Compliance Officer) |
| Relationship Manager | `ir@meridiancapital.demo` | Samuel Adeyemi (Head of Investor Relations) |
| Finance Approver | `treasury@meridiancapital.demo` | Hannah Lindqvist (VP of Treasury & Finance) |
| HR Manager | `hr@meridiancapital.demo` | Amara Mensah (People & Culture Director) |
| Auditor | `audit@meridiancapital.demo` | Julian Keller (Internal Audit Lead) |

All accounts, investors, funds, ledger entries, treasury transactions, HR records, and compliance alerts in the demo environment are synthetic and generated by `lergga-server/src/scripts/seed/seedDemo.ts`.

### Local setup

Requirements:

- Node.js 22+
- pnpm 9+
- Docker Compose

```bash
pnpm install
cp .env.example .env
docker compose up -d
pnpm migrate:up
pnpm --filter lergga-server seed:demo # optional synthetic demo data
pnpm dev
```

Useful services:

| Surface | Address |
|---|---|
| Staff application | `http://localhost:3000` |
| API | `http://localhost:4000/api/v1` |
| Swagger | `http://localhost:4000/api/docs` |
| PostgreSQL | `localhost:5432` |
| MinIO console | `http://localhost:9001` |
| MailHog | `http://localhost:8025` |
| Redis | `localhost:6379` |

Run quality checks:

```bash
pnpm lint
pnpm typecheck
pnpm test:unit
pnpm test:integration
pnpm build
pnpm api:check
```

## 45. Limitations and known constraints

- The repository does not prove regulatory, audit, or financial-certification compliance.
- While all 24 backend domain areas have corresponding staff UI views, some backend endpoints or secondary workflows may not yet be surfaced in the frontend.
- Production capacity benchmarks are absent.
- Screenshots and deployment evidence are not included.
- External systems require credentials and environment-specific configuration.
- Local Compose settings are development defaults, not hardened production infrastructure.
- Database backup, monitoring, and alerting scripts require environment-specific review.
- Job delivery, antivirus, and notification adapters may require production providers.

## 46. Lessons learned

- Isolation is safest when it is enforced in both application and database layers.
- Security invariants should be tested with real database roles and transactions.
- Append-only data makes correction and deletion workflows explicit.
- An OpenAPI contract becomes more valuable when CI prevents drift.
- Module boundaries reduce complexity, but repository and service boundaries still need automated guards.
- Demonstrating absence of evidence is better than claiming an outcome not measured.
- Sanitized examples and diagrams are essential when real financial data cannot be shared.

## 47. Future improvements and roadmap

1. Add production telemetry, SLOs, dashboards, and alert policies.
2. Complete API and UI integration for every implemented module.
3. Add scheduled restore tests and backup verification.
4. Add load and soak tests with measurable thresholds.
5. Introduce explicit data-retention and legal-hold policy automation.
6. Add a dedicated read replica and cache tier only after profiling.
7. Publish sanitized screenshots and approved architecture exports.
8. Add threat-model and compliance evidence reviews for target jurisdictions.
9. Add deployment manifests for managed Kubernetes or a simpler platform.

## 48. Project confidentiality and intellectual property disclaimer

This repository is a technical case study. Organization names, customers, credentials, financial records, screenshots, and proprietary workflows must not be inferred or added without authorization.

Before sharing publicly, reviewers should verify:

- No secrets or private environment files are committed.
- No real customer or employee data is present.
- No protected source, branding, or third-party assets are reproduced without permission.
- Dependencies and assets comply with their licenses.
- Production endpoints and infrastructure identifiers are removed.
- Audit and financial examples remain synthetic and clearly marked.

The architecture and code demonstrate engineering concepts; they do not transfer any right to reuse proprietary business requirements or confidential materials outside the terms of the repository and applicable agreements.



# Multivendor Investment Platform: Modules and Features

*A module-by-module breakdown with detailed features and a step-by-step build sequence. Derived from the AI Agent Build Playbook. Stack: Nuxt 4, Express, PostgreSQL, Redis/BullMQ, TypeScript.*

## 1. Project Summary

The project is a **multi-tenant platform for investment managers, fund administrators and similar financial institutions**. Each tenant (vendor) is an independent organization with its own users, investors, products, ledgers and documents. Tenants never see each other's data. Isolation is enforced with a `tenant_id` on every business table and PostgreSQL Row Level Security.

The platform is a **modular monolith**: one deployable application with strict boundaries between modules. Modules talk to each other only through service interfaces and domain events, never by reading each other's tables.

Scope note: v1 is for staff users only. An investor-facing portal is out of scope.

### How to read this document

Each module lists its purpose, its features, the key rules it enforces, and the numbered build steps in the order they should be executed. Every phase ends with a **gate**, a human sign-off that must pass before the next phase starts. This matches a step-by-step way of working: one step at a time, verified, then the next.

## 2. Module Map and Build Order

| Phase | Module | Outcome | Depends on |
| --- | --- | --- | --- |
| 0 | Foundation | Repo, CI, local environment, running empty app | None |
| 1 | Administration and Security | Tenants, users, roles, MFA, audit log, approval engine | 0 |
| 2 | Shared Services | Document repository, e-signature, notifications | 1 |
| 3 | Client and Investor Management | Investor records, KYC/AML, risk profiling, CRM | 1, 2 |
| 4 | Accounting Core | Chart of accounts, general ledger, journals, periods | 1 |
| 5 | Asset and Investment Management | Products, market data, NAV, portfolios, rebalancing | 3, 4 |
| 6 | Treasury and Finance | AP, AR, petty cash, budgets, reconciliation, statements | 4, 5 |
| 7 | HR and Operations | Employees, payroll, leave, tasks, performance | 1, 4 |
| 8 | Compliance and Risk | AML monitoring, stress tests, exposure, limits | 3, 5 |
| 9 | Business Intelligence and Analytics | Dashboards, exports, forecasts, churn model | 5, 6, 8 |
| 10 | Hardening and Launch | Security review, performance, backup, go-live | All |

Phases 2, 3 and 4 can run in parallel only if separate teams or agents work in separate modules and the Phase 1 contracts are stable.

## 3. Module Specifications

### Module 0: Foundation

**Purpose:** a safe, repeatable base so every later step lands on working tooling.

**Features**

- Monorepo with pnpm workspaces and Turborepo, shared TypeScript config, ESLint, Prettier, pre-commit hooks and commit-message linting.
- Local environment through Docker Compose: PostgreSQL 16, Redis 7, MinIO for S3-compatible storage, MailHog for email testing. Environment variables validated at boot; the app refuses to start if any are missing.
- API skeleton: Express, structured JSON logging (pino), request ID middleware, central error handler, Helmet, CORS, and `/health/live` and `/health/ready` endpoints.
- Database layer: connection pool, migration tool, first migration (tenants, `pgcrypto`, `citext`) and a transaction helper that sets `app.tenant_id` for Row Level Security.
- Shared package holding Zod schemas, error codes, pagination types and the permission key registry, used by both web and API.
- Web skeleton: Nuxt 3 layout with sidebar and top bar, typed API client, error toast pattern.
- CI pipeline: install, lint, typecheck, unit tests, integration tests with a Postgres service, build, dependency scan and secret scan.
- Documentation: `ASSUMPTIONS.md`, three architecture decision records (multi-tenancy, UI kit, database tooling) and an OpenAPI scaffold at `/api/docs`.

**Build steps**

1. P0.S1 Monorepo setup
2. P0.S2 Local environment
3. P0.S3 API skeleton
4. P0.S4 Database layer
5. P0.S5 Shared package
6. P0.S6 Web skeleton
7. P0.S7 CI pipeline
8. P0.S8 Docs and ADRs

**Gate P0:** a clean clone reaches a running app in under 15 minutes using the README only. CI is green. ADRs are approved.

### Module 1: Administration and Security

**Purpose:** identity, access control, audit and approvals. Nothing else is built until this is solid, because every later module depends on it.

**Features**

- **Tenant management:** tenant records with name, slug, base currency, status and settings. A bootstrap script creates a tenant and its first Super Admin.
- **User management:** create, edit, deactivate and lock users; assign roles; list and revoke active sessions. The last Super Admin cannot be removed.
- **Authentication:** Argon2id password hashing (minimum 12 characters), short-lived access tokens, rotating refresh tokens stored hashed, logout, and password reset by email. Reuse of a refresh token revokes the whole token family.
- **Lockout:** five failed attempts lock the account for 15 minutes, and every failure is audited.
- **Multi-factor authentication:** TOTP with recovery codes. Roles can be flagged "MFA required", and users cannot disable MFA if their role requires it.
- **Role-based access control:** permission keys in the form `module.resource.action` held in one shared registry. Seeded system roles (Super Admin, Compliance Officer, Fund Manager, Fund Accountant, Accountant, Finance Approver, Relationship Manager, Petty Cash Custodian, HR Manager, Auditor) plus custom roles. A `requirePermission` middleware guards every sensitive endpoint, and denials are audited.
- **Audit trail:** every create, update, delete, approval, login and permission change writes an event inside the same transaction. The log is append-only and hash-chained so tampering is detectable, with a `verify-chain` endpoint.
- **Approval engine (maker-checker):** configurable policies per action with minimum approvers and amount thresholds. Requesters can never approve their own request, approvers must be distinct, requests expire, and the approved action executes exactly once through a registered handler.
- **Segregation of duties:** an SoD matrix and an automated conflict check when roles are assigned.

**Build steps**

1. P1.S1 Tenant and user tables with RLS
2. P1.S2 Password auth
3. P1.S3 Audit core
4. P1.S4 RBAC engine
5. P1.S5 User and role management API
6. P1.S6 MFA
7. P1.S7 Approval engine
8. P1.S8 Web auth and admin screens (login, security page, user management, permission matrix editor, approval inbox, audit viewer with CSV export)
9. P1.S9 Security tests and OWASP review

**Gate P1:** a human reviews the audit chain, the maker-checker rules and the tenant isolation suite. No later phase may bypass `requirePermission`, `AuditService` or the approval engine.

### Module 2: Shared Services (Documents and Notifications)

**Purpose:** two reusable services that later modules plug into. KYC needs documents; reminders and alerts need notifications.

**Features: Document repository**

- Upload with type allow list, size limits and magic-byte checks.
- Versioning: a document is never overwritten. Each upload creates a new version with a SHA-256 hash, and earlier versions stay retrievable.
- Short-lived signed download URLs after a permission check. Every view and download is written to an access log.
- Documents attach to entities (investor, product, employee, invoice) and inherit that module's permissions through an access resolver.
- Categories, confidentiality levels, metadata search, retention dates and legal hold. Deletion is soft, and a purge needs two approvers.
- Antivirus scan hook with quarantine status, plus a background job that re-verifies file hashes.
- Storage abstraction with local and S3-compatible adapters, switchable by environment variable.

**Features: E-signature**

- Signature requests with one or more signers and optional signing order.
- Unique token links and a public signing page. Signing records timestamp, IP address, user agent and a typed or drawn signature.
- When all signers finish, a sealed PDF with a certificate page is stored as a new document version. Tampered tokens are rejected.
- Built behind a provider interface so a third-party e-signature service can be added later.

**Features: Notifications**

- Templates (Handlebars with an allow list of variables), per-channel and per-locale.
- Channels: email, SMS and push, each behind an adapter. Queued through `Redis / BullMQ`, with retry, exponential backoff, dead-letter routing and delivery status tracking.
- Opt-in and opt-out preferences. Mandatory regulatory notices can override opt-out.
- Reminder scheduler: rules evaluate triggers daily (document expiry now; maturity, renewal and review dates later) and enqueue one notification per target, idempotently.

**Build steps**

1. P2.S1 Storage abstraction
2. P2.S2 Document repository
3. P2.S3 Document permissions and entity linking
4. P2.S4 Antivirus and integrity hooks
5. P2.S5 Notification engine
6. P2.S6 SMS and push adapters
7. P2.S7 Reminder scheduler
8. P2.S8 E-signature flow
9. P2.S9 Web document and notification screens

**Gate P2:** a human uploads, versions, signs and downloads a file, sends a test email, and confirms the SMS and push stubs. Access logs are verified.

### Module 3: Client and Investor Management

**Purpose:** a trustworthy investor master record with KYC/AML, risk profiling and CRM.

**Features: Investor master data**

- Individual and corporate investor profiles, related parties (directors, beneficial owners) with ownership percentage and PEP flags, and verified bank accounts.
- Sensitive fields (national ID, tax ID, account numbers) are encrypted, masked in lists and revealed only with a dedicated, audited permission.
- Per-tenant investor numbering that never collides under concurrency, and duplicate warnings on ID number, email, or name plus date of birth.
- Investor categories with configurable rules and auto-suggested assignment.
- CSV import with a dry run and validation report; bad rows never cause partial commits.

**Features: KYC and AML screening**

- Investor status flow: draft, kyc\_pending, kyc\_review, approved or rejected, active, suspended, closed. Only active investors may transact.
- KYC case workflow with required documents per investor type and risk level, reviewer assignment and a state machine that rejects invalid transitions.
- Maker-checker on KYC decisions. The preparer cannot approve, and high-risk cases need two approvers plus compliance sign-off.
- Screening for sanctions, PEP and adverse media through a provider interface (manual list and CSV watchlist upload first), run at onboarding and on a schedule. A match creates a review case. Nobody is auto-rejected, and each resolution needs a reason.
- Periodic review dates derived from risk level, with reminders.

**Features: Risk profiling**

- Versioned, configurable questionnaires and a pure-function scoring engine that maps scores to levels (Conservative through Aggressive).
- Assessments expire and trigger reminders. Manual overrides need a reason and approval.
- Suitability check input for Phase 5: a product above the investor's risk level is blocked unless an override is approved.

**Features: CRM**

- Interaction log, tasks with due dates, leads and configurable pipeline stages.
- Lead conversion to investor with history preserved. Overdue tasks and follow-ups create notifications.

**Features: Investor 360 view**

- One screen with tabs for details, KYC, documents, risk, interactions, tasks and bank accounts, plus a KYC review console, screening match console and CRM board with calendar.

**Build steps**

1. P3.S1 Investor core
2. P3.S2 Investor numbering and duplicates
3. P3.S3 KYC case workflow
4. P3.S4 Maker-checker for KYC decisions
5. P3.S5 Screening integration
6. P3.S6 Risk profiling
7. P3.S7 Investor categories and assignment
8. P3.S8 CRM backend
9. P3.S9 Web investor 360 view
10. P3.S10 Import tooling

**Gate P3:** the compliance owner walks through onboarding, a screening match, a high-risk approval and PII reveal auditing. The isolation suite covers all new tables.

### Module 4: Accounting Core

**Purpose:** a correct double-entry engine that every financial module posts into. This is the highest-risk phase for correctness, so it is built slowly.

**Features**

- **Reference data:** currencies, FX rates (manual and CSV), fiscal years and accounting periods with a status lifecycle (open, soft\_closed, closed). Periods cannot overlap.
- **Chart of accounts:** hierarchical, with account types, normal balances, postable and control flags, an IFRS-style starter template per tenant, import and export. Accounts with postings can only be deactivated, and hierarchy cycles are rejected.
- **Ledgers:** GL, AP, AR, INVESTMENT and PETTY\_CASH ledger types, with fund and cost center dimensions on every line.
- **Journal engine:** draft, pending\_approval and posted lifecycle. Entries must balance in both transaction and base currency, enforced by the service and a deferred database trigger. Posting assigns gapless entry numbers per ledger and fiscal year and honors idempotency keys.
- **Immutability and reversals:** posted entries and lines cannot be changed or deleted. Corrections are reversing entries that reference the original.
- **Maker-checker on manual journals** above a configurable threshold.
- **Control accounts** (AP, AR, bank, investor funds) accept postings only from their sub-ledger module.
- **Multi-currency:** each line keeps original currency, rate and base amounts. Rounding differences post to a configured rounding account.
- **Balances and trial balance:** incremental `account_balances` updated inside the posting transaction, a trial balance by period, ledger and fund that must net to zero, and a nightly drift check against a full recompute.
- **Posting service and rules:** modules never write journal lines. They emit domain events, and versioned posting rules build the entries. Includes a dry-run preview, a failure queue with retry and alerting, and golden-file tests.
- **Period close:** soft close, hard close, reopen with approval and a close checklist. Posting into a closed period fails with `PERIOD_CLOSED`.
- **Screens:** CoA tree, journal form with live balance check, journal list and detail, period manager, trial balance with drill-down.

**Build steps**

1. P4.S1 Reference data
2. P4.S2 Chart of accounts
3. P4.S3 Journal engine core
4. P4.S4 Immutability and reversals
5. P4.S5 Maker-checker on manual journals
6. P4.S6 Balances and trial balance
7. P4.S7 Posting service and rules
8. P4.S8 Period close
9. P4.S9 Web accounting screens

**Gate P4:** an accountant reviews the CoA template, posts sample entries, closes a period and confirms the trial balance. The finance owner signs off on rounding and numbering behavior.

### Module 5: Asset and Investment Management

**Purpose:** the full product lifecycle, investor transactions, market data, NAV and portfolio monitoring, with automatic posting to the ledger.

**Features**

- **Instruments and asset classes:** hierarchical asset classes (equity, fixed income, money market, real estate, alternatives, cash), instruments with ISIN, currency, issuer, maturity and coupon, and CSV import. Duplicate ISINs are rejected per tenant.
- **Market data service:** pluggable provider interface with manual entry and CSV upload first. Prices move through received, validated and approved states. Large day-over-day moves and stale prices are flagged, and manual overrides need a reason and approval. FX rates sync to the accounting module.
- **Product catalog and lifecycle:** draft, pending\_approval, approved, open\_for\_subscription, active, closed\_to\_new, matured or liquidated, closed. Every transition is maker-checker with a reason. Terms (fees, minimum investment, risk rating) are frozen after approval and changes create a new version.
- **Funds and portfolios:** funds with their own ledger scope, portfolios with mandates, benchmarks and target allocations that must sum to 100 percent.
- **Trades and holdings:** trade capture, settlement, holdings updates, cost basis (method chosen in an ADR) and realized P&L. Holdings always equal the replay of trades.
- **Subscriptions and redemptions:** suitability checks, dealing cut-offs, unit allocation at the applicable NAV, lock-up and notice periods, exit fees, payment confirmation and automatic journal posting.
- **NAV engine:** freezes inputs, values holdings at approved prices, adds cash and accrued income, deducts payables and accrued fees, and computes NAV per unit. The calculator is a pure function with golden-file tests, runs are reproducible, missing prices block the run, and approval publishes the NAV and posts valuation entries.
- **Fees and accruals:** daily management fee accrual and performance fees with a high-water mark.
- **Monitoring and rebalancing:** rules for allocation breach, concentration, price move, maturity and liquidity floor, with deduplicated alerts. Rebalance proposals compute drift and suggest orders; a human approves and the system never auto-trades.
- **Maturity and renewal automation** through the Phase 2 reminder scheduler.
- **Posting events:** `subscription.confirmed`, `redemption.settled`, `trade.settled`, `income.accrued`, `fee.accrued`, `nav.approved`, `price.revaluation`.

**Build steps**

1. P5.S1 Asset classes and instruments
2. P5.S2 Market data service
3. P5.S3 Product catalog and lifecycle
4. P5.S4 Funds and portfolios
5. P5.S5 Trades and holdings
6. P5.S6 Subscriptions and redemptions
7. P5.S7 Posting rules for investments
8. P5.S8 NAV engine
9. P5.S9 Fees and accruals
10. P5.S10 Monitoring and rebalancing
11. P5.S11 Maturity and renewal automation
12. P5.S12 Web investment screens

**Gate P5:** finance and investment owners reconcile a sample fund end to end (subscription, trade, price update, NAV, fees, trial balance) and sign off the NAV golden cases.

### Module 6: Treasury and Finance

**Purpose:** complete the finance suite on top of the accounting engine with sub-ledgers, petty cash, budgets, reconciliation and statements.

**Features**

- **Bank accounts and cash book:** bank accounts linked to GL accounts, manual transactions, and idempotent CSV statement import.
- **Accounts Payable:** vendors, bills, approvals, payment runs, allocations and aging. Payments above a threshold and vendor bank detail changes need maker-checker.
- **Accounts Receivable:** customers, invoices, receipts, allocations, aging, and fee invoice generation from fee accruals.
- **Petty cash (imprest model):** funds with a custodian and imprest limit. Request types are disbursement, replenishment, advance and return. Disbursements need a receipt, a category account and a cost center. Balances are derived from approved transactions, never go negative, and use row locking for concurrent requests. Custodians cannot approve their own expenses. Replenishment restores the fund to its limit in one journal entry. Periodic cash counts post variances to a cash over/short account. A dashboard shows balance, spend by category and person, and pending approvals.
- **Fund accounting:** fund dimension on every line, per-fund and per-portfolio reporting, and a period-end job that allocates shared expenses across funds so allocations sum exactly to the original.
- **Budgeting:** budgets by department, account and period with versions and approval, variance reports (amount and percent), and budget checks inside expense approvals that warn or block per policy.
- **Reconciliation:** daily cash-to-bank auto-matching with manual fallback, weekly sub-ledger versus control account checks, monthly full ledger and investment reconciliation. Period close is blocked while a reconciliation is unapproved, and unmatched items age and escalate.
- **FX revaluation:** month-end job revalues foreign-currency monetary balances and auto-reverses the entry next period.
- **Financial statements:** balance sheet, income statement, cash flow (indirect method) and statement of changes in net assets. Each is saved as a hashed snapshot, with comparative periods, drill-down and PDF, Excel and CSV export.

**Build steps**

1. P6.S1 Bank accounts and cash book
2. P6.S2 Accounts Payable
3. P6.S3 Accounts Receivable
4. P6.S4 Petty cash core
5. P6.S5 Petty cash approvals and replenishment
6. P6.S6 Investment ledger linkage
7. P6.S7 Fund accounting and allocations
8. P6.S8 Budgets and expense control
9. P6.S9 Reconciliation module
10. P6.S10 FX revaluation job
11. P6.S11 Financial statements
12. P6.S12 Web treasury screens

**Gate P6:** the finance owner runs a month-end close on seeded data (reconciliations, FX revaluation, allocations, statements). Statements tie to the trial balance with zero variance.

### Module 7: HR and Operations

**Purpose:** staff records, payroll that posts to the ledger, leave, tasks and performance.

**Features**

- **Organization and employees:** departments, positions, employee profiles linked to users. Salary and bank fields are encrypted and need a separate compensation permission.
- **Contracts and pay setup:** effective-dated contracts and pay components, with overlapping dates rejected.
- **Payroll:** a pure-function calculator over contract, components, leave and tax rules. Runs move through draft, calculated, pending\_approval, approved, posted and paid. Preparers cannot approve. Posting creates one journal entry, and payslips are generated as PDFs. Tax and statutory rules are versioned configuration supplied and signed off by HR and finance; rates are never hard-coded.
- **Leave management:** types, accrual and carry-over rules, balance checks, overlap prevention, manager approval, holiday-aware day counting and a calendar view.
- **Tasks and workflow automation:** assignment to a person or role, due dates, overdue escalation, links to entities such as KYC cases, and a workflow engine for multi-step sequences with approvals.
- **Performance:** review cycles, weighted goals, self and manager reviews with calibration, visible only to the employee, their manager and HR.
- **Operations analytics:** task throughput, cycle time, overdue rates and workload, visible to managers only.

**Build steps**

1. P7.S1 Org structure and employees
2. P7.S2 Contracts and pay components
3. P7.S3 Payroll engine
4. P7.S4 Payroll approval and posting
5. P7.S5 Leave management
6. P7.S6 Tasks and workflow automation
7. P7.S7 Performance module
8. P7.S8 Operations analytics
9. P7.S9 Web HR screens

**Gate P7:** HR and finance sign the payroll golden cases. The payroll journal ties to the trial balance.

### Module 8: Compliance and Risk

**Purpose:** continuous monitoring that flags suspicious activity and quantifies risk, always ending in a human decision.

**Features**

- **AML rule engine:** configurable, versioned rules covering large transactions, structuring, rapid in-and-out, unusual velocity, third-party payments, name mismatches, activity inconsistent with risk profile and high-risk jurisdictions. Rules run on events and in a nightly batch, and each alert records rule version and evidence.
- **Alert workflow:** assignment, notes, dispositions and Suspicious Activity Report preparation with maker-checker. Alerts and SARs are hidden from relationship managers and other non-compliance roles (tipping-off protection), and access attempts are audited.
- **Transaction holds (optional per tenant):** held transactions do not post until a compliance officer releases or rejects them with a reason.
- **Stress testing:** versioned scenarios with price, rate, FX and liquidity shocks applied to holdings to estimate loss per portfolio and fund. Methods are documented and approved by a risk owner.
- **Exposure analysis and limits:** snapshots by issuer, sector, asset class, currency and counterparty, concentration metrics, and limit rules that raise and clear alerts.
- **Compliance calendar and alerts:** regulatory deadlines, expired KYC, expired risk assessments, mandate breaches and investment restriction alerts.
- **Compliance console:** alert queue, case view, SAR form, stress test runner, exposure heatmaps and limit dashboard.

**Build steps**

1. P8.S1 Rule engine
2. P8.S2 Transaction monitoring
3. P8.S3 Alert workflow
4. P8.S4 Transaction holds
5. P8.S5 Stress testing
6. P8.S6 Exposure analysis and limits
7. P8.S7 Compliance calendar and alerts
8. P8.S8 Web compliance console

**Gate P8:** compliance and risk owners approve rule defaults, thresholds and stress methods. Visibility restrictions are verified by tests.

### Module 9: Business Intelligence and Analytics

**Purpose:** trustworthy dashboards, exports and carefully scoped predictive features.

**Features**

- **Analytics schema:** read-optimized `analytics.*` views (fact tables for positions, transactions, NAV and ledger lines; dimensions for investor, product, date and fund), refreshed by jobs, with RLS. Dashboards read only from this schema.
- **Dashboard framework:** tile registry, filters, saved dashboards per role, caching, and each tile showing its source query and refresh time.
- **Executive dashboards:** AUM, flows, NAV trends, revenue, expenses, budget variance, KYC pipeline, compliance alerts and HR headcount.
- **Export service:** PDF, Excel and CSV through a job queue with a signed link on completion. Exports are audited and keep column masking.
- **Deterministic analytics:** investor returns, contribution and attribution, and flow and trend analysis with seasonality.
- **Forecast baselines:** statistical outlook with confidence bands, labeled as an estimate and backed by a committed backtest report.
- **Churn prediction:** feature extraction, offline training, model registry, scoring job and an at-risk client view with CRM actions. Needs documented evaluation metrics, a bias and privacy review and approval before activation. Predictions store model version and show top drivers. Protected attributes are never used.

**Build steps**

1. P9.S1 Analytics schema
2. P9.S2 Dashboard framework
3. P9.S3 Executive dashboards
4. P9.S4 Export service
5. P9.S5 Deterministic analytics
6. P9.S6 Forecast baselines
7. P9.S7 Churn model pipeline
8. P9.S8 Web BI screens

**Gate P9:** the business owner validates dashboard numbers against finance and investment reports. ML review is signed off.

### Module 10: Hardening and Launch

**Purpose:** make the platform safe to operate with real money and real data.

**Features**

- **Security review:** threat model per module, OWASP ASVS checks, dependency audit, secrets scan and an independent penetration test.
- **Data protection:** encryption key rotation, encrypted backups, retention and deletion rules, and data subject request tooling.
- **Performance:** load tests for ledger posting, NAV runs, dashboards and exports, index tuning and agreed service levels.
- **Reliability:** automated backups, point-in-time recovery, restore drills, dead-letter handling and graceful shutdown.
- **Observability:** dashboards and alerts for errors, queue depth, failed postings, NAV failures, reconciliation drift and login anomalies, each with a runbook entry.
- **Deployment:** containers, infrastructure as code, staging and production, rolling or blue-green deploys with a rollback plan.
- **UAT and data migration:** scripts for legacy investors, balances and history with reconciliation reports.
- **Documentation and training:** admin guide, per-role user guides, API docs and runbook.
- **Launch plan:** pilot tenant, feature flags, go and no-go checklist and hypercare rota.

**Build steps**

1. P10.S1 Security review
2. P10.S2 Data protection
3. P10.S3 Performance
4. P10.S4 Reliability
5. P10.S5 Observability
6. P10.S6 Deployment
7. P10.S7 UAT and data migration
8. P10.S8 Documentation and training
9. P10.S9 Launch plan

**Gate P10:** formal go-live approval by security, finance, compliance and product owners.

## 4. Cross-Cutting Capabilities

These apply to every module and are enforced from Phase 1 onward.

| Capability | What it guarantees |
| --- | --- |
| Multi-tenancy | Tenant comes from the auth token, RLS on every table, an isolation test suite that grows with each module |
| Audit | Every mutation writes a hash-chained audit event in the same transaction |
| Authorization | No endpoint is public except an explicit allow list; permissions follow `module.resource.action` |
| Maker-checker | Sensitive actions (journals, payments, NAV, KYC, payroll, SARs, purges) go through the approval engine |
| Money safety | `numeric` database types and a decimal library; never floating point |
| Immutable ledger | Posted entries are never edited; corrections are reversals |
| Idempotency | Money-moving and posting endpoints accept an `Idempotency-Key` |
| Sensitive data | Encrypted at rest, masked in lists and logs, revealed only through audited permissions |

### Approval actions by module

| Module | Actions that require approval |
| --- | --- |
| Administration | Role assignment |
| Shared Services | Document purge (2 approvers) |
| Investor Management | KYC approve or reject (2 for high risk), risk assessment override |
| Accounting | Journal posting above threshold, period close, period reopen (2 approvers) |
| Investments | Product lifecycle transition, NAV approval, price override, rebalance proposal |
| Treasury | AP payment release, vendor bank change, petty cash request and count, budget, reconciliation |
| HR | Payroll run approval |
| Compliance | SAR filing |
| BI | ML model activation |

### Automatic ledger postings

| Source | Event | Debit | Credit |
| --- | --- | --- | --- |
| Investments | Subscription confirmed | Bank | Investor funds |
| Investments | Redemption settled | Investor funds | Bank |
| Investments | Trade settled (buy) | Investments at cost | Bank or settlement |
| Investments | NAV approved | Unrealized gain or loss | Valuation reserve or income |
| Investments | Fee accrued | Fee expense | Fee payable |
| Expenses | Bill approved | Expense | AP control |
| Expenses | Payment released | AP control | Bank |
| Finance | Invoice issued | AR control | Fee income |
| Finance | Receipt applied | Bank | AR control |
| Petty cash | Disbursed | Expense | Petty cash account |
| Petty cash | Replenished | Petty cash account | Bank |
| Payroll | Payroll posted | Salary expense | Statutory and net pay payables |

The accounting owner must confirm every row before it is implemented.

## 5. Step-by-Step Execution Approach

Every step, in every module, follows the same cycle:

1. **Read** the phase specification, affected tables and assumptions.
2. **Plan** the files, migrations, endpoints and tests (under 20 lines).
3. **Build** the smallest change that satisfies the step.
4. **Test** with lint, typecheck, unit and integration tests, all passing.
5. **Verify** the step's acceptance checks.
6. **Document** the OpenAPI spec, changelog and any decision record.
7. **Commit** one focused change with the step ID in the title.

A step is only done when tests pass, the migration applies and rolls back cleanly, endpoints are in the OpenAPI spec, authorization and audit are each covered by a test, and its acceptance checks pass. A phase is only done when its gate is signed by a human.

### Suggested first two weeks

| Period | Work |
| --- | --- |
| Day 1 | Confirm assumptions, approve the three ADRs, set up the repository (P0.S1, P0.S2) |
| Days 2 to 3 | API and web skeletons and CI (P0.S3 to P0.S7) |
| Days 4 to 5 | Docs and Gate P0 (P0.S8) |
| Week 2 | Tenants, users, RLS and password auth (P1.S1, P1.S2), then the audit core (P1.S3) |
| After | Continue Phase 1 in order. Do not start Phases 2 to 4 until Gate P1 is signed |

### Key assumptions to confirm early

- "Multivendor" means multi-tenant on one deployment with a shared schema and Row Level Security.
- Each tenant has a base currency, with multi-currency transactions and FX rates.
- Accounting is double entry, with IFRS as the default reporting basis.
- Payroll is a configurable engine; each country's statutory rules must come from the business.
- Market data, e-signature, SMS, email and push are built behind provider interfaces, with simple internal or manual versions first.
- The investor-facing portal is out of scope for v1.

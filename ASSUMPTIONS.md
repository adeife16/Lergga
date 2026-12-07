# Lergga Platform Assumptions

1. **Multi-Tenancy Model**: "Multivendor" means multi-tenant on a single modular-monolith deployment sharing one PostgreSQL 16 schema, isolated by `tenant_id` columns and enforced via PostgreSQL Row Level Security (`app.tenant_id` GUC set per transaction via `runInTransactionWithTenant`).
2. **Base & Multi-Currency**: Each tenant configures a base currency; transactions, ledgers, and valuations support multi-currency lines with FX rates and base-currency equivalents.
3. **Accounting Basis**: Double-entry general ledger with IFRS as the default reporting basis. Money math uses `numeric` in PostgreSQL and `decimal.js` / integer minor units in TypeScript (never floating point).
4. **Background Jobs & Scheduling**: Asynchronous queues, retries, dead-letter routing, and recurring cron schedules run on **Redis 7 + BullMQ** (`src/core/jobs/queue.ts` and `src/core/jobs/workers.ts`), replacing `pg-boss`.
5. **External Providers**: Market data, e-signature, SMS, email, push, and antivirus integrations sit behind provider interfaces with local/manual/mock defaults for development and test environments.
6. **Payroll Rules**: Payroll calculation is a pure, configurable engine (`payrollCalculator.ts`); tax brackets and statutory rates are versioned tenant data, never hard-coded.
7. **Frontend Stack**: Nuxt 4 + Vue 3 + Tailwind CSS 4 (`lergga-client`).
8. **v1 Scope**: Operational workflows are staff-facing; an investor-facing self-service portal is out of scope for v1.

# Module 4: Accounting Core Improvement Plan

## 1. Objective

Deliver and verify the highest-risk double-entry accounting module before any money-moving module posts to it.

## 2. Current Baseline

- Migrations 025-030 cover currencies/FX/periods, ledgers/CoA, journal entries/lines, immutability, balances and posting rules.
- Ledger controllers, services, trial balance, posting and approval handler code exist.
- Frontend ledger screens exist.
- Existing implementation must be checked against financial invariants and cross-module posting behavior.

## 3. Required Improvements

1. Make `Decimal`/integer-unit financial arithmetic consistently enforced in all posting and balance code.
2. Verify balanced journal validation in transaction currency and base currency.
3. Verify posted entries and lines are immutable in both application and database layers.
4. Complete gapless numbering, period rules, idempotency and deferred database balance triggers.
5. Complete chart-of-account cycle prevention, hierarchy, starter template and deactivation-only behavior.
6. Complete incremental balance updates and nightly full recomputation drift detection.
7. Enforce control accounts: only approved sub-ledger modules may post to them.
8. Complete versioned posting-rule dry-run, failure queue, retry, alerts and golden-file tests.
9. Complete period close, reopen, checklist and approval policies.

## 4. Concrete File Targets

- `lergga-server/src/modules/ledger/`
- `lergga-server/migrations/025_currencies_fx_and_periods.cjs`
- `lergga-server/migrations/026_ledgers_and_chart_of_accounts.cjs`
- `lergga-server/migrations/027_journal_entries_and_lines.cjs`
- `lergga-server/migrations/028_journal_immutability_triggers.cjs`
- `lergga-server/migrations/029_account_balances.cjs`
- `lergga-server/migrations/030_posting_rules.cjs`
- `lergga-client/app/pages/ledger/index.vue`
- `lergga-server/src/core/database/transaction.ts`

## 5. Step Sequence

1. P4.S1 Complete currencies, FX, fiscal years and period lifecycle.
2. P4.S2 Complete chart of accounts and IFRS starter template.
3. P4.S3 Complete journal engine and database invariants.
4. P4.S4 Complete immutability and reversal behavior.
5. P4.S5 Complete manual journal maker-checker.
6. P4.S6 Complete balances, trial balance and drift job.
7. P4.S7 Complete posting events/rules and failure handling.
8. P4.S8 Complete close/reopen checklist.
9. P4.S9 Complete accounting screens and exports.

## 6. Tests

- Rounding and balancing in transaction/base currency.
- Gapless numbering and fiscal-year restart rules.
- Idempotent posting and reversal replay.
- Posted update/delete attempts blocked.
- Closed-period postings rejected.
- Trial balance zero and drift job detects corruption.
- Control-account posting violations rejected.
- Golden posting-rule cases for every automatic posting source.

## 7. Gate P4

A finance owner posts sample entries, closes a period and verifies the trial balance. Rounding, reversal and numbering behavior require explicit sign-off.

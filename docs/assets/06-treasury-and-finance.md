# Module 6: Treasury and Finance Improvement Plan

## 1. Objective

Complete sub-ledgers, petty cash, budgets, reconciliation, FX revaluation and financial statements on the accounting core.

## 2. Current Baseline

- Migrations 041-043 cover treasury bank accounts, transfers/payouts and reconciliation.
- Treasury backend routes/services/repository and a frontend treasury page exist.
- AP, AR, petty cash, budgets, fund allocations, FX revaluation and statements are not complete.
- Existing payout and reconciliation behavior should be reconciled against maker-checker and control-account rules.

## 3. Required Improvements

1. Complete bank account, cash book and idempotent CSV statement import.
2. Complete vendor/bill/payment-run/AP aging and bank-detail maker-checker.
3. Complete customer/invoice/receipt/AR aging and fee invoice generation.
4. Implement petty cash imprest funds, row-lock balances and replenishment.
5. Complete fund accounting and exact shared-expense allocation.
6. Complete budget versions, approval, variance and policy checks.
7. Complete daily, weekly and monthly reconciliation workflows.
8. Block period close on unapproved reconciliation and escalate unmatched items.
9. Complete FX revaluation and automatic next-period reversal.
10. Complete hashed comparative financial statements and PDF/Excel/CSV exports.

## 4. Concrete File Targets

- `lergga-server/src/modules/treasury/`
- `lergga-server/migrations/041_treasury_bank_accounts.cjs`
- `lergga-server/migrations/042_treasury_transfers_and_payouts.cjs`
- `lergga-server/migrations/043_treasury_reconciliation.cjs`
- `lergga-server/migrations/026_ledgers_and_chart_of_accounts.cjs`
- `lergga-server/migrations/027_journal_entries_and_lines.cjs`
- `lergga-client/app/pages/treasury/index.vue`

## 5. Step Sequence

1. P6.S1 Complete bank accounts and cash book.
2. P6.S2 Complete AP.
3. P6.S3 Complete AR.
4. P6.S4 Complete petty cash core.
5. P6.S5 Complete petty cash approval and replenishment.
6. P6.S6 Complete investment ledger linkage.
7. P6.S7 Complete fund accounting and allocations.
8. P6.S8 Complete budgets and expense controls.
9. P6.S9 Complete reconciliation.
10. P6.S10 Complete FX revaluation.
11. P6.S11 Complete financial statements.
12. P6.S12 Complete treasury screens.

## 6. Tests

- Idempotent bank statement import.
- AP/AR control-account balances reconcile.
- Petty cash never negative and concurrent requests serialize.
- Custodian cannot approve own request.
- Allocation sums exactly to the source amount.
- Unapproved reconciliation blocks close.
- FX revaluation/reversal balances.
- Statements tie to trial balance with zero variance.

## 7. Gate P6

The finance owner completes month-end on seeded data, including reconciliation, FX, allocation and statements. No period closes while reconciliation exceptions remain unapproved.

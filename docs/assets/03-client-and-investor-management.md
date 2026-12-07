# Module 3: Client and Investor Management Improvement Plan

## 1. Objective

Complete investor, KYC/AML screening, risk profiling, CRM and Investor 360 as the platform's client master module.

## 2. Current Baseline

- Migrations 018-024 add investor data, numbering/deduplication, KYC, screening, risk and CRM.
- Investor, KYC, screening, risk, suitability and CRM backend modules are implemented and mounted.
- The frontend has investor, investor 360, KYC, screening, risk and CRM pages/composables.
- PII reveal auditing, duplicate checking and category/risk flows need an end-to-end completeness pass.
- CSV import and the full CRM/calendar/Investor 360 experience are not fully established.

## 3. Required Improvements

1. Complete individual/corporate profiles and related-party/beneficial-owner validation.
2. Confirm sensitive fields are encrypted, blind-indexed, masked and revealed only with a dedicated permission.
3. Verify per-tenant numbering is concurrency-safe and never collides.
4. Finish KYC state-machine invalid-transition and maker-checker tests.
5. Complete high-risk KYC requiring two approvers and compliance sign-off.
6. Harden manual/CSV screening providers and scheduled match review.
7. Complete versioned risk questionnaires, score mapping and approved overrides.
8. Complete CSV import dry-run, validation report and all-or-nothing commit.
9. Complete CRM lead conversion, interaction history and overdue task notifications.

## 4. Concrete File Targets

- `lergga-server/src/modules/investors/`
- `lergga-server/src/modules/kyc/`
- `lergga-server/src/modules/screening/`
- `lergga-server/src/modules/risk/`
- `lergga-server/src/modules/suitability/`
- `lergga-server/src/modules/crm/`
- `lergga-server/migrations/018_investor_master_and_profiles.cjs`
- `lergga-server/migrations/019_investor_sequences_and_duplicates.cjs`
- `lergga-server/migrations/020_kyc_cases_and_documents.cjs`
- `lergga-server/migrations/021_aml_screenings.cjs`
- `lergga-server/migrations/022_risk_profiling.cjs`
- `lergga-server/migrations/023_investor_categories.cjs`
- `lergga-server/migrations/024_crm_pipeline.cjs`
- Frontend composables and Investor 360, KYC, screening and CRM pages.

## 5. Step Sequence

1. P3.S1 Audit and complete investor core and status lifecycle.
2. P3.S2 Add concurrency and duplicate-isolation tests.
3. P3.S3 Complete KYC case state machine and document requirements.
4. P3.S4 Complete KYC maker-checker and compliance sign-off.
5. P3.S5 Complete screening provider adapters, scheduling and match resolution.
6. P3.S6 Complete risk assessments, expiry and manual override approvals.
7. P3.S7 Complete categories and automated assignment rules.
8. P3.S8 Complete CRM backend and notifications.
9. P3.S9 Complete Investor 360 and KYC/screening consoles.
10. P3.S10 Complete CSV import tooling and reconciliation reports.

## 6. Tests

- Tenant isolation for all investor, KYC, screening and CRM tables.
- Sensitive PII reveal without and with permission.
- Duplicate detection and numbering under concurrency.
- Invalid KYC transitions, preparer/approver SoD and high-risk sign-off.
- Screening match resolution without auto-rejection.
- Suitability block and approved override.
- Import no partial commits and lead conversion history preservation.

## 7. Gate P3

The compliance owner completes onboarding, a screening match, a high-risk approval and PII reveal auditing. The investor isolation suite covers every new table.

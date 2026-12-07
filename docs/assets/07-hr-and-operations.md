# Module 7: HR and Operations Improvement Plan

## 1. Objective

Complete staff, contract, payroll, leave, task/workflow and performance operations with ledger-safe payroll posting.

## 2. Current Baseline

- Migration 044 adds departments/employees; 045 adds leave; 046 adds payroll.
- HR backend routes/services/repository and a frontend HR page exist.
- Payroll, leave and employee operations need substantial end-to-end validation.
- Tasks/workflows, performance and operations analytics are not complete.

## 3. Required Improvements

1. Complete effective-dated contracts and pay components with overlap prevention.
2. Encrypt compensation and bank fields and use a separate compensation permission.
3. Replace any hard-coded statutory/tax rules with versioned tenant/business configuration.
4. Complete pure payroll calculation and golden cases.
5. Enforce payroll preparer/approver separation and atomic posting.
6. Generate payslips as PDFs and attach to employee documents.
7. Complete leave accrual, carry-over, overlap, holiday-aware counting and calendars.
8. Complete task/workflow assignment, escalation and entity links.
9. Protect performance review visibility and complete calibration analytics.

## 4. Concrete File Targets

- `lergga-server/src/modules/hr/`
- `lergga-server/migrations/044_hr_employees_and_departments.cjs`
- `lergga-server/migrations/045_hr_leave_management.cjs`
- `lergga-server/migrations/046_hr_payroll.cjs`
- `lergga-client/app/pages/hr/index.vue`
- Shared document, notification and approval modules.

## 5. Step Sequence

1. P7.S1 Complete organization and employees.
2. P7.S2 Complete contracts and pay components.
3. P7.S3 Complete payroll calculation engine.
4. P7.S4 Complete payroll approval and posting.
5. P7.S5 Complete leave management.
6. P7.S6 Complete tasks and workflow automation.
7. P7.S7 Complete performance.
8. P7.S8 Complete operations analytics.
9. P7.S9 Complete HR screens.

## 6. Tests

- Compensation PII reveal permission.
- Contract overlap and effective-dating boundaries.
- Payroll golden cases for salary, leave and statutory variations.
- Preparer cannot approve, and approval posts exactly once.
- Payroll journal ties to trial balance.
- Leave overlap and carry-over rules.
- Task escalation and role assignment.
- Performance review visibility restrictions.

## 7. Gate P7

HR and finance sign payroll golden cases. The payroll journal ties to the trial balance and sensitive fields remain masked/audited.

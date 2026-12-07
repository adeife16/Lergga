# Module 1: Administration and Security Improvement Plan

## 1. Objective

Preserve the completed IAM and governance foundation while closing remaining specification, coverage and operability gaps.

## 2. Current Baseline

- Tenant, user, role, permission, MFA, refresh-token, audit, and approval implementations exist.
- Migrations 002-007 and 012-016 cover the core auth and role model, MFA, approvals, email verification and tenant isolation fixes.
- Auth, audit, users, roles and approval modules have substantial unit and integration coverage.
- Gate P1 is recorded as passed, and the server app mounts the related routers.
- Remaining work is verification and production-hardening rather than a new implementation from scratch.

## 3. Required Improvements

1. Prove the last-Super-Admin invariant across deactivate, lock, delete and role removal paths.
2. Add a complete active-session inventory and revoke action for tenant users.
3. Verify password reset and email verification tokens are hashed, scoped and single-use.
4. Confirm all sensitive mutations emit append-only audit events in the same database transaction.
5. Verify every sensitive route uses `authenticate` plus `requirePermission`.
6. Expand approval policies beyond role assignment to all actions listed in the cross-cutting approval matrix.
7. Verify approval request expiry, distinct approvers, exact-once execution and idempotent handler re-entry.
8. Complete SoD conflict checks for role assignment and custom permission changes.
9. Add tenant bootstrap/first-Super-Admin recovery tooling and locked-sequence safeguards.

## 4. Concrete File Targets

- `lergga-server/src/modules/auth/`, `src/core/auth/`
- `lergga-server/src/modules/users/`
- `lergga-server/src/modules/approvals/`
- `lergga-server/src/modules/audit/`
- `lergga-server/migrations/002_users_roles_permissions.cjs`
- `lergga-server/migrations/003_auth_tokens.cjs`
- `lergga-server/migrations/004_audit_events.cjs`
- `lergga-server/migrations/006_user_mfa.cjs`
- `lergga-server/migrations/007_approvals_and_tenant_permissions.cjs`
- Frontend: auth pages, `app/pages/admin/`, `dashboard/governance/`, `settings/security.vue`, `audit/events.vue`.

## 5. Step Sequence

1. P1.S1 Add or harden tenant bootstrap and session inventory tests.
2. P1.S2 Complete password reset, email verification and lockout edge-case tests.
3. P1.S3 Run a route audit for transactional audit coverage.
4. P1.S4 Run an endpoint audit for permission enforcement and denial audit events.
5. P1.S5 Complete user/role management frontend and remove placeholder flows.
6. P1.S6 Verify role-MFA requirements and recovery-code controls end to end.
7. P1.S7 Register remaining approval handlers and policy defaults.
8. P1.S8 Add an admin audit and permission-matrix UI with CSV export.
9. P1.S9 Re-run OWASP review, isolation suite and maker-checker pen tests.

## 6. Tests

- Tenant A/B reads, writes and cross-tenant role assignment.
- Refresh reuse, logout, password reset, account lock and MFA recovery.
- Last Super Admin and system role invariants.
- Audit chain mutation, broken-link localization and verify-chain export.
- Self-approval, duplicate approver, expiration and exact-once execution.
- SoD conflict assignment and permission-denial audit.

## 7. Gate P1

Require human review of the audit chain, maker-checker rules and tenant isolation suite. No later module may bypass authentication, `requirePermission`, `AuditService` or the approval engine.

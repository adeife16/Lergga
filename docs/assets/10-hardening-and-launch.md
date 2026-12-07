# Module 10: Hardening and Launch Improvement Plan

## 1. Objective

Make the complete platform safe and operable with real tenants, real money and real data.

## 2. Current Baseline

- Phase 1 has an OWASP review and penetration test.
- Core logging, health, Docker dependencies, migrations, queues and security middleware exist partially.
- There is no complete launch hardening, deployment, backup/restore or production observability baseline at the repository level.

## 3. Required Improvements

1. Create a per-module threat model and complete ASVS-oriented review.
2. Add key rotation, encrypted backups, retention/deletion and DSR tooling.
3. Run load tests for ledger, NAV, dashboards and exports.
4. Tune indexes and agree service-level targets.
5. Add backup/PITR restore drills and quarterly restore evidence.
6. Add dead-letter handling and graceful shutdown checks for workers.
7. Add observability dashboards and alerts for queue depth, postings, NAV, reconciliation and login anomalies.
8. Add staging/production infrastructure, rolling/blue-green deployment and rollback.
9. Complete UAT, migration reconciliation and pilot launch controls.
10. Complete runbooks, role guides and hypercare operations.

## 4. Concrete File Targets

- CI/deployment workflows and infrastructure directory.
- `lergga-server/src/core/jobs/`
- `lergga-server/src/core/logger/`
- `lergga-server/src/modules/health/health.routes.ts`
- `.env.example` files and secret configuration.
- `lergga-server/docs/` and root runbooks.
- Migration and data-import tooling.

## 5. Step Sequence

1. P10.S1 Complete security review and independent penetration test.
2. P10.S2 Complete data protection and DSR controls.
3. P10.S3 Complete performance/load testing.
4. P10.S4 Complete reliability and restore drills.
5. P10.S5 Complete observability and runbooks.
6. P10.S6 Complete deployment and rollback procedures.
7. P10.S7 Complete UAT and migration reconciliation.
8. P10.S8 Complete documentation and training.
9. P10.S9 Complete pilot, feature flags and go/no-go checklist.

## 6. Tests and Evidence

- Dependency and secret scans with no unresolved critical findings.
- Independent penetration report with remediation verification.
- Backup restore to a point-in-time target.
- Load-test report and index plan.
- Worker retry/dead-letter and graceful shutdown tests.
- Deployment rollback rehearsal.
- Migration reconciliation with zero unexplained variances.
- Role-based UAT sign-off.

## 7. Gate P10

Formal go-live approval requires security, finance, compliance and product sign-off, plus evidence that pilot controls and rollback are ready.

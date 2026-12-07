# Module 8: Compliance and Risk Improvement Plan

## 1. Objective

Deliver continuous AML monitoring and risk controls that always result in human disposition.

## 2. Current Baseline

- Migration 047 adds AML monitoring; 048 adds SAR reports.
- Compliance backend routes/services/repository and frontend monitoring/SAR surfaces exist.
- Screening is already covered in Module 3 and should feed this module through events.
- Stress testing, exposure snapshots, limits and compliance calendar are not complete.

## 3. Required Improvements

1. Complete versioned AML rules for all rule types in the specification.
2. Run rules from transaction events and nightly batches with rule-version evidence.
3. Complete assignment, notes, dispositions and SAR maker-checker workflow.
4. Add tipping-off protection so alerts/SARs are hidden from relationship managers.
5. Complete optional transaction holds that prevent posting until release/rejection.
6. Complete versioned stress scenarios and document/approve methods.
7. Complete exposure snapshots and concentration/limit alerts.
8. Complete compliance calendar for deadlines, expiries and mandate breaches.
9. Complete compliance console heatmaps and dashboards.

## 4. Concrete File Targets

- `lergga-server/src/modules/compliance/`
- `lergga-server/src/modules/screening/`
- `lergga-server/migrations/047_compliance_aml_monitoring.cjs`
- `lergga-server/migrations/048_compliance_sar_reports.cjs`
- `lergga-client/app/pages/compliance/`
- Compliance-specific screens and analytics integration.

## 5. Step Sequence

1. P8.S1 Complete rule engine and versioning.
2. P8.S2 Complete event/batch transaction monitoring.
3. P8.S3 Complete alert/SAR workflow.
4. P8.S4 Complete transaction holds.
5. P8.S5 Complete stress testing.
6. P8.S6 Complete exposure and limits.
7. P8.S7 Complete compliance calendar.
8. P8.S8 Complete compliance console.

## 6. Tests

- Rule golden cases for large, structuring and velocity patterns.
- Evidence stores rule version and source records.
- SAR maker-checker and tipping-off visibility.
- Held transactions never reach the journal.
- Stress and limit calculations have approved, reproducible inputs.
- Cross-tenant isolation and alert access audit.

## 7. Gate P8

Compliance and risk owners approve defaults, thresholds and stress methods. Visibility restrictions pass role-based tests.

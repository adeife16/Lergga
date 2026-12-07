# Module 9: Business Intelligence and Analytics Improvement Plan

## 1. Objective

Replace the current executive summary endpoint with a trustworthy, tenant-safe analytics platform and governed predictive features.

## 2. Current Baseline

- `AnalyticsService` has a single executive-summary implementation querying live source tables.
- An analytics route and frontend analytics page exist.
- It does not yet provide a read-optimized analytics schema, tile registry, exports, deterministic analytics or ML pipeline.

## 3. Required Improvements

1. Create `analytics.*` fact/dimension views refreshed by scheduled jobs and RLS-scoped.
2. Enforce dashboard reads only from analytics views.
3. Add tile registry, filters, saved dashboards, cache and source/refresh metadata.
4. Complete executive dashboards and export service.
5. Complete deterministic returns, contribution, attribution and flow/trend analysis.
6. Complete forecast baselines and committed backtest reports.
7. Complete governed churn model registry, offline training and activation approval.
8. Show model version and top drivers; prohibit protected attributes.
9. Apply masking and signed/audited exports.

## 4. Concrete File Targets

- `lergga-server/src/modules/analytics/`
- `lergga-server/migrations/` add analytics schema migrations.
- `lergga-client/app/pages/analytics/index.vue`
- `lergga-client/app/composables/useDashboard.ts`
- Shared export/notification/job infrastructure.

## 5. Step Sequence

1. P9.S1 Create analytics views and refresh jobs.
2. P9.S2 Build tile registry and dashboard framework.
3. P9.S3 Build executive dashboards.
4. P9.S4 Build PDF/Excel/CSV export service.
5. P9.S5 Add deterministic analytics.
6. P9.S6 Add forecast baselines and backtests.
7. P9.S7 Add churn model pipeline and activation approval.
8. P9.S8 Complete BI screens.

## 6. Tests

- Dashboard numbers reconcile to finance/investment source reports.
- Analytics views honor RLS and tenant isolation.
- Refresh freshness and cache invalidation.
- Export masking and signed-link expiry.
- Deterministic result golden cases.
- Forecast backtest and confidence-band tests.
- ML privacy/bias review and protected-attribute guard.

## 7. Gate P9

The business owner signs dashboard numbers against source reports. ML activation requires separate documented model review and approval.

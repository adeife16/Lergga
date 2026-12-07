# Module 5: Asset and Investment Management Improvement Plan

## 1. Objective

Complete the product, trade, subscription, NAV, fee and portfolio lifecycle and route financial events to the ledger.

## 2. Current Baseline

- Migrations 031-039 and 040 cover assets, market data, products, funds, trades, subscriptions, NAV, fees and rebalancing.
- Investment backend controllers/services/routes are implemented and mounted.
- Frontend investment, instrument, fund and NAV surfaces need to be expanded beyond current overview functionality.
- This module is the main bridge between investors, suitability and accounting.

## 3. Required Improvements

1. Complete hierarchical asset classes, instrument import and duplicate-ISIN protection.
2. Complete price lifecycle and stale/large-move detection with approved overrides.
3. Freeze approved product terms and create a new version for changes.
4. Complete fund/portfolio allocation totals and mandate validation.
5. Verify holdings replay exactly from trades and implement the selected cost-basis ADR.
6. Complete subscription/redemption suitability, cut-offs, lockups, notice periods and fees.
7. Make NAV calculation pure, reproducible and blocked by missing prices.
8. Complete NAV approval, publication and ledger posting atomically.
9. Complete accruals, rebalancing proposals, monitoring dedupe and maturity reminders.

## 4. Concrete File Targets

- `lergga-server/src/modules/investments/`
- `lergga-server/migrations/031_asset_classes_and_instruments.cjs`
- `lergga-server/migrations/032_market_data_and_prices.cjs`
- `lergga-server/migrations/033_products_and_lifecycle.cjs`
- `lergga-server/migrations/034_funds_and_portfolios.cjs`
- `lergga-server/migrations/035_trades_and_holdings.cjs`
- `lergga-server/migrations/036_subscriptions_and_redemptions.cjs`
- `lergga-server/migrations/037_nav_runs_and_lines.cjs`
- `lergga-server/migrations/038_fee_accruals.cjs`
- `lergga-server/migrations/039_rebalance_and_monitoring.cjs`
- `lergga-client/app/pages/investments/index.vue`
- `lergga-client/app/composables/useInvestments.ts`

## 5. Step Sequence

1. P5.S1 Complete asset classes and instruments.
2. P5.S2 Complete market data workflow.
3. P5.S3 Complete product lifecycle and term versioning.
4. P5.S4 Complete funds and portfolios.
5. P5.S5 Complete trades, settlements and holdings replay.
6. P5.S6 Complete subscriptions and redemptions.
7. P5.S7 Complete investment posting rules.
8. P5.S8 Complete NAV engine and approval.
9. P5.S9 Complete fee accruals.
10. P5.S10 Complete monitoring and rebalancing.
11. P5.S11 Complete maturity/reminder integration.
12. P5.S12 Complete investment screens.

## 6. Tests

- NAV golden files for flat, gain/loss, fees and missing-price cases.
- Reproducible NAV inputs and no partial approval/publication.
- Holdings equals replay of settlements.
- Suitability override approval for above-risk products.
- Price and NAV approval SoD.
- Posting events generate balanced journal entries once.
- Allocation breach, concentration and stale alert dedupe.

## 7. Gate P5

Finance and investment owners reconcile subscription, trade, price update, NAV, fees and trial balance end to end. NAV golden cases require sign-off.

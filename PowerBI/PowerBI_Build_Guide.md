# Power BI Build Guide: Intelligent Supply Chain & Inventory Optimization

The semantic model (7 tables, 5 relationships, 37 measures) is already built and validated. This guide covers the report layer: pages, visuals, slicers and formatting.

## 0. One-time setup

1. **Theme:** View > Themes > Browse for themes > `SupplyChain_Dark_Theme.json`.
2. **Canvas:** Format page > Canvas settings > Type = 16:9 (1280 x 720). Do this on every page.
3. **Pages:** create 5 pages named `Executive Overview`, `Demand Forecasting`, `Inventory Risk`, `Cost Optimization`, `Model & Explainability`.
4. **Navigation:** Insert > Buttons > Navigator > Page navigator. Place it in the same spot on every page (top strip, ~48 px high). Copy-paste it between pages.
5. **Implicit measures:** do not drag raw numeric columns into value wells for KPIs. Use the measures listed below.
6. **Card styling:** Callout value 28 pt, label 10 pt `#94A3B8`. Keep 16 px gutters between visuals.
7. **Slicers:** Format > Slicer settings > Style = Dropdown for long lists (Month, Product), Tile for short lists (Year, Category).

## Page 1: Executive Overview

**Page-level filter:** `calendar[Period Type]` = **Historical** (removes the forecast dates, so there are no empty months).

| # | Visual | Fields |
|---|---|---|
| KPI x5 | Card | `Total Revenue`, `Total Units Sold`, `Total Products`, `Average Daily Sales`, `Average Daily Revenue` |
| 1 | Line: monthly revenue | X `calendar[Month Start]` (continuous), Y `Total Revenue` |
| 2 | Column: monthly volume | X `calendar[Month Start]`, Y `Total Units Sold` |
| 3 | Donut: revenue by category | Legend `products[cat_id]`, Values `Total Revenue` |
| 4 | Bar: top 10 products | Y `products[item_id]`, X `Total Revenue`; Filters > Top N = 10 by `Total Revenue` |
| 5 | Column: weekday | X `calendar[Weekday Name]`, Y `Average Daily Sales` |
| 6 | Column: annual revenue | X `calendar[year]`, Y `Total Revenue`; **Tooltip:** add `Year Coverage %`, `Selling Days` |

**Slicers:** `calendar[year]`, `calendar[Month Name]`, `products[cat_id]`, `products[dept_id]`.

**Required caption (text box under visual 6):** "2011 (Jan 29 start) and 2016 (to May 22) are partial years. Their totals are not comparable with full years."

**Validation values:** Revenue $22,954,283.77, Units 7,832,248, Products 3,049, Records 5,918,109 (`Historical Records`), Jan 29, 2011 to May 22, 2016.

## Page 2: Demand Forecasting Intelligence

| # | Visual | Fields |
|---|---|---|
| KPI x6 | Card | `Total Forecast Demand`, `Average Daily Forecast`, `Peak Daily Demand`, `Peak Demand Date`, `Forecast Horizon (Days)`, `Forecast Product Count` |
| 1 | Line: 28-day forecast | X `demand_forecast[date]`, Y `Total Forecast Demand`. Title it "Predicted demand (forecast)". |
| 2 | Bar: by category | Y `products[cat_id]`, X `Total Forecast Demand` |
| 3 | Bar: top 10 products | Y `products[item_id]`, X `Total Forecast Demand`; Top N = 10 |
| 4 | Column: weekday | X `calendar[Weekday Name]`, Y `Total Forecast Demand`; visual filter `calendar[Period Type]` = Forecast |
| 5 | Table | `products[item_id]`, `demand_forecast[date]`, `demand_forecast[sell_price]` (Don't summarize), `demand_forecast[predicted_sales]` (Don't summarize) |

**Slicers:** `products[item_id]`, `products[cat_id]`, `demand_forecast[date]` (Between).

**Text box:** "XGBoost Regressor, recursive multi-step forecast, 100 products, 28 days (May 23 to Jun 19, 2016). Predicted values only. No actual sales exist for this period." Use `Forecast Window` in a card if you want it dynamic.

**Expected values:** Total 34,597.4; Avg daily 1,235.6; Peak 1,662.7 on 2016-06-05; 2,800 rows.

## Page 3: Inventory Risk & Replenishment

| # | Visual | Fields |
|---|---|---|
| KPI x6 | Card | `Products Optimized`, `Shortage Product Count`, `Reorder Product Count`, `Optimal Stock Count`, `Overstock Product Count`, `Total Shortage Units` |
| 1 | Donut: status mix | Legend `inventory_status`, Values `Products Optimized` |
| 2 | Bar: shortage units | Y `item_id`, X `Total Shortage Units`; filter `shortage_units` > 0 |
| 3 | Clustered bar: stock vs reorder point | Y `item_id`, X Sum of `current_stock` and `reorder_point`; filter status in {Shortage Risk, Reorder Required} |
| 4 | Clustered column: stock vs safety stock | X `item_id`, Y Sum of `current_stock` and `safety_stock`; same filter as 3 |
| 5 | Table: replenishment | `item_id`, `average_daily_demand`, `current_stock`, `lead_time_days`, `safety_stock`, `reorder_point`, `maximum_stock`, `shortage_units`, `excess_units`, `inventory_status`, `recommended_order_quantity`; filter status is not Optimal Stock |
| 6 | Bar: coverage | Y `item_id`, X `stock_coverage_days` |

**Slicers:** `inventory_status`, `products[cat_id]`.

**Donut colors (set manually, Format > Slices):** Shortage Risk `#EF4444`, Reorder Required `#EAB308`, Optimal Stock `#22C55E`, Overstock `#F97316`.

**Table conditional formatting** on `inventory_status`: Format > Cell elements > Background color > Format style = Field value > `Status Color`. If `Status Color` is not listed, unhide it in Model view first.

**Overstock:** the `Overstock Product Count` card shows an explicit **0**. The donut will not draw an Overstock slice because no rows exist. Keep a caption: "Overstock: 0 products. None is generated artificially."

**Expected values:** 100 products, Optimal 58, Shortage 26, Reorder 16, Overstock 0, Shortage units 597.

## Page 4: Inventory Cost Optimization

| # | Visual | Fields |
|---|---|---|
| KPI x5 | Card | `Recommended Order Units`, `Total Replenishment Cost`, `Optimized Annual Inventory Cost`, `Total Excess Inventory Value`, `Total Excess Units` |
| 1 | Bar: top 10 replenishment cost | Y `item_id`, X `Total Replenishment Cost`; Top N = 10 |
| 2 | Bar: optimized annual cost | Y `item_id`, X `Optimized Annual Inventory Cost`; Top N = 15 for legibility |
| 3 | Clustered bar: EOQ vs recommended | Y `item_id`, X Sum of `eoq` and `recommended_order_quantity`; filter `recommended_order_quantity` > 0 |
| 4 | Scatter | X `annual_holding_cost`, Y `ordering_cost`, Details `item_id` |
| 5 | Column: purchase qty by category | X `products[cat_id]`, Y `Recommended Order Units` |
| 6 | Table | `item_id`, `unit_purchase_cost`, `annual_demand`, `eoq`, `optimal_order_quantity`, `recommended_order_quantity`, `replenishment_cost`, `optimized_annual_cost`, `excess_inventory_value` |

Format all money fields as USD (`$#,##0.00`).

**Required caption:**
- **Total Replenishment Cost** = recommended order quantity x unit purchase cost. This is estimated **purchase spend** (verified to the cent).
- **Optimized Annual Inventory Cost** = ordering cost + holding cost on cycle stock and safety stock at the optimal order quantity (verified to $0.005). It **excludes purchase spend**.
- Costs are simulated and there is no baseline comparison, so no savings are claimed.

**Expected values:** Order units 59,151; Replenishment cost $48,102.26; Annual cost $24,035.88; Excess value $0.00; Excess units 0.

## Page 5: AI Model Performance & Explainability

| # | Visual | Fields |
|---|---|---|
| KPI x5 | Card | `MAE`, `RMSE`, `R²`, `WAPE`, `Forecast Bias` (all labelled "Recursive") |
| 1 | Column: MAE baseline vs one-step | X `evaluation_reference[model]`, Y `Eval Metric Value`; visual filter `metric` = MAE and `model` in {Seasonal Naive (one-step), XGBoost (one-step)} |
| 2 | Column: RMSE baseline vs one-step | same, `metric` = RMSE |
| 3 | Clustered column: one-step vs recursive | X `metric`, Legend `model`, Y `Eval Metric Value`; filter `model` in {XGBoost (one-step), XGBoost (recursive 28-day)} |
| 4 | Bar: SHAP importance | Y `shap_feature_importance[feature]`, X `Mean Absolute SHAP`; sort descending |
| 5 | Bar: SHAP contribution | Y `feature`, X `SHAP Contribution %`; sort descending |
| 6 | Text box | See below |

Because the metrics have different scales, give MAE and RMSE their own visuals. Do not put R² on the same axis.

**Text panel:**
- XGBoost Regressor, recursive 28-day forecast, 100 products.
- SHAP explanation sample: 500 records, 16 input features, max reconstruction error 0.000034332275.
- SHAP shows global feature importance. It is **not causal influence**.
- R² is variance explained, **not prediction accuracy**.
- Recursive WAPE 42.3% and bias -1.28% (slight under-forecast).
- Baseline and one-step values come from a verified notebook evaluation table, not from MySQL. No fixed-horizon baseline is shown.

## Limitations (add as a "Limitations" tooltip page and/or footer on every page)

- The data holds historical sales, not unconstrained customer demand.
- Inventory quantities, lead times, ordering costs and purchase costs are simulated.
- The 95% service level is an assumed target, not a validated achievement.
- Annual demand is projected from the 28-day forecast.
- The forecast uses no actual future sales; future prices are treated as planned prices where available.
- Forecasting covers 100 selected products only.
- The pipeline is notebook-based, not a live scheduled production system.
- The forecast is based on a historical 2016 dataset, not current real-world demand.

To build the tooltip: add a page, Format page > Page information > Allow use as tooltip, size Tooltip, then assign it in each visual's Format > General > Tooltips.

## Final checks

1. Slicers: confirm Year/Category slicers cross-filter Page 1 visuals and do not affect Pages 3 to 5.
2. Edit interactions: switch KPI cards to "none" if you do not want them filtered by chart clicks.
3. View > Performance analyzer: all visuals should load well under 1 s.
4. Save as `Intelligent_Supply_Chain_Inventory_Optimization.pbix`.

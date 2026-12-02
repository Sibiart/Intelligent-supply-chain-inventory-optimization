USE supply_chain_db;

-- 1. Validate database records
-- Expected totals after loading all 10 batches
-- total_records = 5,918,109
-- total_products = 3,049
-- total_units = 7,832,248
-- total_revenue = $22,954,283.77
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT item_id) AS total_products,
    SUM(units_sold) AS total_units,
    SUM(revenue) AS total_revenue
FROM daily_sales;

-- 2. Category performance
SELECT
    p.cat_id AS category,
    SUM(s.units_sold) AS total_units,
    SUM(s.revenue) AS total_revenue
FROM daily_sales s
JOIN products p
    ON s.item_id = p.item_id
GROUP BY p.cat_id
ORDER BY total_revenue DESC;

-- 3. Year-over-year revenue growth
-- The dataset contains partial years for 2011 and 2016.
-- Interpret growth comparisons involving either year with that in mind.
WITH yearly_revenue AS (
    SELECT
        YEAR(date) AS sales_year,
        SUM(revenue) AS total_revenue
    FROM daily_sales
    GROUP BY YEAR(date)
),
growth AS (
    SELECT
        sales_year,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_year
        ) AS previous_revenue
    FROM yearly_revenue
)
SELECT
    sales_year,
    total_revenue,
    previous_revenue,
    ROUND(
        (total_revenue - previous_revenue)
        / NULLIF(previous_revenue, 0) * 100,
        2
    ) AS growth_percentage
FROM growth;

-- 4. ABC inventory classification
-- Project thresholds use cumulative revenue share.
-- A: up to 80% (high priority).
-- B: above 80% through 95% (medium priority).
-- C: above 95% (low priority).
WITH product_revenue AS (
    SELECT
        item_id,
        SUM(revenue) AS total_revenue
    FROM daily_sales
    GROUP BY item_id
),
ranked AS (
    SELECT
        item_id,
        total_revenue,
        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC, item_id
            ROWS UNBOUNDED PRECEDING
        ) / SUM(total_revenue) OVER () * 100
        AS cumulative_percentage
    FROM product_revenue
)
SELECT
    item_id,
    total_revenue,
    ROUND(cumulative_percentage, 2)
        AS cumulative_percentage,
    CASE
        WHEN cumulative_percentage <= 80 THEN 'A'
        WHEN cumulative_percentage <= 95 THEN 'B'
        ELSE 'C'
    END AS abc_class
FROM ranked
ORDER BY total_revenue DESC, item_id;


-- Reconnecting to workbench
SELECT 1;

SHOW GLOBAL STATUS LIKE 'Uptime';

SHOW VARIABLES LIKE 'innodb_buffer_pool_size';

-- Setting optimize ram
SET GLOBAL innodb_buffer_pool_size = 536870912;
SHOW VARIABLES LIKE 'innodb_buffer_pool_size';

SELECT COUNT(*) AS total_records
FROM daily_sales;


-- Validation after shap expalnation
USE supply_chain_db;

SHOW TABLES;

SELECT COUNT(*) FROM demand_forecast;

SELECT COUNT(*) FROM inventory_recommendations;

SELECT COUNT(*) FROM model_performance;

SELECT COUNT(*) FROM shap_feature_importance;
--
DESCRIBE daily_sales
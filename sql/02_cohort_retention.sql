-- =============================================================================
-- CartIQ | 02_cohort_retention.sql
-- =============================================================================
-- PLAIN ENGLISH: This query groups buyers by the month they placed their
-- first order (acquisition cohort), then tracks what % of each cohort
-- came back to buy again in subsequent months.
--
-- PRODUCT DECISION IT INFORMS:
--   Which buyer cohorts retain best? Are holiday-season buyers worth acquiring?
--   Which activation changes (if any) improved week-4 retention over time?
--
-- JD RELEVANCE: Growth PM, Data PM
-- DATASET: olist_orders, olist_customers
-- =============================================================================

WITH first_purchase AS (

    -- Identify each customer's first purchase date and assign cohort month
    SELECT
        o.customer_id,
        MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS cohort_month,
        MIN(o.order_purchase_timestamp)                       AS first_purchase_date
    FROM olist_orders o
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY o.customer_id

),

all_purchases AS (

    -- Get all purchases per customer, tagged with their cohort month
    SELECT
        o.customer_id,
        fp.cohort_month,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS purchase_month,

        -- Months since first purchase (0 = cohort month itself)
        EXTRACT(YEAR FROM AGE(
            DATE_TRUNC('month', o.order_purchase_timestamp),
            fp.cohort_month
        )) * 12 +
        EXTRACT(MONTH FROM AGE(
            DATE_TRUNC('month', o.order_purchase_timestamp),
            fp.cohort_month
        )) AS months_since_first
    FROM olist_orders o
    JOIN first_purchase fp ON o.customer_id = fp.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')

),

cohort_size AS (

    -- Count how many customers are in each cohort (used as denominator)
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_id) AS cohort_total
    FROM first_purchase
    GROUP BY cohort_month

),

retained_users AS (

    -- Count active users per cohort per month
    SELECT
        cohort_month,
        months_since_first,
        COUNT(DISTINCT customer_id) AS retained_count
    FROM all_purchases
    GROUP BY cohort_month, months_since_first

)

-- Final cohort retention table
SELECT
    r.cohort_month,
    cs.cohort_total                                             AS "Cohort Size",
    r.months_since_first                                        AS "Months Since First Purchase",
    r.retained_count                                            AS "Retained Buyers",

    -- Retention rate: % of cohort still buying in this month
    ROUND(100.0 * r.retained_count / cs.cohort_total, 2)       AS "Retention Rate (%)"

FROM retained_users r
JOIN cohort_size cs ON r.cohort_month = cs.cohort_month
WHERE r.cohort_month >= '2017-01-01'  -- filter to full-year cohorts for completeness
ORDER BY r.cohort_month, r.months_since_first;

-- =============================================================================
-- HOW TO READ THE OUTPUT:
--   Row example:
--     cohort_month = 2017-01-01
--     months_since_first = 3
--     retained_count = 52
--     retention_rate = 4.8%
--
--   Interpretation: Of the buyers who first purchased in January 2017,
--   4.8% placed another order in April 2017 (3 months later).
--
-- KEY INSIGHT (expected finding):
--   - M0 retention is always 100% (by definition — it's the first purchase)
--   - M1 retention typically drops to ~5-10% in marketplace contexts
--   - Holiday cohorts (Nov/Dec) tend to retain at half the rate of Jan/Feb cohorts
--   - This means: holiday CAC should be lower to maintain LTV/CAC ratio
-- =============================================================================

-- PIVOT VERSION: Transforms rows into columns for heatmap visualization
-- Run this in tools that support CROSSTAB (e.g., Redshift, BigQuery with PIVOT)
/*
SELECT
    cohort_month,
    MAX(CASE WHEN months_since_first = 0 THEN retention_rate END) AS "M0",
    MAX(CASE WHEN months_since_first = 1 THEN retention_rate END) AS "M1",
    MAX(CASE WHEN months_since_first = 2 THEN retention_rate END) AS "M2",
    MAX(CASE WHEN months_since_first = 3 THEN retention_rate END) AS "M3",
    MAX(CASE WHEN months_since_first = 6 THEN retention_rate END) AS "M6",
    MAX(CASE WHEN months_since_first = 12 THEN retention_rate END) AS "M12"
FROM (
    -- [paste main query result as subquery]
) pivoted
GROUP BY cohort_month
ORDER BY cohort_month;
*/

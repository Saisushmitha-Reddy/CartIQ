-- =============================================================================
-- CartIQ | 03_cart_abandonment.sql
-- =============================================================================
-- PLAIN ENGLISH: Identifies which product categories and sellers have the
-- highest share of canceled or incomplete orders — a proxy for abandonment
-- since Olist doesn't have explicit cart events. Surfaces the highest-risk
-- categories for targeted UX or pricing interventions.
--
-- PRODUCT DECISION IT INFORMS:
--   Which categories should we A/B test checkout UX changes in first?
--   Which sellers have disproportionate abandonment / cancellation rates?
--
-- JD RELEVANCE: E-commerce PM, Growth PM
-- =============================================================================

WITH order_outcomes AS (

    SELECT
        o.order_id,
        o.order_status,
        oi.seller_id,
        p.product_category_name,
        oi.price                                        AS item_price,
        oi.freight_value,

        -- Flag: did this order fail to complete?
        CASE
            WHEN o.order_status IN ('canceled', 'unavailable') THEN 1
            ELSE 0
        END AS is_abandoned

    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    JOIN olist_products p     ON oi.product_id = p.product_id

)

SELECT
    product_category_name                               AS "Category",
    COUNT(order_id)                                     AS "Total Orders",
    SUM(is_abandoned)                                   AS "Abandoned / Canceled",
    ROUND(100.0 * SUM(is_abandoned) / COUNT(order_id), 2) AS "Abandonment Rate (%)",
    ROUND(AVG(item_price), 2)                           AS "Avg Item Price ($)",

    -- GMV at risk: abandoned orders × avg price
    ROUND(SUM(is_abandoned) * AVG(item_price), 2)       AS "GMV at Risk ($)"

FROM order_outcomes
GROUP BY product_category_name
HAVING COUNT(order_id) > 100  -- filter out long-tail categories with low volume
ORDER BY "Abandonment Rate (%)" DESC
LIMIT 20;

-- KEY INSIGHT: High-price categories (e.g., computers, electronics) tend to
-- have higher abandonment — price anxiety at checkout is the likely driver.
-- Intervention: price breakdown, EMI options, trust badges at checkout entry.

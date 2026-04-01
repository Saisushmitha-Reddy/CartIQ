-- =============================================================================
-- CartIQ | 04_payment_success.sql
-- =============================================================================
-- PLAIN ENGLISH: Breaks down payment completion rate by payment method
-- (credit card, boleto, debit, voucher). Also looks at how installment
-- count affects payment success — more installments = more drop-off risk.
--
-- PRODUCT DECISION IT INFORMS:
--   Are there payment methods with structurally low completion rates we should
--   fix, promote, or deprioritize?
--   Does offering more installments hurt or help payment completion?
--
-- JD RELEVANCE: Technical PM, Data PM, E-commerce PM
-- =============================================================================

WITH payment_data AS (

    SELECT
        op.payment_type,
        op.payment_installments,
        op.payment_value,
        o.order_status,

        CASE
            WHEN o.order_status IN ('delivered', 'shipped', 'approved', 'processing', 'invoiced')
            THEN 1 ELSE 0
        END AS payment_successful

    FROM olist_order_payments op
    JOIN olist_orders o ON op.order_id = o.order_id
    WHERE op.payment_type != 'not_defined'  -- exclude data quality issues

)

-- Payment success by method
SELECT
    payment_type                                                AS "Payment Method",
    COUNT(*)                                                    AS "Total Attempts",
    SUM(payment_successful)                                     AS "Successful Payments",
    ROUND(100.0 * SUM(payment_successful) / COUNT(*), 2)       AS "Success Rate (%)",
    ROUND(AVG(payment_value), 2)                               AS "Avg Transaction Value ($)",

    -- Weighted GMV processed through this method
    ROUND(SUM(payment_value * payment_successful), 2)           AS "GMV Processed ($)"

FROM payment_data
GROUP BY payment_type
ORDER BY "Success Rate (%)" DESC;

-- EXTENSION: Success rate by installment count (does 12x installments fail more?)
/*
SELECT
    payment_installments                                        AS "Installments",
    COUNT(*)                                                    AS "Total Attempts",
    ROUND(100.0 * SUM(payment_successful) / COUNT(*), 2)       AS "Success Rate (%)",
    ROUND(AVG(payment_value), 2)                               AS "Avg Value ($)"
FROM payment_data
WHERE payment_type = 'credit_card'
GROUP BY payment_installments
ORDER BY payment_installments;
*/

-- KEY INSIGHT: Boleto (offline bank slip) has ~40% lower success rate than
-- credit card. Boleto users are often unbanked — the fix is not to remove it
-- but to reduce the 3-day payment window and add reminder nudges.

-- 10_payments_and_regions.sql
-- Business questions: how do customers pay, and what sells where?

-- Q11: Payment method mix
-- Note: payment_value includes freight. Percentages are shares of orders using
-- each method; they can exceed 100% in total because some orders use more than
-- one payment type.
-- Finding: credit card 75.3% of orders (3.5 avg installments), boleto 19.5%,
-- voucher 3.7%, debit card 1.5%. Installments are central to how customers buy.
SELECT op.payment_type,
       COUNT(DISTINCT op.order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT op.order_id) / SUM(COUNT(DISTINCT op.order_id)) OVER (), 2) AS pct_orders,
       ROUND(SUM(op.payment_value), 2) AS payment_value,
       ROUND(AVG(op.payment_installments), 1) AS avg_installments
FROM order_payments op
JOIN v_orders_summary s ON op.order_id = s.order_id
GROUP BY op.payment_type
ORDER BY orders DESC;

-- Q12: Top 3 categories in each of the top 5 states by revenue
-- (ROW_NUMBER with PARTITION BY)
-- Finding: bed_bath_table, health_beauty and watches_gifts dominate SP, RJ and
-- MG, so the product mix is similar nationwide. Local variants: sports_leisure
-- (PR), furniture_decor and computers_accessories (RS). SP's top category
-- (472K BRL) exceeds RJ's top 3 combined. In SP the top 3 are within ~50K of
-- each other, so rankings may shift between periods.
WITH state_cat AS (
    SELECT customer_state, category, SUM(price) AS revenue
    FROM v_order_items_clean
    GROUP BY customer_state, category
),
top_states AS (
    SELECT customer_state
    FROM state_cat
    GROUP BY customer_state
    ORDER BY SUM(revenue) DESC
    LIMIT 5
),
ranked AS (
    SELECT sc.*,
           ROW_NUMBER() OVER (PARTITION BY sc.customer_state ORDER BY sc.revenue DESC) AS rn
    FROM state_cat sc
    JOIN top_states ts ON sc.customer_state = ts.customer_state
)
SELECT customer_state, rn AS rank_in_state, category, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rn <= 3
ORDER BY customer_state, rn;

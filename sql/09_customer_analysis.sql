-- 09_customer_analysis.sql
-- Business question: how many customers come back, and who is most valuable?
-- Customers are identified by customer_unique_id (the real person).

-- Q9: Repeat purchase rate
-- Finding: 2,801 of 93,358 customers (3.00%) ordered more than once.
WITH c AS (
    SELECT customer_unique_id, COUNT(DISTINCT order_id) AS orders
    FROM v_orders_summary
    GROUP BY customer_unique_id
)
SELECT COUNT(*) AS customers,
       COUNT(*) FILTER (WHERE orders > 1) AS repeat_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1) / COUNT(*), 2) AS repeat_pct
FROM c;

-- Q10: RFM segmentation (NTILE, CASE)
-- Recency = days since last order (relative to the last date in the data)
-- Frequency = number of orders; Monetary = total product revenue.
-- About 97% of customers ordered once, so NTILE on frequency would be
-- meaningless; frequency is scored manually (1, 2, 3+).
-- Finding:
--   New high-value      15.5% of customers, 29.3% of revenue (avg 267 BRL)
--   At-risk high-value  14.8% of customers, 28.9% of revenue (avg 277 BRL)
--   Lapsed one-time     43.5% of customers, 27.2% of revenue (avg 89 BRL)
--   Recent one-time     23.2% of customers,  9.1% of revenue (avg 56 BRL)
--   Repeat + Champions   3.0% of customers,  5.5% of revenue
-- High-value one-time buyers (~30% of customers) generate ~58% of revenue.
-- Recommendation: retention campaigns for the ~13.8K at-risk high-value customers.
WITH base AS (
    SELECT customer_unique_id,
           MAX(order_purchase_timestamp)::date AS last_order,
           COUNT(DISTINCT order_id)            AS frequency,
           SUM(revenue)                        AS monetary
    FROM v_orders_summary
    GROUP BY customer_unique_id
),
rfm AS (
    SELECT *,
           (SELECT MAX(order_purchase_timestamp)::date FROM v_orders_summary) - last_order AS recency_days
    FROM base
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,  -- 5 = most recent
           NTILE(5) OVER (ORDER BY monetary)          AS m_score,  -- 5 = highest spend
           CASE WHEN frequency >= 3 THEN 3 WHEN frequency = 2 THEN 2 ELSE 1 END AS f_score
    FROM rfm
),
segmented AS (
    SELECT *,
           CASE
             WHEN f_score >= 2 AND r_score >= 4 THEN 'Champions'
             WHEN f_score >= 2                  THEN 'Repeat customers'
             WHEN r_score >= 4 AND m_score >= 4 THEN 'New high-value'
             WHEN r_score >= 4                  THEN 'Recent one-time'
             WHEN r_score <= 2 AND m_score >= 4 THEN 'At-risk high-value'
             ELSE 'Lapsed one-time'
           END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_customers,
       ROUND(SUM(monetary), 2) AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 2) AS pct_revenue,
       ROUND(AVG(monetary), 2) AS avg_spend
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;

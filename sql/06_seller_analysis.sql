-- 06_seller_analysis.sql
-- Business question: how concentrated is revenue across sellers, and who are
-- the top performers and risk accounts?

-- Q4: Revenue concentration by seller decile (NTILE)
-- Finding: of 2,970 sellers, the top 10% (297) generate 67.1% of revenue,
-- the top 20% generate 82.3%, and the bottom 50% together generate 3.9%.
-- Recommendation: key-account management for the top decile; review the
-- cost-to-serve of the long tail.
WITH seller_rev AS (
    SELECT seller_id,
           COUNT(DISTINCT order_id) AS orders,
           SUM(price)               AS revenue
    FROM v_order_items_clean
    GROUP BY seller_id
),
ranked AS (
    SELECT *, NTILE(10) OVER (ORDER BY revenue DESC) AS decile
    FROM seller_rev
)
SELECT decile,
       COUNT(*)                   AS sellers,
       ROUND(SUM(revenue), 2)     AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS pct_of_revenue
FROM ranked
GROUP BY decile
ORDER BY decile;

-- Q5: Seller scorecard: revenue rank, orders, average review (ROW_NUMBER)
-- Finding: the top 10 sellers earn about 1.75M BRL (~13% of revenue). Their
-- average review ranges from 3.35 to 4.37, so size does not predict quality.
-- The #5 seller (186K BRL, 973 orders) has a 3.35 rating: high revenue, high
-- risk. Sellers #4 and #6 pair strong revenue with the best ratings.
WITH seller_stats AS (
    SELECT oi.seller_id,
           COUNT(DISTINCT oi.order_id)   AS orders,
           ROUND(SUM(oi.price), 2)       AS revenue,
           ROUND(AVG(r.review_score), 2) AS avg_review
    FROM v_order_items_clean oi
    LEFT JOIN v_reviews_clean r ON oi.order_id = r.order_id
    GROUP BY oi.seller_id
)
SELECT ROW_NUMBER() OVER (ORDER BY revenue DESC) AS revenue_rank,
       seller_id, orders, revenue, avg_review
FROM seller_stats
ORDER BY revenue_rank
LIMIT 10;

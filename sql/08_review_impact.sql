-- 08_review_impact.sql
-- Business question: does late delivery hurt customer satisfaction?

-- Q8: Review score, late vs on-time
-- Finding: on-time orders average 4.29 stars (9.2% give 1-2 stars); late
-- orders average 2.57 (54.1% give 1-2 stars). Lateness is associated with a
-- 1.7-point drop. This shows association, not proof of causation.
SELECT CASE WHEN s.order_delivered_customer_date > s.order_estimated_delivery_date
            THEN 'Late' ELSE 'On time' END AS delivery_status,
       COUNT(*) AS orders,
       ROUND(AVG(r.review_score), 2) AS avg_review,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.review_score <= 2) / COUNT(*), 2) AS pct_low_scores
FROM v_orders_summary s
JOIN v_reviews_clean r ON s.order_id = r.order_id
WHERE s.order_delivered_customer_date IS NOT NULL
GROUP BY 1;

-- Q8b: Review score by days late
-- Finding: 4.29 (on time) -> 3.77 (1-3 days late) -> 2.32 (4-7 days) -> 1.73
-- (8+ days). Short delays cost about 0.5 points; the sharp drop begins after
-- 3 days. 3,252 of 7,661 late orders (42%) are 8+ days late.
-- Recommendation: prevent 4+ day delays and send proactive updates for
-- shorter ones.
SELECT CASE
         WHEN d.days_late <= 0 THEN '1. On time or early'
         WHEN d.days_late <= 3 THEN '2. 1-3 days late'
         WHEN d.days_late <= 7 THEN '3. 4-7 days late'
         ELSE                       '4. 8+ days late'
       END AS delay_bucket,
       COUNT(*) AS orders,
       ROUND(AVG(d.review_score), 2) AS avg_review
FROM (
    SELECT r.review_score,
           EXTRACT(EPOCH FROM (s.order_delivered_customer_date - s.order_estimated_delivery_date)) / 86400 AS days_late
    FROM v_orders_summary s
    JOIN v_reviews_clean r ON s.order_id = r.order_id
    WHERE s.order_delivered_customer_date IS NOT NULL
) d
GROUP BY 1
ORDER BY 1;

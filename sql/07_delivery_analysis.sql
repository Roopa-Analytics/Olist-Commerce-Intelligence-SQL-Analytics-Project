-- 07_delivery_analysis.sql
-- Business question: how long does delivery take and where are orders late?
-- Excludes the 8 delivered orders without a delivery date (see data quality).

-- Q6: Overall delivery performance
-- Finding: 96,470 orders; average delivery 12.6 days; 7,826 orders (8.11%)
-- arrived later than the estimated date.
SELECT COUNT(*) AS delivered_orders,
       ROUND(AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 86400), 1) AS avg_delivery_days,
       COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) AS late_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*), 2) AS late_pct
FROM v_orders_summary
WHERE order_delivered_customer_date IS NOT NULL;

-- Q7: Delivery performance by state (RANK); states under 100 orders excluded
-- Finding: the north-east is worst: AL 23.9% late (24.5 days), MA 19.7%,
-- PI 16.0%, CE 15.3%, SE 15.2%, BA 14.0%. AL is about 3x the national rate.
-- RJ matters most by volume: 12,350 orders at 13.5% late is roughly one fifth
-- of all late orders. PA has long delivery times (23.8 days) but a lower late
-- rate (12.4%), suggesting more realistic estimates there.
SELECT customer_state,
       COUNT(*) AS orders,
       ROUND(AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 86400), 1) AS avg_delivery_days,
       ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*), 2) AS late_pct,
       RANK() OVER (ORDER BY 100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*) DESC) AS worst_rank
FROM v_orders_summary
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 100
ORDER BY worst_rank;

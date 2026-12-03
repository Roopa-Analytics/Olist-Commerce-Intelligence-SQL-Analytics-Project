-- 04_sales_analysis.sql
-- Business question: is revenue growing, and is there seasonality?
-- Analysis window: Jan 2017 - Aug 2018 (earlier months have fewer than 300
-- orders; later months are too thin to use).

-- Q1: Monthly revenue and month-over-month growth (LAG)
-- Finding: revenue grew about 6x from Jan to Oct 2017, peaked in Nov 2017
-- (987,765 BRL, 7,289 orders; +52% MoM, Black Friday), then plateaued at
-- roughly 830K-980K BRL per month through Aug 2018.
-- Aug 2018 vs Aug 2017: about +51% year over year.
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month,
           COUNT(*)                AS orders,
           ROUND(SUM(revenue), 2)  AS revenue
    FROM v_orders_summary
    WHERE order_purchase_timestamp >= '2017-01-01'
      AND order_purchase_timestamp <  '2018-09-01'
    GROUP BY 1
)
SELECT month, orders, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q2: Underlying trend: 3-month moving average and running total
-- Finding: the moving average rose from ~173K (Feb 2017) to a peak of ~968K
-- (May 2018), then fell about 12% to ~854K by Aug 2018, so growth has stalled.
-- Cumulative revenue reaches 13.18M BRL, reconciling with the 13.22M in the
-- base view once ~40K BRL of 2016 data is excluded.
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month,
           ROUND(SUM(revenue), 2) AS revenue
    FROM v_orders_summary
    WHERE order_purchase_timestamp >= '2017-01-01'
      AND order_purchase_timestamp <  '2018-09-01'
    GROUP BY 1
)
SELECT month, revenue,
       ROUND(AVG(revenue) OVER (ORDER BY month
             ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3m,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2)         AS running_total
FROM monthly
ORDER BY month;

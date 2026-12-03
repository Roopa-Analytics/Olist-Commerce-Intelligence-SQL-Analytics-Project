-- 05_product_analysis.sql
-- Business question: do a few categories generate most of the revenue?

-- Q3: Category Pareto analysis (RANK, cumulative %)
-- Finding: top 9 of 72 categories = 58.9% of revenue; top 5 (health_beauty,
-- watches_gifts, bed_bath_table, sports_leisure, computers_accessories) = 39.8%.
-- The largest category is only 9.3%, so concentration risk by category is low.
WITH cat AS (
    SELECT category, ROUND(SUM(price), 2) AS revenue
    FROM v_order_items_clean
    GROUP BY category
)
SELECT RANK() OVER (ORDER BY revenue DESC) AS rnk,
       category,
       revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS pct_of_total,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC)
             / SUM(revenue) OVER (), 2) AS cumulative_pct
FROM cat
ORDER BY revenue DESC;

-- Q3b: How many categories make up 80% of revenue?
-- Finding: 17 categories are within 80%, and the 18th crosses it, so
-- 18 of 72 categories (25%) generate 80% of revenue (80/20 rule).
WITH cat AS (
    SELECT category, SUM(price) AS revenue
    FROM v_order_items_clean
    GROUP BY category
),
cum AS (
    SELECT category, revenue,
           100.0 * SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () AS cumulative_pct
    FROM cat
)
SELECT COUNT(*) AS categories_total,
       COUNT(*) FILTER (WHERE cumulative_pct <= 80) AS categories_within_80pct
FROM cum;

-- Q3c: What is behind the 'unknown' category?
-- Finding: unknown was 175,967 BRL (1.33% of revenue). 170,727 BRL (97%) has
-- no category in the raw data; the rest came from two categories missing in
-- the translation table (portateis_cozinha... 3,934 BRL; pc_gamer 1,307 BRL),
-- fixed in 03_data_cleaning_views.sql.
-- Decision: keep the remainder as 'unknown' and document it as a limitation.
SELECT CASE WHEN p.product_category_name IS NULL THEN 'no category in raw data'
            ELSE 'missing translation: ' || p.product_category_name END AS reason,
       ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN product_category_translation t
       ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
  AND t.product_category_name_english IS NULL
GROUP BY 1
ORDER BY revenue DESC;

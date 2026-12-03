-- 03_data_cleaning_views.sql
-- Stage 4: reusable clean layer. All later analysis starts from these views.

-- Fix: two categories are missing from the translation table (idempotent).
INSERT INTO product_category_translation (product_category_name, product_category_name_english)
SELECT 'pc_gamer', 'pc_gamer'
WHERE NOT EXISTS (SELECT 1 FROM product_category_translation WHERE product_category_name = 'pc_gamer');

INSERT INTO product_category_translation (product_category_name, product_category_name_english)
SELECT 'portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_food_preparers'
WHERE NOT EXISTS (SELECT 1 FROM product_category_translation
                  WHERE product_category_name = 'portateis_cozinha_e_preparadores_de_alimentos');

-- View 1: one row per item, delivered orders only, with English category names
CREATE OR REPLACE VIEW v_order_items_clean AS
SELECT o.order_id, c.customer_unique_id, c.customer_state,
       o.order_purchase_timestamp,
       o.order_delivered_customer_date,
       o.order_estimated_delivery_date,
       oi.product_id, oi.seller_id,
       COALESCE(t.product_category_name_english, 'unknown') AS category,
       oi.price, oi.freight_value
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN product_category_translation t
       ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered';

-- View 2: one row per order (safe for counting orders and customers)
CREATE OR REPLACE VIEW v_orders_summary AS
SELECT order_id, customer_unique_id, customer_state,
       order_purchase_timestamp, order_delivered_customer_date,
       order_estimated_delivery_date,
       COUNT(*)           AS items,
       SUM(price)         AS revenue,
       SUM(freight_value) AS freight
FROM v_order_items_clean
GROUP BY order_id, customer_unique_id, customer_state,
         order_purchase_timestamp, order_delivered_customer_date,
         order_estimated_delivery_date;

-- View 3: one review per order (latest wins)
CREATE OR REPLACE VIEW v_reviews_clean AS
SELECT order_id, review_score
FROM (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_answer_timestamp DESC) AS rn
    FROM order_reviews
) r
WHERE rn = 1;

-- Validation
-- Result: 96,478 delivered orders, 13,221,498.11 BRL product revenue.
SELECT COUNT(*) AS delivered_orders,
       ROUND(SUM(revenue), 2) AS total_revenue
FROM v_orders_summary;

-- Result: 98,673 rows = 98,673 distinct orders (one review per order).
SELECT COUNT(*) AS rows_in_view,
       COUNT(DISTINCT order_id) AS distinct_orders
FROM v_reviews_clean;

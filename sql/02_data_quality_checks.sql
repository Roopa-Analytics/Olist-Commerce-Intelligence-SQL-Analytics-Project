-- 02_data_quality_checks.sql
-- Stage 3: test the data for duplicates, nulls, orphans and impossible values.

-- Check 1: Are order IDs unique in orders?
-- Finding: Yes. 99,441 rows = 99,441 distinct orders.
-- Decision: no deduplication needed for orders.
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_orders
FROM orders;

-- Check 2: Are nulls in order dates explained by order status?
-- Finding: nulls in shipped / canceled / unavailable / invoiced / processing /
-- created / approved orders are expected (stage not reached).
-- Suspicious: among 96,478 delivered orders, 14 have no approval date,
-- 2 no carrier date and 8 no delivery date (about 0.02%).
-- Decision: revenue analysis uses delivered orders only; the 8 orders without
-- a delivery date are excluded from delivery-time analysis only.
SELECT order_status,
       COUNT(*) AS orders,
       COUNT(*) FILTER (WHERE order_approved_at IS NULL)             AS null_approved,
       COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL)  AS null_carrier,
       COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS null_delivered
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Check 3: Orphan records (broken links between tables)
-- Finding: 0 order_items without an order; 775 orders have no items.
-- Decision: revenue is computed through order_items, so these 775 add no revenue.
SELECT 'order_items with no matching order' AS issue, COUNT(*) AS cnt
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'orders with no items', COUNT(*)
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- Check 3b: Which statuses do the 775 item-less orders have?
-- Finding: 603 unavailable, 164 canceled, 5 created, 2 invoiced, 1 shipped.
-- None are delivered, so revenue is unaffected.
SELECT o.order_status, COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;

-- Check 4: Are reviews unique per order?
-- Finding: 99,224 review rows, 98,410 distinct review_ids (814 repeats),
-- 98,673 distinct orders reviewed. 768 orders have no review.
-- Decision: keep one review per order (latest) with ROW_NUMBER();
-- use LEFT JOIN so unreviewed orders are not dropped.
SELECT COUNT(*)                  AS total_reviews,
       COUNT(DISTINCT review_id) AS distinct_review_ids,
       COUNT(DISTINCT order_id)  AS distinct_orders_reviewed
FROM order_reviews;

-- Check 4b: How many orders have more than one review?
-- Finding: 547 orders (551 extra rows, so a few orders have 3+ reviews).
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) t;

-- Check 5: Impossible dates (delivered before purchase)
-- Finding: 0 rows. Delivery dates are logically consistent.
SELECT COUNT(*) AS invalid_dates
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

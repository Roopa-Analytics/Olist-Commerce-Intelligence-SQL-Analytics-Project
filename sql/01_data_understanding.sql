-- 01_data_understanding.sql
-- Stage 2: understand the grain (what one row means) of each table.

-- Q1: What does one row in order_items represent?
-- Finding: one row = one item line within an order. 112,650 rows but only
-- 98,666 distinct orders, so an order can contain several items.
-- Risk: joining orders to order_items repeats the order, so COUNT(*) over-counts.
SELECT COUNT(*)                 AS rows_in_order_items,
       COUNT(DISTINCT order_id) AS distinct_orders
FROM order_items;

-- Q2: Does customer_id identify a real person?
-- Finding: No. 99,441 customer_ids but only 96,096 unique people.
-- customer_id is generated per order; customer_unique_id is the real customer.
-- Decision: use customer_unique_id for all customer-level analysis.
SELECT COUNT(*)                            AS customer_rows,
       COUNT(DISTINCT customer_id)         AS distinct_customer_ids,
       COUNT(DISTINCT customer_unique_id)  AS distinct_real_customers
FROM customers;

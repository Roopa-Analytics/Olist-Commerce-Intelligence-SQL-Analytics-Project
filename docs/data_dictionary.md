# Data Dictionary

| Table | Grain (one row =) | Key | Notes |
|---|---|---|---|
| customers | one customer record per order | customer_id | customer_unique_id identifies the real person |
| orders | one order | order_id | status and purchase/approval/delivery/estimate timestamps |
| order_items | one item line within an order | order_id + order_item_id | price and freight per item |
| order_payments | one payment record for an order | order_id + payment_sequential | an order can have several payments |
| order_reviews | one review | review_id (not unique in raw data) | some orders have multiple reviews |
| products | one product | product_id | category name in Portuguese |
| sellers | one seller | seller_id | |
| product_category_translation | one category name | product_category_name | Portuguese to English |
| geolocation | one coordinate record | none | many rows per zip prefix; not used in this analysis |

## Views created

| View | Grain | Purpose |
|---|---|---|
| v_order_items_clean | item line, delivered orders only | product, category and customer analysis |
| v_orders_summary | one row per order | safe for counting orders, revenue and customers |
| v_reviews_clean | one review per order (latest) | joins without double counting |

## Definitions
- **Revenue:** sum of item price (freight excluded).
- **Late order:** delivered after the estimated delivery date.
- **Repeat customer:** a customer_unique_id with more than one delivered order.

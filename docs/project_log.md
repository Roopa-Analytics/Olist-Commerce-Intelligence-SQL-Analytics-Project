# Project Log

## Stage 1: Setup
- Created PostgreSQL database and 9 tables; loaded all CSVs.
- Verified row counts against the source dataset.

## Stage 2: Data understanding
- orders: one row = one order. order_items: one row = one item in an order.
- Risk: joining orders to order_items repeats orders, so COUNT(*) over-counts.
- customers: customer_id is per order; customer_unique_id is the real person (99,441 ids vs 96,096 people).
- Decision: group by customer_unique_id for customer analysis.

## Stage 3: Data quality
- No duplicate order_id.
- Nulls in date columns are mostly explained by order status. 8 delivered orders lack a delivery date and are excluded from delivery-time analysis only.
- 775 orders have no items (none delivered); 0 orphan items.
- 547 orders have multiple reviews; 768 orders have none.
- No impossible dates.
- Decision: revenue analysis uses delivered orders only (96,478 of 99,441).

## Stage 4: Cleaning
- Built v_order_items_clean, v_orders_summary, v_reviews_clean.
- Added two missing category translations.
- Validated: 96,478 delivered orders, 13,221,498.11 BRL revenue, one review per order.

## Stage 5: Analysis
- Completed 12 analyses across sales, products, sellers, delivery, reviews, customers and payments (see sql/04 to sql/10).

## Next
- Power BI dashboard (3 pages), screenshots, final README update.

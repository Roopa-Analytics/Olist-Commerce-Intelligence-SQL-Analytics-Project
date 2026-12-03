# Olist Commerce Intelligence

End-to-end SQL analytics on 96K+ delivered Brazilian e-commerce orders (13.2M BRL) using **PostgreSQL**: data quality checks, clean analytical views, window functions, RFM segmentation and delivery-impact analysis. A Power BI dashboard is planned as the next phase.

## Business Problem

Olist connects small sellers to marketplaces across Brazil. This project answers:

- How is revenue trending, and is there seasonality?
- Which categories and sellers drive the most value, and how concentrated is it?
- How many customers come back, and who is most valuable?
- Where are deliveries late, and how does lateness affect reviews?

## Key Findings

| # | Finding |
|---|---|
| 1 | Revenue grew ~6x during 2017, peaked in Nov 2017 (987K BRL, Black Friday), then plateaued at 830K-980K BRL/month in 2018. |
| 2 | 18 of 72 categories (25%) generate 80% of revenue; no single category exceeds 9.4%. |
| 3 | The top 10% of sellers generate 67% of revenue; the bottom 50% generate under 4%. |
| 4 | 8.1% of orders arrive late; late orders average 2.57 stars vs 4.29 on time. Reviews fall sharply after 3 days late. |
| 5 | Late rates are highest in the north-east (AL 23.9%, MA 19.7%, PI 16.0%). |
| 6 | Only 3.0% of customers repeat; high-value one-time buyers (~30% of customers) generate ~58% of revenue. |
| 7 | 75% of orders are paid by credit card, averaging 3.5 installments. |

Full detail and recommendations: [docs/insights.md](docs/insights.md)

## Methodology

| Stage | What was done | File |
|---|---|---|
| 1. Setup | Created PostgreSQL schema, loaded 9 tables, verified row counts | `00_schema.sql` |
| 2. Data understanding | Established table grain; found that `customer_id` is per order, not per person | `01_data_understanding.sql` |
| 3. Data quality | Checked duplicates, nulls, orphans, duplicate reviews, impossible dates | `02_data_quality_checks.sql` |
| 4. Cleaning | Built 3 reusable views, fixed missing category translations | `03_data_cleaning_views.sql` |
| 5. Analysis | Sales, products, sellers, delivery, reviews, customers, payments | `04` to `10` |
| 6. Insights | Findings and recommendations | `docs/insights.md` |
| 7. Dashboard | Power BI (in progress) | `dashboard/` |

## SQL Techniques Used

- CTEs (multi-step and nested)
- Window functions: `LAG`, `RANK`, `ROW_NUMBER`, `NTILE`, running totals, moving averages with frame clauses, cumulative percentages
- Conditional aggregation with `FILTER` and `CASE`
- Views as a reusable clean layer
- Deduplication with `ROW_NUMBER() OVER (PARTITION BY ...)`
- Date arithmetic and bucketing

## Data Quality Highlights

- `order_items` has 112,650 rows but only 98,666 distinct orders, so joins can double-count unless handled.
- `customer_id` is generated per order; `customer_unique_id` identifies the real customer (99,441 ids vs 96,096 people).
- 547 orders have multiple reviews; one review per order is kept (latest).
- 775 orders have no items (none delivered), so they add no revenue.
- ~1.3% of revenue had no category; two missing translations were fixed and the remainder is labelled `unknown`.

## Data Model

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    orders ||--o{ order_payments : paid_by
    orders ||--o{ order_reviews : receives
    products ||--o{ order_items : appears_in
    sellers ||--o{ order_items : sells
    product_category_translation ||--o{ products : translates
```

## Repository Structure

```
olist-commerce-intelligence/
├── README.md
├── sql/            numbered scripts, run in order
├── docs/           insights, project log, data dictionary
├── data/           download instructions (CSVs not included)
├── dashboard/      Power BI file (coming soon)
└── images/         screenshots
```

## How to Reproduce

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. Create a PostgreSQL database named `olist`.
3. Run `sql/00_schema.sql` to create the tables.
4. Load each CSV into its table (pgAdmin Import/Export, or `\copy ... CSV HEADER`).
5. Run the scripts `01` to `10` in order. Script `03` creates the views the later scripts depend on.

## Dashboard

*Coming soon: a 3-page Power BI dashboard (executive overview, customers and sellers, operations).*

## Limitations

- Analysis window for trends is Jan 2017 - Aug 2018; other months have too little data.
- Review and delivery results show association, not causation.
- Revenue is product price only; freight is excluded.
- The 2018 slowdown may partly reflect incomplete data near the end of the dataset.

## Author

**Roopashree P** | BCA (Data Analytics) | [LinkedIn](https://www.linkedin.com/in/roopa06/) | [GitHub](https://github.com/Roopa-Analytics)

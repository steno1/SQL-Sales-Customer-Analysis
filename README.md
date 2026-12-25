# NorthStar Retail | SQL Sales & Customer Analytics

**Portfolio case study | SQLite | Retail analytics | Synthetic dataset**

## Executive summary

Analysed a two-year retail transaction dataset (2024–2025) to understand sales performance, customer behaviour, product profitability, geographic contribution and returns. This is a reproducible SQL case study using the supplied SQLite database; it is **not real company data**.

### Verified headline metrics

| KPI | Result |
|---|---:|
| Completed orders | 1,401 |
| Customers with completed purchases | 180 |
| Booked revenue after discounts, before returns | £1,100,101.03 |
| Estimated gross profit before returns | £355,187.03 |
| Estimated gross margin before returns | 32.29% |
| Average completed order value | £785.23 |
| Repeat purchasers | 179 of 180 purchasers (99.44%) |

**Highest-revenue channel:** Online (£681,888.05).  
**Highest-revenue product category:** Computing (£342,007.95).

These figures are calculated from completed orders only. Cancellations are excluded. Returns are analysed separately rather than silently subtracted from sales.

## Business questions

1. How much revenue and estimated gross profit did completed orders generate?
2. How did sales change month by month across 2024–2025?
3. Which products and categories contribute the most revenue and estimated gross profit?
4. How many customers are repeat purchasers, and which customers generate the most sales?
5. Which categories have the highest unit return rates?
6. Which regions and sales channels contribute most to revenue?
7. Which customers appear most valuable or at risk based on RFM scoring?
8. How does monthly repeat activity vary by first-purchase cohort?
9. Do independently aggregated revenue totals reconcile, and are referential integrity checks clean?

## Database structure

Five relational tables: `customers` (180), `products` (26), `orders` (1,450), `order_items` (2,585), and `returns` (160). The transactional grain is **one row per order item**. The tables connect through customer, order, product and order-item IDs.

## SQL skills demonstrated

`JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`-style business filtering, conditional `CASE`, date grouping with `strftime`, `NULLIF`, `COALESCE`, CTEs, `LAG`, `DENSE_RANK`, `NTILE`, and windowed totals; cohort analysis, data-quality checks and independent reconciliation.

## Project structure

- `northstar_retail.db` — original SQLite database (synthetic data)
- `sql/01_data_quality.sql` — data integrity and assumptions
- `sql/02_sales_kpis.sql` — revenue, profit, AOV, channels
- `sql/03_monthly_trends.sql` — time series and month-on-month growth
- `sql/04_product_profitability.sql` — product/category performance
- `sql/05_customer_segmentation.sql` — customer purchase frequency and revenue
- `sql/06_returns_analysis.sql` — returns by category and reason
- `sql/07_regional_performance.sql` — geographic contribution and ranking
- `sql/08_rfm_customer_segments.sql` — recency, frequency, monetary segmentation
- `sql/09_customer_cohort_retention.sql` — monthly first-purchase cohorts and repeat activity
- `sql/10_reconciliation_and_controls.sql` — referential integrity, return checks, revenue reconciliation
- `DATA_MODEL.md` — entity relationship diagram and table grain
- `results/` — CSV outputs of selected queries

## How to reproduce

1. Install **DB Browser for SQLite** or use SQLite 3.
2. Open `northstar_retail.db`.
3. Go to **Execute SQL** and open a script in the `sql/` folder.
4. Execute each SQL statement individually; scripts containing multiple statements return multiple result sets.
5. Compare the results with `results/` CSV files and the headline KPIs above.

SQLite command-line example: `sqlite3 northstar_retail.db < sql/02_sales_kpis.sql`.

## Extended analysis

- **RFM:** `08_rfm_customer_segments.sql` uses relative quartile scores. Segments are descriptive prioritisation groups, not proven predictors of churn.
- **Cohort retention:** `09_customer_cohort_retention.sql` measures whether a cohort purchased again in each subsequent month, not whether customers continuously subscribed. Later cohorts have less time to return.
- **Quality controls:** `10_reconciliation_and_controls.sql` checks invalid links and amounts and independently reconciles item-grain and order-grain revenue.

## Findings and suggested actions

- **Sales mix:** Online is the largest revenue channel. Compare conversion and acquisition costs before allocating additional marketing budget; these are not in the dataset.
- **Product mix:** Computing leads booked revenue. Review estimated gross profit alongside revenue before choosing promotional priorities.
- **Repeat purchasing:** 99.44% of purchasing customers placed at least two completed orders during the observation period. Explore whether retention initiatives would be worthwhile; this is not a cohort retention metric.
- **Return data quality:** 3 of 160 return records lack a documented reason. Improve reason capture to make operational diagnosis more reliable.

## Definitions and limitations

- **Booked revenue:** `quantity × order_item.unit_price × (1 − discount_pct)` on completed orders; excludes cancelled orders. **It is before returns**, tax, shipping and any unrecorded fees.
- **Estimated gross profit:** booked revenue minus `quantity × products.unit_cost`; product cost is treated as the available reference cost, not historical cost. It excludes overhead and returns.
- **AOV:** booked revenue / distinct completed order IDs, not order-item rows.
- **Returns:** returned units are compared with sold units and estimated at original discounted sale price. Return dates can differ from order dates; no claim of cash refunds or monthly net revenue is made.
- **Customer repeat rate:** customers with ≥2 completed orders divided by customers with ≥1 completed order. This is not a causal estimate or cohort retention rate.
- **Data provenance:** synthetic practice data; findings demonstrate analysis skills, not real-world company performance.

## Reproducibility and scope

All analytical scripts are provided alongside the SQLite database and selected CSV outputs. The analysis uses synthetic retail data for portfolio demonstration; the business findings are specific to this dataset and should not be interpreted as claims about a real company.

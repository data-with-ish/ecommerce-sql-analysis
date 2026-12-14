# E-commerce Sales Analysis in Advanced SQL

Seven business questions about a Brazilian marketplace, answered in SQL (DuckDB). Python only loads the data, runs the queries and draws charts.

## Key findings (delivered orders)
- **Customers rarely come back.** Only 3.0% ordered twice or more, and typically under 1% of a monthly cohort returns in any of the next three months.
- **Late delivery goes with bad reviews.** 1-2 star reviews are 9.3% for on-time orders and 79.3% for orders 8+ days late.
- **Big one-time spenders matter.** The two "big spender" segments bring in 52.3% of revenue.
- **Revenue is concentrated in a few categories.** 17 of 74 make up about 80%.
- **Growth flattened in 2018.** Monthly revenue stayed between R$826k and R$978k from January to August.

## Recommendations (to test)
1. Flag orders at risk of being late and contact those customers early.
2. Trial a follow-up offer for high-spending first-time buyers, measured against a control group.

![Monthly revenue](results/monthly_revenue.png)
![Late delivery and reviews](results/delivery_reviews.png)
![Top categories](results/top_categories.png)

## Queries
| Question | SQL | Techniques | Result |
|---|---|---|---|
| Is revenue growing? | [01](sql/01_monthly_growth.sql) | `LAG`, moving-average window frame, running total | [csv](results/01_monthly_growth.csv) |
| Do customers return? | [02](sql/02_cohort_retention.sql) | cohort CTEs, `FIRST_VALUE`, `FILTER` | [csv](results/02_cohort_retention.csv) |
| Who is valuable? | [03](sql/03_rfm_segments.sql) | RFM with `NTILE`, share of total | [csv](results/03_rfm_segments.csv) |
| Which categories matter? | [04](sql/04_category_pareto.sql) | `RANK`, cumulative share | [csv](results/04_category_pareto.csv) |
| Who are the top sellers? | [05](sql/05_top_sellers_by_state.sql) | `DENSE_RANK`, `QUALIFY`, `SEMI JOIN` | [csv](results/05_top_sellers_by_state.csv) |
| Does lateness hurt reviews? | [06](sql/06_delivery_vs_reviews.sql) | `CASE`, conditional aggregation | [csv](results/06_delivery_vs_reviews.csv) |
| When is the second order? | [07](sql/07_time_to_second_order.sql) | `ROW_NUMBER`, `LAG`, quantiles | [csv](results/07_time_to_second_order.csv) |

All queries read the clean view in [00_views.sql](sql/00_views.sql).

## Run it
```bash
pip install -r requirements.txt
python scripts/download.py
python run.py
python -m pytest
```

## Data
[Olist's public sample](https://github.com/olist/work-at-olist-data) of anonymised orders. The data is downloaded, not stored here.

## Limitations
- A sample from one marketplace, ending in 2018.
- Revenue is item price only, without freight, costs or profit.
- Late delivery and low reviews are associated; this does not prove cause.
- 829 of the 2,801 second orders were placed the same day, so true repeat behaviour may be lower than 3%.

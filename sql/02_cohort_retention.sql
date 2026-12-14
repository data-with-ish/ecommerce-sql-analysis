-- Do customers come back? Monthly cohorts and the share ordering again N months later.
WITH activity AS (
    SELECT DISTINCT customer_id, date_trunc('month', purchased_at) AS month
    FROM delivered_orders
),
cohorts AS (
    SELECT customer_id, month, MIN(month) OVER (PARTITION BY customer_id) AS cohort
    FROM activity
),
counts AS (
    SELECT cohort, date_diff('month', cohort, month) AS months_later, COUNT(*) AS customers
    FROM cohorts
    GROUP BY 1, 2
),
sized AS (
    SELECT *, FIRST_VALUE(customers) OVER (PARTITION BY cohort ORDER BY months_later) AS cohort_size
    FROM counts
)
SELECT cohort::DATE AS cohort,
       MAX(cohort_size) AS customers,
       ROUND(100.0 * SUM(customers) FILTER (WHERE months_later = 1) / MAX(cohort_size), 2) AS month_1_pct,
       ROUND(100.0 * SUM(customers) FILTER (WHERE months_later = 2) / MAX(cohort_size), 2) AS month_2_pct,
       ROUND(100.0 * SUM(customers) FILTER (WHERE months_later = 3) / MAX(cohort_size), 2) AS month_3_pct
FROM sized
WHERE cohort >= '2017-01-01' AND cohort < '2018-06-01'   -- cohorts with 3 months to return
GROUP BY cohort
ORDER BY cohort;

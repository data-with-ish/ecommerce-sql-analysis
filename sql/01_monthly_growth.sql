-- How is revenue trending? LAG, moving-average window frame, running total.
WITH monthly AS (
    SELECT date_trunc('month', purchased_at)::DATE AS month,
           COUNT(*) AS orders,
           SUM(revenue) AS revenue
    FROM delivered_orders
    WHERE purchased_at >= '2017-01-01' AND purchased_at < '2018-09-01'  -- full months only
    GROUP BY 1
)
SELECT month,
       orders,
       ROUND(revenue, 0) AS revenue,
       ROUND(100 * (revenue / LAG(revenue) OVER (ORDER BY month) - 1), 1) AS mom_growth_pct,
       ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS avg_3m,
       ROUND(SUM(revenue) OVER (ORDER BY month), 0) AS running_total
FROM monthly
ORDER BY month;

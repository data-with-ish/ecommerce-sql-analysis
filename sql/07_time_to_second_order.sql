-- How long until a repeat customer orders again? ROW_NUMBER, LAG and quantiles.
WITH sequenced AS (
    SELECT customer_id,
           ROW_NUMBER() OVER w AS order_number,
           date_diff('day', LAG(purchased_at) OVER w, purchased_at) AS days_since_previous
    FROM delivered_orders
    WINDOW w AS (PARTITION BY customer_id ORDER BY purchased_at, order_id)
),
second AS (
    SELECT days_since_previous AS days FROM sequenced WHERE order_number = 2
)
SELECT COUNT(*) AS repeat_customers,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(DISTINCT customer_id) FROM delivered_orders), 2) AS repeat_rate_pct,
       quantile_cont(days, 0.25) AS p25_days,
       quantile_cont(days, 0.50) AS median_days,
       quantile_cont(days, 0.75) AS p75_days,
       COUNT(*) FILTER (WHERE days = 0) AS same_day_reorders
FROM second;

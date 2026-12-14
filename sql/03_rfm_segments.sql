-- Who are the valuable customers? Recency / spend quintiles with NTILE.
-- Frequency uses fixed bands: most customers buy once, so quintiles would be arbitrary.
WITH customer AS (
    SELECT customer_id,
           date_diff('day', MAX(purchased_at), (SELECT MAX(purchased_at) FROM delivered_orders)) AS recency_days,
           COUNT(*) AS orders,
           SUM(revenue) AS spend
    FROM delivered_orders
    GROUP BY customer_id
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS r,
           NTILE(5) OVER (ORDER BY spend, customer_id) AS m
    FROM customer
),
segmented AS (
    SELECT *,
           CASE
               WHEN orders > 1 AND r >= 4 THEN 'Loyal and recent'
               WHEN orders > 1            THEN 'Repeat, lapsing'
               WHEN m = 5 AND r >= 4      THEN 'Big recent spender'
               WHEN m = 5                 THEN 'Big spender, lapsing'
               WHEN r >= 4                THEN 'New or recent'
               ELSE 'One-time, lapsing'
           END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*) AS customers,
       ROUND(AVG(spend), 0) AS avg_spend,
       ROUND(100 * SUM(spend) / SUM(SUM(spend)) OVER (), 1) AS revenue_share_pct
FROM segmented
GROUP BY segment
ORDER BY revenue_share_pct DESC;

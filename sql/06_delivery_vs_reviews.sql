-- Does late delivery hurt reviews? CASE buckets and conditional aggregation.
WITH timing AS (
    SELECT review_score,
           date_diff('day', estimated_at::DATE, delivered_at::DATE) AS days_late
    FROM delivered_orders
    WHERE delivered_at IS NOT NULL AND review_score IS NOT NULL
),
bucketed AS (
    SELECT *,
           CASE WHEN days_late <= 0 THEN 1 WHEN days_late <= 3 THEN 2
                WHEN days_late <= 7 THEN 3 ELSE 4 END AS bucket_order
    FROM timing
)
SELECT CASE bucket_order WHEN 1 THEN 'On time or early' WHEN 2 THEN '1-3 days late'
            WHEN 3 THEN '4-7 days late' ELSE '8+ days late' END AS delivery,
       COUNT(*) AS orders,
       ROUND(AVG(review_score), 2) AS avg_review,
       ROUND(100.0 * COUNT(*) FILTER (WHERE review_score <= 2) / COUNT(*), 1) AS bad_review_pct
FROM bucketed
GROUP BY bucket_order
ORDER BY bucket_order;

-- One clean row per delivered order. Revenue = item prices, freight excluded.
CREATE OR REPLACE VIEW delivered_orders AS
WITH items AS (
    SELECT order_id, SUM(price) AS revenue, COUNT(*) AS items
    FROM order_items
    GROUP BY order_id
),
reviews AS (                      -- some orders have several reviews: keep the latest
    SELECT order_id, review_score
    FROM order_reviews
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id ORDER BY review_answer_timestamp DESC, review_id) = 1
)
SELECT o.order_id,
       c.customer_unique_id AS customer_id,   -- customer_id in the raw data is per order
       c.customer_state     AS state,
       o.order_purchase_timestamp      AS purchased_at,
       o.order_delivered_customer_date AS delivered_at,
       o.order_estimated_delivery_date AS estimated_at,
       i.revenue,
       i.items,
       r.review_score
FROM orders o
JOIN customers c USING (customer_id)
JOIN items i     USING (order_id)
LEFT JOIN reviews r USING (order_id)
WHERE o.order_status = 'delivered';

-- Top 3 sellers in each of the biggest states. DENSE_RANK with QUALIFY.
WITH sales AS (
    SELECT s.seller_state AS state, i.seller_id, SUM(i.price) AS revenue, COUNT(DISTINCT i.order_id) AS orders
    FROM order_items i
    JOIN delivered_orders d USING (order_id)
    JOIN sellers s USING (seller_id)
    GROUP BY 1, 2
),
big_states AS (
    SELECT state FROM sales GROUP BY state ORDER BY SUM(revenue) DESC LIMIT 5
)
SELECT state,
       DENSE_RANK() OVER (PARTITION BY state ORDER BY revenue DESC) AS rank,
       left(seller_id, 8) AS seller,
       orders,
       ROUND(revenue, 0) AS revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (PARTITION BY state), 1) AS share_of_state_pct
FROM sales
SEMI JOIN big_states USING (state)
QUALIFY rank <= 3
ORDER BY state, rank;

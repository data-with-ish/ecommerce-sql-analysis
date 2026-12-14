-- Which categories make most of the money? Running share (Pareto / ABC classes).
WITH category AS (
    SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
           SUM(i.price) AS revenue
    FROM order_items i
    JOIN delivered_orders d USING (order_id)
    JOIN products p USING (product_id)
    LEFT JOIN category_translation t USING (product_category_name)
    GROUP BY 1
),
ranked AS (
    SELECT category, revenue,
           RANK() OVER (ORDER BY revenue DESC) AS rank,
           100 * SUM(revenue) OVER (ORDER BY revenue DESC, category) / SUM(revenue) OVER () AS cumulative_pct
    FROM category
)
SELECT rank, category, ROUND(revenue, 0) AS revenue, ROUND(cumulative_pct, 1) AS cumulative_pct,
       CASE WHEN cumulative_pct <= 80 THEN 'A' WHEN cumulative_pct <= 95 THEN 'B' ELSE 'C' END AS class
FROM ranked
ORDER BY rank, category;

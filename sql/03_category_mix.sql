-- 03_category_mix.sql  GMV by category with share and running (Pareto) share.
WITH cat AS (
    SELECT COALESCE(t.product_category_name_english, 'unknown') AS category,
           COUNT(DISTINCT oi.order_id)  AS orders,
           ROUND(SUM(oi.price), 0)      AS gmv_brl,
           ROUND(AVG(oi.price), 2)      AS avg_item_price,
           ROUND(100.0 * SUM(oi.freight_value) / SUM(oi.price), 1) AS freight_pct
    FROM order_items oi
    JOIN order_facts f        ON f.order_id = oi.order_id
    LEFT JOIN products p      ON p.product_id = oi.product_id
    LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
    WHERE f.order_status NOT IN ('canceled','unavailable')
    GROUP BY 1
)
SELECT category, orders, gmv_brl, avg_item_price, freight_pct,
       ROUND(100.0 * gmv_brl / SUM(gmv_brl) OVER (), 1)                         AS gmv_share_pct,
       ROUND(100.0 * SUM(gmv_brl) OVER (ORDER BY gmv_brl DESC
                                        ROWS UNBOUNDED PRECEDING) / SUM(gmv_brl) OVER (), 1) AS cumulative_share_pct,
       RANK() OVER (ORDER BY gmv_brl DESC)                                      AS gmv_rank
FROM cat
ORDER BY gmv_brl DESC;

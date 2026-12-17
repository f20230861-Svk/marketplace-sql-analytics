-- 07_seller_concentration.sql  Split sellers into 10 equal groups by GMV (NTILE) and see how concentrated the marketplace is.
WITH seller_gmv AS (
    SELECT oi.seller_id,
           SUM(oi.price)               AS gmv,
           COUNT(DISTINCT oi.order_id) AS orders,
           AVG(f.review_score)         AS avg_review,
           AVG(f.is_late)              AS late_rate
    FROM order_items oi
    JOIN order_facts f ON f.order_id = oi.order_id
    WHERE f.order_status NOT IN ('canceled','unavailable')
    GROUP BY oi.seller_id
),
ranked AS (
    SELECT *, NTILE(10) OVER (ORDER BY gmv DESC) AS decile FROM seller_gmv
)
SELECT decile,
       COUNT(*)                                          AS sellers,
       ROUND(SUM(gmv), 0)                                AS gmv_brl,
       ROUND(100.0 * SUM(gmv) / SUM(SUM(gmv)) OVER (), 1) AS gmv_share_pct,
       ROUND(100.0 * SUM(SUM(gmv)) OVER (ORDER BY decile) / SUM(SUM(gmv)) OVER (), 1) AS cumulative_share_pct,
       ROUND(AVG(orders), 1)                             AS avg_orders_per_seller,
       ROUND(AVG(avg_review), 2)                         AS avg_review,
       ROUND(100.0 * AVG(late_rate), 1)                  AS avg_late_pct
FROM ranked
GROUP BY decile
ORDER BY decile;

-- 02_monthly_trend.sql  Monthly orders, GMV, AOV and month-on-month growth (LAG window function).
WITH m AS (
    SELECT purchase_month,
           COUNT(*)                           AS orders,
           ROUND(SUM(item_value), 0)          AS gmv_brl,
           ROUND(AVG(item_value), 2)          AS aov_brl,
           ROUND(100.0 * AVG(is_late), 1)     AS late_pct,
           ROUND(AVG(review_score), 2)        AS avg_review
    FROM order_facts
    WHERE order_status NOT IN ('canceled','unavailable')
    GROUP BY purchase_month
)
SELECT *,
       ROUND(100.0 * (gmv_brl - LAG(gmv_brl) OVER (ORDER BY purchase_month))
             / LAG(gmv_brl) OVER (ORDER BY purchase_month), 1) AS gmv_mom_pct
FROM m
ORDER BY purchase_month;

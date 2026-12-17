-- 01_kpi_overview.sql  Headline KPIs for the 20-month window.
SELECT COUNT(*)                                              AS orders,
       COUNT(DISTINCT customer_unique_id)                    AS customers,
       ROUND(SUM(CASE WHEN order_status NOT IN ('canceled','unavailable') THEN item_value END), 0) AS gmv_brl,
       ROUND(AVG(CASE WHEN order_status NOT IN ('canceled','unavailable') THEN item_value END), 2) AS aov_brl,
       ROUND(100.0 * SUM(order_status IN ('canceled','unavailable')) / COUNT(*), 2)               AS cancel_pct,
       ROUND(100.0 * AVG(is_late), 1)                        AS late_delivery_pct,
       ROUND(AVG(delivery_days), 1)                          AS avg_delivery_days,
       ROUND(AVG(review_score), 2)                           AS avg_review,
       ROUND(100.0 * SUM(freight_value) / SUM(item_value), 1) AS freight_pct_of_gmv
FROM order_facts;

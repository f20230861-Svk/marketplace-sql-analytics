-- 05_state_logistics.sql  Delivery speed, lateness and freight burden by customer state.
SELECT customer_state,
       COUNT(*)                                              AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)    AS order_share_pct,
       ROUND(AVG(delivery_days), 1)                          AS avg_delivery_days,
       ROUND(100.0 * AVG(is_late), 1)                        AS late_pct,
       ROUND(100.0 * SUM(freight_value) / SUM(item_value), 1) AS freight_pct_of_gmv,
       ROUND(AVG(review_score), 2)                           AS avg_review
FROM order_facts
WHERE order_status = 'delivered'
GROUP BY customer_state
HAVING COUNT(*) >= 300
ORDER BY orders DESC;

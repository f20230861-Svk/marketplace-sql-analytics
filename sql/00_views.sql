-- 00_views.sql
-- One row per order with everything the analysis needs.
-- Window: Jan 2017 – Aug 2018 (complete months only; 2016 and Sep–Oct 2018 are partial).
DROP VIEW IF EXISTS order_facts;
CREATE VIEW order_facts AS
WITH items AS (
    SELECT order_id,
           COUNT(*)            AS n_items,
           SUM(price)          AS item_value,      -- GMV (product value, excl. freight)
           SUM(freight_value)  AS freight_value,
           COUNT(DISTINCT seller_id) AS n_sellers
    FROM order_items
    GROUP BY order_id
),
rev AS (   -- a few orders have >1 review: keep the average
    SELECT order_id, AVG(review_score) AS review_score
    FROM reviews
    GROUP BY order_id
)
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state,
       o.order_status,
       DATE(o.order_purchase_timestamp)                         AS purchase_date,
       STRFTIME('%Y-%m', o.order_purchase_timestamp)            AS purchase_month,
       i.n_items, i.item_value, i.freight_value, i.n_sellers,
       r.review_score,
       JULIANDAY(o.order_delivered_customer_date)
         - JULIANDAY(o.order_purchase_timestamp)                AS delivery_days,
       CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
            WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date) THEN 1
            ELSE 0 END                                          AS is_late,
       JULIANDAY(DATE(o.order_delivered_customer_date))
         - JULIANDAY(DATE(o.order_estimated_delivery_date))     AS days_vs_estimate
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN items i ON i.order_id = o.order_id
LEFT JOIN rev   r ON r.order_id = o.order_id
WHERE o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

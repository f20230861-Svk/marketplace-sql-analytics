-- 06_repeat_and_cohorts.sql  Monthly acquisition cohorts: how many customers come back within 1, 3 and 6 months.
WITH cust_orders AS (
    SELECT customer_unique_id, purchase_date,
           MIN(purchase_date) OVER (PARTITION BY customer_unique_id) AS first_date
    FROM order_facts
    WHERE order_status NOT IN ('canceled','unavailable')
),
per_cust AS (
    SELECT customer_unique_id,
           STRFTIME('%Y-%m', first_date) AS cohort,
           MAX(CASE WHEN purchase_date > first_date AND JULIANDAY(purchase_date) - JULIANDAY(first_date) <= 30  THEN 1 ELSE 0 END) AS back_30d,
           MAX(CASE WHEN purchase_date > first_date AND JULIANDAY(purchase_date) - JULIANDAY(first_date) <= 90  THEN 1 ELSE 0 END) AS back_90d,
           MAX(CASE WHEN purchase_date > first_date AND JULIANDAY(purchase_date) - JULIANDAY(first_date) <= 180 THEN 1 ELSE 0 END) AS back_180d,
           MAX(CASE WHEN purchase_date > first_date THEN 1 ELSE 0 END) AS ever_back
    FROM cust_orders
    GROUP BY customer_unique_id
)
SELECT cohort,
       COUNT(*)                                  AS new_customers,
       ROUND(100.0 * AVG(back_30d), 2)           AS repeat_30d_pct,
       ROUND(100.0 * AVG(back_90d), 2)           AS repeat_90d_pct,
       CASE WHEN cohort <= '2018-02' THEN ROUND(100.0 * AVG(back_180d), 2) END AS repeat_180d_pct,  -- only cohorts with a full 180 days
       ROUND(100.0 * AVG(ever_back), 2)          AS repeat_ever_pct
FROM per_cust
GROUP BY cohort
ORDER BY cohort;

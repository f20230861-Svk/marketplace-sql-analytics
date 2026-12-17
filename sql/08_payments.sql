-- 08_payments.sql  How customers pay: method mix, and order value by number of instalments (EMI-style).
WITH pay AS (
    SELECT p.order_id,
           MAX(p.payment_installments) AS installments,
           -- main method = the one carrying the largest amount on the order
           (SELECT p2.payment_type FROM payments p2 WHERE p2.order_id = p.order_id
            ORDER BY p2.payment_value DESC LIMIT 1)       AS main_method,
           SUM(p.payment_value)        AS paid
    FROM payments p
    JOIN order_facts f ON f.order_id = p.order_id
    WHERE f.order_status NOT IN ('canceled','unavailable')
    GROUP BY p.order_id
)
SELECT main_method,
       CASE WHEN main_method <> 'credit_card' THEN 'n/a'
            WHEN installments <= 1 THEN '1 (full payment)'
            WHEN installments <= 3 THEN '2-3'
            WHEN installments <= 6 THEN '4-6'
            ELSE '7+' END                          AS installment_band,
       COUNT(*)                                    AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS order_share_pct,
       ROUND(AVG(paid), 2)                         AS avg_paid_brl
FROM pay
GROUP BY 1, 2
ORDER BY orders DESC;

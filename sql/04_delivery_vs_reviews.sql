-- 04_delivery_vs_reviews.sql  How lateness drives review scores (delivered orders with a review).
SELECT CASE WHEN days_vs_estimate <= -10 THEN '1. 10+ days early'
            WHEN days_vs_estimate <=  -1 THEN '2. 1-9 days early'
            WHEN days_vs_estimate  =   0 THEN '3. On the estimated day'
            WHEN days_vs_estimate <=   3 THEN '4. 1-3 days late'
            WHEN days_vs_estimate <=   7 THEN '5. 4-7 days late'
            ELSE                            '6. 8+ days late' END       AS delivery_bucket,
       COUNT(*)                                                         AS orders,
       ROUND(AVG(review_score), 2)                                      AS avg_review,
       ROUND(100.0 * SUM(review_score <= 2) / COUNT(*), 1)              AS pct_1_2_star,
       ROUND(100.0 * SUM(review_score  = 5) / COUNT(*), 1)              AS pct_5_star
FROM order_facts
WHERE order_status = 'delivered' AND days_vs_estimate IS NOT NULL AND review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;

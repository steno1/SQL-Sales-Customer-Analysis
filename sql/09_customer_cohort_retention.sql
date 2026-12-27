-- Cohort retention by first completed purchase month.
-- A customer is counted once per active month, even if multiple orders occur.
-- Later cohorts have less observation time, so compare matching cohort ages.
WITH completed_months AS (
 SELECT DISTINCT customer_id,substr(order_date,1,7) AS order_month
 FROM orders WHERE order_status='Completed' AND date(order_date) IS NOT NULL
), first_month AS (
 SELECT customer_id,MIN(order_month) AS cohort_month FROM completed_months GROUP BY customer_id
), activity AS (
 SELECT f.cohort_month,c.customer_id,
 (CAST(substr(c.order_month,1,4) AS INT)-CAST(substr(f.cohort_month,1,4) AS INT))*12+
 (CAST(substr(c.order_month,6,2) AS INT)-CAST(substr(f.cohort_month,6,2) AS INT)) AS months_since_first
 FROM completed_months c JOIN first_month f USING(customer_id)
), cohort_sizes AS (
 SELECT cohort_month,COUNT(*) AS cohort_customers FROM first_month GROUP BY cohort_month
)
SELECT a.cohort_month,s.cohort_customers,a.months_since_first,
 COUNT(DISTINCT a.customer_id) AS active_customers,
 ROUND(100.0*COUNT(DISTINCT a.customer_id)/NULLIF(s.cohort_customers,0),2) AS active_pct
FROM activity a JOIN cohort_sizes s USING(cohort_month)
WHERE a.months_since_first BETWEEN 0 AND 6
GROUP BY a.cohort_month,s.cohort_customers,a.months_since_first
ORDER BY a.cohort_month,a.months_since_first;

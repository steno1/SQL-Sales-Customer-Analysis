-- Customer-level purchase behaviour and repeat purchase rate.
WITH customer_orders AS (
 SELECT c.customer_id,c.customer_name,c.customer_segment,c.region,
 COUNT(o.order_id) AS completed_orders,
 MIN(o.order_date) AS first_order_date,MAX(o.order_date) AS last_order_date
 FROM customers c LEFT JOIN orders o ON c.customer_id=o.customer_id AND o.order_status='Completed'
 GROUP BY c.customer_id,c.customer_name,c.customer_segment,c.region
), customer_revenue AS (
 SELECT o.customer_id,SUM(i.quantity*i.unit_price*(1-i.discount_pct)) AS booked_revenue
 FROM orders o JOIN order_items i USING(order_id) WHERE o.order_status='Completed' GROUP BY o.customer_id
)
SELECT co.customer_id,co.customer_name,co.customer_segment,co.region,co.completed_orders,
 ROUND(COALESCE(cr.booked_revenue,0),2) AS booked_revenue_gbp,
 CASE WHEN co.completed_orders>=2 THEN 'Repeat' WHEN co.completed_orders=1 THEN 'One-time' ELSE 'No completed order' END AS customer_type,
 co.first_order_date,co.last_order_date
FROM customer_orders co LEFT JOIN customer_revenue cr USING(customer_id)
ORDER BY booked_revenue_gbp DESC;

WITH counts AS (
 SELECT c.customer_id,COUNT(o.order_id) AS n FROM customers c LEFT JOIN orders o
 ON c.customer_id=o.customer_id AND o.order_status='Completed' GROUP BY c.customer_id
)
SELECT COUNT(*) AS all_customers,
 SUM(CASE WHEN n>=1 THEN 1 ELSE 0 END) AS purchasing_customers,
 SUM(CASE WHEN n>=2 THEN 1 ELSE 0 END) AS repeat_customers,
 ROUND(100.0*SUM(CASE WHEN n>=2 THEN 1 ELSE 0 END)/NULLIF(SUM(CASE WHEN n>=1 THEN 1 ELSE 0 END),0),2) AS repeat_rate_among_purchasers_pct
FROM counts;

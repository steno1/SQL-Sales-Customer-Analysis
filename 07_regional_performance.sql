-- Revenue by customer region, with rank and share of revenue.
WITH region_sales AS (
 SELECT c.region,COUNT(DISTINCT o.order_id) AS completed_orders,
 SUM(i.quantity*i.unit_price*(1-i.discount_pct)) AS booked_revenue
 FROM orders o JOIN customers c USING(customer_id) JOIN order_items i USING(order_id)
 WHERE o.order_status='Completed' GROUP BY c.region
)
SELECT region,completed_orders,ROUND(booked_revenue,2) AS booked_revenue_gbp,
 ROUND(100.0*booked_revenue/SUM(booked_revenue) OVER(),2) AS revenue_share_pct,
 DENSE_RANK() OVER(ORDER BY booked_revenue DESC) AS revenue_rank
FROM region_sales ORDER BY revenue_rank;

-- Monthly revenue and month-over-month change, SQLite window functions.
WITH monthly AS (
 SELECT strftime('%Y-%m',o.order_date) AS month,
 COUNT(DISTINCT o.order_id) AS completed_orders,
 SUM(i.quantity*i.unit_price*(1-i.discount_pct)) AS booked_revenue
 FROM orders o JOIN order_items i USING(order_id)
 WHERE o.order_status='Completed'
 GROUP BY strftime('%Y-%m',o.order_date)
), lagged AS (
 SELECT month,completed_orders,booked_revenue,
 LAG(booked_revenue) OVER(ORDER BY month) AS previous_month_revenue
 FROM monthly
)
SELECT month,completed_orders,ROUND(booked_revenue,2) AS booked_revenue_gbp,
 ROUND(previous_month_revenue,2) AS previous_month_revenue_gbp,
 ROUND(100.0*(booked_revenue-previous_month_revenue)/NULLIF(previous_month_revenue,0),2) AS mom_growth_pct
FROM lagged ORDER BY month;

-- Completed orders only; line revenue after discounts, before returns.
WITH lines AS (
 SELECT o.order_id,o.order_date,o.customer_id,o.sales_channel,
        i.quantity, i.quantity*i.unit_price*(1-i.discount_pct) AS gross_sales_after_discount,
        i.quantity*p.unit_cost AS estimated_product_cost
 FROM orders o JOIN order_items i USING(order_id) JOIN products p USING(product_id)
 WHERE o.order_status='Completed'
)
SELECT COUNT(DISTINCT order_id) AS completed_orders, COUNT(DISTINCT customer_id) AS active_customers,
 ROUND(SUM(gross_sales_after_discount),2) AS booked_revenue_gbp,
 ROUND(SUM(gross_sales_after_discount-estimated_product_cost),2) AS estimated_gross_profit_before_returns_gbp,
 ROUND(100.0*SUM(gross_sales_after_discount-estimated_product_cost)/NULLIF(SUM(gross_sales_after_discount),0),2) AS estimated_gross_margin_pct,
 ROUND(SUM(gross_sales_after_discount)/NULLIF(COUNT(DISTINCT order_id),0),2) AS average_order_value_gbp
FROM lines;

-- Revenue by sales channel.
SELECT o.sales_channel, COUNT(DISTINCT o.order_id) AS completed_orders,
 ROUND(SUM(i.quantity*i.unit_price*(1-i.discount_pct)),2) AS booked_revenue_gbp
FROM orders o JOIN order_items i USING(order_id)
WHERE o.order_status='Completed'
GROUP BY o.sales_channel ORDER BY booked_revenue_gbp DESC;

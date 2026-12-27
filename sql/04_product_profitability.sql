-- Top products by estimated gross profit; cost is current product unit_cost.
SELECT p.product_id,p.product_name,p.category,
 SUM(i.quantity) AS units_sold,
 ROUND(SUM(i.quantity*i.unit_price*(1-i.discount_pct)),2) AS booked_revenue_gbp,
 ROUND(SUM(i.quantity*(i.unit_price*(1-i.discount_pct)-p.unit_cost)),2) AS estimated_gross_profit_gbp,
 ROUND(100.0*SUM(i.quantity*(i.unit_price*(1-i.discount_pct)-p.unit_cost)) /
 NULLIF(SUM(i.quantity*i.unit_price*(1-i.discount_pct)),0),2) AS estimated_gross_margin_pct
FROM orders o JOIN order_items i USING(order_id) JOIN products p USING(product_id)
WHERE o.order_status='Completed'
GROUP BY p.product_id,p.product_name,p.category
ORDER BY estimated_gross_profit_gbp DESC LIMIT 10;

-- Category contribution.
SELECT p.category,ROUND(SUM(i.quantity*i.unit_price*(1-i.discount_pct)),2) AS booked_revenue_gbp,
 ROUND(SUM(i.quantity*(i.unit_price*(1-i.discount_pct)-p.unit_cost)),2) AS estimated_gross_profit_gbp
FROM orders o JOIN order_items i USING(order_id) JOIN products p USING(product_id)
WHERE o.order_status='Completed' GROUP BY p.category ORDER BY booked_revenue_gbp DESC;

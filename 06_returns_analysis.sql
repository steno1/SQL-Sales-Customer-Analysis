-- Returned quantities and value at actual sale price (discounted).
-- Returns can occur after the order date; this is a lifetime snapshot, not monthly net sales.
WITH returned AS (
 SELECT order_item_id,SUM(return_quantity) AS returned_qty FROM returns GROUP BY order_item_id
)
SELECT p.category,
 SUM(i.quantity) AS sold_units,
 SUM(COALESCE(r.returned_qty,0)) AS returned_units,
 ROUND(100.0*SUM(COALESCE(r.returned_qty,0))/NULLIF(SUM(i.quantity),0),2) AS unit_return_rate_pct,
 ROUND(SUM(COALESCE(r.returned_qty,0)*i.unit_price*(1-i.discount_pct)),2) AS estimated_return_value_gbp
FROM orders o JOIN order_items i USING(order_id) JOIN products p USING(product_id)
LEFT JOIN returned r USING(order_item_id)
WHERE o.order_status='Completed'
GROUP BY p.category ORDER BY unit_return_rate_pct DESC;

-- Returns by reason, including missing reason.
SELECT COALESCE(NULLIF(TRIM(return_reason),''),'Not recorded') AS return_reason,
 COUNT(*) AS return_events,SUM(return_quantity) AS units_returned
FROM returns GROUP BY COALESCE(NULLIF(TRIM(return_reason),''),'Not recorded')
ORDER BY units_returned DESC;

-- Check for missing references and invalid transaction quantities.
SELECT 'orphan_order_customer' AS check_name,COUNT(*) AS flagged_rows FROM orders o LEFT JOIN customers c ON c.customer_id=o.customer_id WHERE c.customer_id IS NULL
UNION ALL SELECT 'orphan_item_order',COUNT(*) FROM order_items i LEFT JOIN orders o ON o.order_id=i.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'orphan_item_product',COUNT(*) FROM order_items i LEFT JOIN products p ON p.product_id=i.product_id WHERE p.product_id IS NULL
UNION ALL SELECT 'orphan_return_item',COUNT(*) FROM returns r LEFT JOIN order_items i ON i.order_item_id=r.order_item_id WHERE i.order_item_id IS NULL
UNION ALL SELECT 'nonpositive_item_quantity',COUNT(*) FROM order_items WHERE quantity<=0
UNION ALL SELECT 'discount_outside_0_to_1',COUNT(*) FROM order_items WHERE discount_pct<0 OR discount_pct>1 OR discount_pct IS NULL
UNION ALL SELECT 'negative_product_cost',COUNT(*) FROM products WHERE unit_cost<0
UNION ALL SELECT 'return_quantity_exceeds_sold',COUNT(*) FROM (SELECT i.order_item_id,i.quantity,COALESCE(SUM(r.return_quantity),0) AS returned FROM order_items i LEFT JOIN returns r USING(order_item_id) GROUP BY i.order_item_id HAVING returned>i.quantity);

-- Two independent grains for the headline revenue calculation.
WITH item_level AS (
 SELECT ROUND(SUM(i.quantity*i.unit_price*(1-i.discount_pct)),2) AS revenue
 FROM order_items i JOIN orders o USING(order_id) WHERE o.order_status='Completed'
), order_level AS (
 SELECT ROUND(SUM(order_revenue),2) AS revenue FROM (
 SELECT o.order_id,SUM(i.quantity*i.unit_price*(1-i.discount_pct)) AS order_revenue
 FROM orders o JOIN order_items i USING(order_id) WHERE o.order_status='Completed' GROUP BY o.order_id)
)
SELECT i.revenue AS item_level_revenue_gbp,o.revenue AS order_level_revenue_gbp,
 ROUND(i.revenue-o.revenue,2) AS reconciliation_difference_gbp FROM item_level i CROSS JOIN order_level o;

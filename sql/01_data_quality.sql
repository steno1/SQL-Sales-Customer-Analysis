-- Data validation; run each SELECT independently.
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'returns', COUNT(*) FROM returns;

-- Orphan records (expected zero).
SELECT 'orders_without_customer' AS issue, COUNT(*) AS records FROM orders o LEFT JOIN customers c ON o.customer_id=c.customer_id WHERE c.customer_id IS NULL
UNION ALL SELECT 'items_without_order',COUNT(*) FROM order_items i LEFT JOIN orders o ON i.order_id=o.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'items_without_product',COUNT(*) FROM order_items i LEFT JOIN products p ON i.product_id=p.product_id WHERE p.product_id IS NULL
UNION ALL SELECT 'returns_without_item',COUNT(*) FROM returns r LEFT JOIN order_items i ON r.order_item_id=i.order_item_id WHERE i.order_item_id IS NULL;

-- Invalid values, missing reasons, and date range.
SELECT SUM(CASE WHEN quantity<=0 OR unit_price<0 OR discount_pct<0 OR discount_pct>1 THEN 1 ELSE 0 END) AS invalid_order_items FROM order_items;
SELECT SUM(CASE WHEN return_quantity<=0 OR return_quantity>i.quantity THEN 1 ELSE 0 END) AS invalid_return_quantities,
       SUM(CASE WHEN NULLIF(TRIM(return_reason),'') IS NULL THEN 1 ELSE 0 END) AS missing_return_reasons
FROM returns r JOIN order_items i USING(order_item_id);
SELECT MIN(order_date) AS first_order_date,MAX(order_date) AS last_order_date FROM orders;
SELECT order_status,COUNT(*) AS orders FROM orders GROUP BY order_status;

-- RFM segmentation: reference date is one day after the latest completed order.
-- Scores are relative to this synthetic dataset, not universal customer thresholds.
WITH order_value AS (
 SELECT o.order_id,o.customer_id,o.order_date,
 SUM(i.quantity*i.unit_price*(1-i.discount_pct)) AS revenue
 FROM orders o JOIN order_items i ON i.order_id=o.order_id
 WHERE o.order_status='Completed'
 GROUP BY o.order_id,o.customer_id,o.order_date
), anchor AS (SELECT date(MAX(order_date),'+1 day') AS as_of_date FROM order_value),
customer_rfm AS (
 SELECT c.customer_id,c.customer_name,
 CAST(julianday(a.as_of_date)-julianday(MAX(v.order_date)) AS INTEGER) AS recency_days,
 COUNT(v.order_id) AS frequency_orders,ROUND(COALESCE(SUM(v.revenue),0),2) AS monetary_gbp
 FROM customers c CROSS JOIN anchor a LEFT JOIN order_value v ON v.customer_id=c.customer_id
 GROUP BY c.customer_id,c.customer_name,a.as_of_date
), ranked AS (
 SELECT *,
 NTILE(4) OVER(ORDER BY recency_days DESC) AS r_score,
 NTILE(4) OVER(ORDER BY frequency_orders ASC,customer_id) AS f_score,
 NTILE(4) OVER(ORDER BY monetary_gbp ASC,customer_id) AS m_score
 FROM customer_rfm WHERE frequency_orders>0
)
SELECT *,CASE
 WHEN r_score>=3 AND f_score>=3 AND m_score>=3 THEN 'High-value active'
 WHEN r_score<=2 AND (f_score>=3 OR m_score>=3) THEN 'High-value at risk'
 WHEN r_score>=3 AND f_score<=2 THEN 'Recent occasional'
 ELSE 'Other customers' END AS rfm_segment
FROM ranked ORDER BY monetary_gbp DESC;

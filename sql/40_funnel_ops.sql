-- Q10 Order lifecycle funnel
SELECT DATE_FORMAT(o.OrderDate, '%Y-%m-01') AS month,
       COUNT(*) AS placed,
       SUM(CASE WHEN o.ShippedDate IS NOT NULL THEN 1 ELSE 0 END) AS shipped,
       ROUND(100 * SUM(CASE WHEN o.ShippedDate IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 2) AS ship_conv_pct,
       ROUND(AVG(CASE WHEN o.ShippedDate IS NOT NULL THEN TIMESTAMPDIFF(DAY, DATE(o.OrderDate), DATE(o.ShippedDate)) END),2) AS avg_ship_lag_days
FROM orders o
GROUP BY month
ORDER BY month;

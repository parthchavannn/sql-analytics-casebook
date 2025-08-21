-- Q7 Churn rate by month
WITH months AS (
  SELECT DISTINCT DATE_FORMAT(OrderDate, '%Y-%m-01') AS month FROM orders
),
last_month_orders AS (
  SELECT DATE_FORMAT(OrderDate, '%Y-%m-01') AS month, CustomerID
  FROM orders GROUP BY 1,2
),
status AS (
  SELECT m.month, lmo.CustomerID,
         CASE WHEN EXISTS (
           SELECT 1 FROM orders o
           WHERE o.CustomerID = lmo.CustomerID
             AND DATE_FORMAT(o.OrderDate, '%Y-%m-01') =
                 DATE_FORMAT(DATE_ADD(m.month, INTERVAL 1 MONTH), '%Y-%m-01')
         ) THEN 0 ELSE 1 END AS churned_next_month
  FROM months m
  JOIN last_month_orders lmo ON lmo.month = m.month
)
SELECT month, ROUND(AVG(churned_next_month) * 100, 2) AS churn_rate_pct,
       COUNT(*) AS base_customers
FROM status
GROUP BY month
ORDER BY month;

-- Q8 RFM segmentation
WITH agg AS (
  SELECT c.CustomerID, MAX(o.OrderDate) AS last_order,
         COUNT(DISTINCT o.OrderID) AS frequency,
         SUM(od.UnitPrice*od.Quantity*(1-od.Discount)) AS monetary
  FROM customers c
  LEFT JOIN orders o ON o.CustomerID = c.CustomerID
  LEFT JOIN order_details od ON od.OrderID = o.OrderID
  GROUP BY c.CustomerID
),
rfm AS (
  SELECT a.*, TIMESTAMPDIFF(DAY, a.last_order, (SELECT MAX(OrderDate) FROM orders)) AS recency_days,
         NTILE(5) OVER (ORDER BY TIMESTAMPDIFF(DAY, a.last_order, (SELECT MAX(OrderDate) FROM orders)) ASC) AS r_score,
         NTILE(5) OVER (ORDER BY a.frequency DESC) AS f_score,
         NTILE(5) OVER (ORDER BY a.monetary DESC) AS m_score
  FROM agg a
)
SELECT *, CONCAT(r_score,f_score,m_score) AS rfm_cell
FROM rfm
ORDER BY r_score DESC, f_score DESC, m_score DESC;

-- Q9 CLV proxy
WITH horizon AS (
  SELECT DATE_SUB((SELECT MAX(OrderDate) FROM orders), INTERVAL 12 MONTH) AS start_dt
),
rev12 AS (
  SELECT o.CustomerID, SUM(od.UnitPrice*od.Quantity*(1-od.Discount)) AS revenue_12m
  FROM orders o
  JOIN order_details od ON od.OrderID = o.OrderID
  WHERE o.OrderDate >= (SELECT start_dt FROM horizon)
  GROUP BY o.CustomerID
)
SELECT c.CustomerID, c.CompanyName, ROUND(COALESCE(r.revenue_12m,0),2) AS revenue_12m
FROM customers c
LEFT JOIN rev12 r ON r.CustomerID = c.CustomerID
ORDER BY revenue_12m DESC;

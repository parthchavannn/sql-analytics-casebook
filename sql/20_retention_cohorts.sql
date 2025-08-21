-- Q5 Cohort retention
WITH orders_m AS (
  SELECT o.CustomerID, DATE_FORMAT(o.OrderDate, '%Y-%m-01') AS order_month
  FROM orders o
),
cohorts AS (
  SELECT fo.CustomerID, DATE_FORMAT(fo.first_order_date, '%Y-%m-01') AS cohort_month
  FROM vw_first_order fo
),
activity AS (
  SELECT c.cohort_month, o.order_month,
         TIMESTAMPDIFF(MONTH, c.cohort_month, o.order_month) AS month_num,
         COUNT(DISTINCT o.CustomerID) AS active_customers
  FROM cohorts c
  JOIN orders_m o USING (CustomerID)
  GROUP BY 1,2,3
)
SELECT cohort_month,
       SUM(CASE WHEN month_num = 0 THEN active_customers END) AS m0,
       SUM(CASE WHEN month_num = 1 THEN active_customers END) AS m1,
       SUM(CASE WHEN month_num = 3 THEN active_customers END) AS m3,
       SUM(CASE WHEN month_num = 6 THEN active_customers END) AS m6
FROM activity
GROUP BY cohort_month
ORDER BY cohort_month;

-- Q6 Rolling 90-day retention
WITH daily AS (SELECT DATE(OrderDate) AS dt FROM orders),
cal AS (SELECT DISTINCT dt FROM daily),
active AS (
  SELECT c.dt, COUNT(DISTINCT o.CustomerID) AS active_customers
  FROM cal c
  LEFT JOIN orders o
    ON o.OrderDate >= c.dt - INTERVAL 90 DAY
   AND o.OrderDate <  c.dt + INTERVAL 1 DAY
  GROUP BY c.dt
)
SELECT * FROM active ORDER BY dt;

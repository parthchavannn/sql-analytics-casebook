-- Q1 Monthly revenue trend
SELECT DATE_FORMAT(OrderDate, '%Y-%m-01') AS month,
       SUM(order_revenue) AS revenue,
       COUNT(*) AS orders,
       AVG(order_revenue) AS aov
FROM vw_orders
GROUP BY month
ORDER BY month;

-- Q2 Top customers by revenue
SELECT c.CustomerID, c.CompanyName,
       ROUND(SUM(v.order_revenue),2) AS revenue,
       COUNT(*) AS orders,
       ROUND(AVG(v.order_revenue),2) AS aov
FROM vw_orders v
JOIN customers c USING (CustomerID)
GROUP BY 1,2
ORDER BY revenue DESC
LIMIT 10;

-- Q3 Top products by revenue & units
SELECT p.ProductID, p.ProductName,
       ROUND(SUM(ol.line_revenue),2) AS revenue,
       SUM(ol.Quantity) AS units,
       COUNT(DISTINCT ol.OrderID) AS order_count
FROM vw_order_lines ol
JOIN products p USING (ProductID)
GROUP BY 1,2
ORDER BY revenue DESC, units DESC
LIMIT 20;

-- Q4 AOV by month & country
SELECT DATE_FORMAT(v.OrderDate, '%Y-%m-01') AS month, c.Country,
       COUNT(*) AS orders,
       ROUND(SUM(v.order_revenue),2) AS revenue,
       ROUND(AVG(v.order_revenue),2) AS aov
FROM vw_orders v
JOIN customers c USING (CustomerID)
GROUP BY month, c.Country
ORDER BY month, revenue DESC;

-- Setup Views
CREATE OR REPLACE VIEW vw_order_lines AS
SELECT od.OrderID, o.CustomerID, o.OrderDate, o.ShippedDate,
       od.ProductID, od.UnitPrice, od.Quantity, od.Discount,
       (od.UnitPrice * od.Quantity * (1 - od.Discount)) AS line_revenue
FROM order_details od
JOIN orders o USING (OrderID);

CREATE OR REPLACE VIEW vw_orders AS
SELECT o.OrderID, o.CustomerID, o.OrderDate, o.ShippedDate,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS order_revenue,
       COUNT(DISTINCT od.ProductID) AS distinct_products,
       SUM(od.Quantity) AS total_units
FROM orders o
JOIN order_details od USING (OrderID)
GROUP BY 1,2,3,4;

CREATE OR REPLACE VIEW vw_first_order AS
SELECT CustomerID, MIN(OrderDate) AS first_order_date,
       DATE_FORMAT(MIN(OrderDate), '%Y-%m-01') AS cohort_month
FROM orders
GROUP BY CustomerID;

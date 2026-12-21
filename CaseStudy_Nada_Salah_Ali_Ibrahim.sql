/* =====================================================================
   TechNovaDB: SQL Business Case Study (SOLVED)
   Student : Nada Salah Ali Ibrahim
   Database: TechNovaDB  (run 01_TechNovaDB_Setup.sql first)
   Topics  : 1 Subqueries | 2 JOINs | 3 CTEs | 4 Views | 5 Window Functions
             5 business questions per topic, 25 in total
   Net Sales = Quantity × UnitPrice × (1 - Discount)
   ===================================================================== */

USE TechNovaDB;
GO



/* =====================================================================
   TOPIC 1 | SUBQUERIES
   ---------------------------------------------------------------------
   A subquery is a query nested inside another SQL statement. It helps
   answer questions by comparing data against a calculated value or a
   set of results.

   Syntax
     SELECT columns
     FROM TableName
     WHERE column_name IN (
         SELECT column_name
         FROM AnotherTable
         WHERE condition
     );
   ===================================================================== */

-- Q1.1  Above-average product prices
-- Which products have a unit price higher than the average unit price of all products?
-- Display the product ID, product name, and unit price.
-- Use     : Products(ProductID, ProductName, UnitPrice)
-- Concept : Scalar subquery  inner SELECT returns ONE value used like a constant
--                            Syntax: WHERE col > (SELECT AVG(col) FROM t)
SELECT ProductID, ProductName, UnitPrice
FROM Products
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM Products)
ORDER BY UnitPrice DESC;
-- Expected: 9 rows

-- Q1.2  Customers with at least two orders
-- Which customers have placed two or more orders? Display their customer IDs, first
-- names, and last names. Use a subquery that groups orders by customer and filters
-- using HAVING COUNT(OrderID) >= 2.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(OrderID, CustomerID)
-- Concept : IN (subquery)      keep rows whose value is in the list the inner query returns
--                              Syntax: WHERE col IN (SELECT col FROM t2 ...)
--           GROUP BY + HAVING  group rows, then keep groups that meet an aggregate condition
--                              Syntax: GROUP BY col HAVING COUNT(col2) >= n
SELECT CustomerID, FirstName, LastName
FROM Customers
WHERE CustomerID IN (SELECT CustomerID
                     FROM Orders
                     GROUP BY CustomerID
                     HAVING COUNT(OrderID) >= 2);
-- Expected: 12 rows

-- Q1.3  Customers who never ordered
-- Which registered customers have never placed an order? Display their IDs, names, and
-- cities. Use NOT EXISTS to identify customers without matching records in Orders.
-- Use     : Customers(CustomerID, FirstName, LastName, City);  Orders(CustomerID)
-- Concept : NOT EXISTS  TRUE when the correlated inner query finds no matching row; NULL-safe
--                       Syntax: WHERE NOT EXISTS (SELECT 1 FROM t2 AS b WHERE b.key = a.key)
SELECT c.CustomerID, c.FirstName, c.LastName, c.City
FROM Customers AS c
WHERE NOT EXISTS (SELECT 1
                  FROM Orders AS o
                  WHERE o.CustomerID = c.CustomerID);
-- Expected: 4 rows

-- Q1.4  Products priced above their category average
-- Which products have a unit price higher than the average price of products in the
-- same category? Display the product name, category ID, and unit price.
-- Use     : Products(ProductName, CategoryID, UnitPrice)
-- Concept : Correlated subquery  inner query uses the outer row, so it is evaluated per outer row
--                                Syntax: WHERE a.col > (SELECT AVG(b.col) FROM t AS b WHERE b.grp = a.grp)
SELECT p.ProductName, p.CategoryID, p.UnitPrice
FROM Products AS p
WHERE p.UnitPrice > (SELECT AVG(p2.UnitPrice)
                     FROM Products AS p2
                     WHERE p2.CategoryID = p.CategoryID)
ORDER BY p.CategoryID, p.UnitPrice DESC;
-- Expected: 10 rows

-- Q1.5  Employees earning above the company average
-- Which employees have salaries higher than the average salary of all employees?
-- Display their names, departments, and salaries.
-- Use     : Employees(FirstName, LastName, Department, Salary)
-- Concept : Scalar subquery  inner SELECT returns ONE value used like a constant
--                            Syntax: WHERE col > (SELECT AVG(col) FROM t)
SELECT FirstName, LastName, Department, Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees)
ORDER BY Salary DESC;
-- Expected: 2 rows


/* =====================================================================
   TOPIC 2 | JOINS
   ---------------------------------------------------------------------
   A JOIN combines records from related tables using matching columns.
   The four basic JOIN types differ in how they handle unmatched rows.

   Syntax
     SELECT a.Column1, b.Column2
     FROM TableA AS a
     INNER JOIN TableB AS b
         ON a.KeyColumn = b.KeyColumn;
   ===================================================================== */

-- Q2.1  INNER JOIN: Customers with orders
-- Display customers who have placed orders, including their customer IDs, full names,
-- and order IDs. Exclude customers without orders.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(OrderID, CustomerID)
-- Concept : INNER JOIN  keeps only rows that match in BOTH tables
--                       Syntax: FROM a INNER JOIN b ON b.key = a.key
SELECT c.CustomerID,
       c.FirstName + N' ' + c.LastName AS FullName,
       o.OrderID
FROM Customers AS c
INNER JOIN Orders AS o
    ON o.CustomerID = c.CustomerID
ORDER BY c.CustomerID, o.OrderID;
-- Expected: 40 rows
-- Note: One row per ORDER: a customer with 5 orders appears 5 times.

-- Q2.2  LEFT JOIN: All customers
-- Display every customer and their order IDs, including customers who have never placed
-- an order. Show NULL for the order ID when no matching order exists.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(OrderID, CustomerID)
-- Concept : LEFT JOIN  keeps ALL rows of the left table; NULLs where the right side has no match
--                      Syntax: FROM a LEFT JOIN b ON b.key = a.key
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID
FROM Customers AS c
LEFT JOIN Orders AS o
    ON o.CustomerID = c.CustomerID
ORDER BY c.CustomerID, o.OrderID;
-- Expected: 44 rows
-- Note: 40 order rows + 4 customers with no orders (OrderID NULL) = 44 rows.

-- Q2.3  RIGHT JOIN: All orders
-- Display every order with its associated customer details, including any orders
-- without a matching customer record. Use RIGHT JOIN to preserve every row from the
-- Orders table.
-- Use     : Customers(CustomerID, FirstName, LastName, City);  Orders(OrderID,
--           CustomerID, OrderDate)
-- Concept : RIGHT JOIN  keeps ALL rows of the right table; NULLs where the left side has no match
--                       Syntax: FROM a RIGHT JOIN b ON b.key = a.key
SELECT o.OrderID, o.OrderDate, c.CustomerID, c.FirstName, c.LastName, c.City
FROM Customers AS c
RIGHT JOIN Orders AS o
    ON o.CustomerID = c.CustomerID
ORDER BY o.OrderID;
-- Expected: 40 rows
-- Note: Returns the same 40 rows as an INNER JOIN: the foreign key on Orders.CustomerID
-- means every order has a customer, so no customer columns come back NULL. Use it to
-- discuss why the result matches.

-- Q2.4  FULL OUTER JOIN: Compare customers and orders
-- Display all customers and all orders, including customers without orders and orders
-- without matching customer records. Identify unmatched records using the NULL values
-- in the corresponding table's columns.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(OrderID, CustomerID,
--           OrderDate)
-- Concept : FULL OUTER JOIN  keeps ALL rows of both tables; NULLs on whichever side has no match
--                            Syntax: FROM a FULL OUTER JOIN b ON b.key = a.key
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.OrderDate
FROM Customers AS c
FULL OUTER JOIN Orders AS o
    ON o.CustomerID = c.CustomerID
ORDER BY c.CustomerID, o.OrderID;

-- Unmatched records only
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID
FROM Customers AS c
FULL OUTER JOIN Orders AS o
    ON o.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL      -- order with no customer
   OR o.OrderID IS NULL;        -- customer with no order;
-- Expected: 44 rows | 4 rows
-- Note: First query 44 rows. Unmatched: 4 customers without orders (OrderID NULL) and
-- no orders without a customer (the foreign key prevents them).

-- Q2.5  Multi-table JOIN: Sales by product category
-- Calculate total net sales and total units sold for each product category by joining
-- Categories, Products, and OrderItems. Sort the results from highest to lowest net
-- sales.
-- Use     : Categories(CategoryID, CategoryName);  Products(ProductID, CategoryID);
--           OrderItems(ProductID, Quantity, UnitPrice, Discount)
-- Concept : Multi-table JOIN  chain joins table by table, each with its own ON condition
--                             Syntax: FROM a JOIN b ON ... JOIN c ON ...
SELECT cat.CategoryName,
       SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalNetSales,
       SUM(oi.Quantity) AS TotalUnitsSold
FROM Categories AS cat
INNER JOIN Products AS p
    ON p.CategoryID = cat.CategoryID
INNER JOIN OrderItems AS oi
    ON oi.ProductID = p.ProductID
GROUP BY cat.CategoryName
ORDER BY TotalNetSales DESC;
-- Expected: 6 rows
-- Note: Use oi.UnitPrice (price at the time of sale), not p.UnitPrice. Wearables has no
-- products, so it does not appear.


/* =====================================================================
   TOPIC 3 | COMMON TABLE EXPRESSIONS (CTES)
   ---------------------------------------------------------------------
   A CTE is a named result set defined with WITH. It helps break a
   complex query into smaller, easier-to-understand steps.

   Syntax
     WITH CTE_Name AS (
         SELECT
             column1,
             aggregate_function(column2) AS Result
         FROM TableName
         GROUP BY column1
     )
     SELECT *
     FROM CTE_Name;
   ===================================================================== */

-- Q3.1  High-value customers
-- Calculate total net sales for each customer, then display customers whose total net
-- sales exceed 10,000. Show the customer ID, full name, and total sales.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(OrderID, CustomerID);
--           OrderItems(OrderID, Quantity, UnitPrice, Discount)
-- Concept : CTE (WITH)  names a result set so the next step can query it like a table
--                       Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           INNER JOIN  keeps only rows that match in BOTH tables
--                       Syntax: FROM a INNER JOIN b ON b.key = a.key
WITH CustomerSales AS (
    SELECT o.CustomerID,
           SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
    FROM Orders AS o
    INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
    GROUP BY o.CustomerID
)
SELECT c.CustomerID,
       c.FirstName + N' ' + c.LastName AS FullName,
       cs.TotalSales
FROM CustomerSales AS cs
INNER JOIN Customers AS c
    ON c.CustomerID = cs.CustomerID
WHERE cs.TotalSales > 10000
ORDER BY cs.TotalSales DESC;
-- Expected: 15 rows
-- Note: 15 of the 16 ordering customers pass 10,000, so the filter removes only one
-- customer. A threshold such as 50,000 makes the result more meaningful.

-- Q3.2  Monthly sales analysis
-- Calculate total net sales for every month and year. Display the year, month, and
-- total sales, sorted chronologically.
-- Use     : Orders(OrderID, OrderDate);  OrderItems(OrderID, Quantity, UnitPrice,
--           Discount)
-- Concept : CTE (WITH)    names a result set so the next step can query it like a table
--                         Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           YEAR / MONTH  extract the year or month number from a date for grouping
--                         Syntax: GROUP BY YEAR(d), MONTH(d)
WITH MonthlySales AS (
    SELECT YEAR(o.OrderDate)  AS SalesYear,
           MONTH(o.OrderDate) AS SalesMonth,
           SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
    FROM Orders AS o
    INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
)
SELECT SalesYear, SalesMonth, TotalSales
FROM MonthlySales
ORDER BY SalesYear, SalesMonth;
-- Expected: 18 rows

-- Q3.3  Unsold products
-- Identify products that have never appeared in any order item. Display the product ID,
-- product name, and stock quantity. Use a CTE to identify sold products before finding
-- the unsold ones.
-- Use     : Products(ProductID, ProductName, StockQty);  OrderItems(ProductID)
-- Concept : CTE (WITH)  names a result set so the next step can query it like a table
--                       Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           LEFT JOIN   keeps ALL rows of the left table; NULLs where the right side has no match
--                       Syntax: FROM a LEFT JOIN b ON b.key = a.key
WITH SoldProducts AS (
    SELECT DISTINCT ProductID
    FROM OrderItems
)
SELECT p.ProductID, p.ProductName, p.StockQty
FROM Products AS p
LEFT JOIN SoldProducts AS sp
    ON sp.ProductID = p.ProductID
WHERE sp.ProductID IS NULL;
-- Expected: 4 rows
-- Note: LEFT JOIN + IS NULL is the "anti-join" pattern; NOT EXISTS against the CTE
-- gives the same rows.

-- Q3.4  Customer sales contribution
-- Calculate each customer's total net sales and determine what percentage of the
-- company's overall net sales they contribute. Display the customer ID, total sales,
-- and contribution percentage.
-- Use     : Orders(OrderID, CustomerID);  OrderItems(OrderID, Quantity, UnitPrice,
--           Discount)
-- Concept : CTE (WITH)       names a result set so the next step can query it like a table
--                            Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           Scalar subquery  inner SELECT returns ONE value used like a constant
--                            Syntax: WHERE col > (SELECT AVG(col) FROM t)
WITH CustomerSales AS (
    SELECT o.CustomerID,
           SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
    FROM Orders AS o
    INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
    GROUP BY o.CustomerID
)
SELECT CustomerID,
       TotalSales,
       CAST(TotalSales * 100.0 / (SELECT SUM(TotalSales) FROM CustomerSales)
            AS DECIMAL(5, 2)) AS ContributionPct
FROM CustomerSales
ORDER BY ContributionPct DESC;
-- Expected: 16 rows
-- Note: The percentages add up to 100 because every order belongs to a customer.

-- Q3.5  Employees earning above their department average
-- Calculate the average salary for each department, then identify employees whose
-- salaries exceed their own department's average. Display employee names, departments,
-- individual salaries, and department averages.
-- Use     : Employees(FirstName, LastName, Department, Salary)
-- Concept : CTE (WITH)  names a result set so the next step can query it like a table
--                       Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           INNER JOIN  keeps only rows that match in BOTH tables
--                       Syntax: FROM a INNER JOIN b ON b.key = a.key
WITH DeptAvg AS (
    SELECT Department, AVG(Salary) AS DeptAvgSalary
    FROM Employees
    GROUP BY Department
)
SELECT e.FirstName, e.LastName, e.Department, e.Salary, d.DeptAvgSalary
FROM Employees AS e
INNER JOIN DeptAvg AS d
    ON d.Department = e.Department
WHERE e.Salary > d.DeptAvgSalary;
-- Expected: 2 rows
-- Note: Management has one person, who equals (not exceeds) the average, so only 2
-- employees qualify.


/* =====================================================================
   TOPIC 4 | VIEWS
   ---------------------------------------------------------------------
   A View is a saved SQL query definition that can be queried like a
   table. It is useful for standardizing calculations and simplifying
   recurring reports.

   Syntax
     CREATE VIEW dbo.ViewName AS
     SELECT
         column1,
         column2
     FROM TableName;

     -- To use a View:
     SELECT *
     FROM dbo.ViewName;
   ===================================================================== */

-- Q4.1  Sales details View
-- Create a View named vw_SalesDetails that combines orders, customers, order items,
-- products, and categories. Include order ID, order date, customer name, product name,
-- category name, quantity, unit price, discount, and net sales. Then retrieve all
-- records from the View.
-- Use     : Categories(CategoryID, CategoryName);  Products(ProductID, ProductName,
--           CategoryID);  Customers(CustomerID, FirstName, LastName);  Orders(OrderID,
--           CustomerID, OrderDate);  OrderItems(OrderID, ProductID, Quantity,
--           UnitPrice, Discount)
-- Concept : CREATE VIEW       saves a SELECT as a named virtual table; must be the only statement in its batch
--                             Syntax: CREATE OR ALTER VIEW dbo.vw_Name AS SELECT ...;   -- then GO
--           Multi-table JOIN  chain joins table by table, each with its own ON condition
--                             Syntax: FROM a JOIN b ON ... JOIN c ON ...
--           Query a View      select from the view like a table; filter and sort OUTSIDE the view
--                             Syntax: SELECT * FROM dbo.vw_Name WHERE ... ORDER BY ...
GO   -- CREATE VIEW must start its own batch
CREATE OR ALTER VIEW dbo.vw_SalesDetails AS
SELECT o.OrderID,
       o.OrderDate,
       c.FirstName + N' ' + c.LastName AS CustomerName,
       p.ProductName,
       cat.CategoryName,
       oi.Quantity,
       oi.UnitPrice,
       oi.Discount,
       oi.Quantity * oi.UnitPrice * (1 - oi.Discount) AS NetSales
FROM Orders AS o
INNER JOIN Customers  AS c   ON c.CustomerID   = o.CustomerID
INNER JOIN OrderItems AS oi  ON oi.OrderID     = o.OrderID
INNER JOIN Products   AS p   ON p.ProductID    = oi.ProductID
INNER JOIN Categories AS cat ON cat.CategoryID = p.CategoryID;
GO

SELECT *
FROM dbo.vw_SalesDetails;
-- Expected: 73 rows
-- Note: CREATE OR ALTER (SQL Server 2016 SP1+) lets the script be re-run. The view
-- stays in the database. One row per order line (73).
GO

-- Q4.2  Customer sales summary View
-- Create a View named vw_CustomerSales that shows every customer, their number of
-- orders, and their total net sales, including customers with no orders. Then retrieve
-- customers who have placed at least two orders, sorted by total sales in descending
-- order.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(OrderID, CustomerID);
--           OrderItems(OrderID, Quantity, UnitPrice, Discount)
-- Concept : CREATE VIEW      saves a SELECT as a named virtual table; must be the only statement in its batch
--                            Syntax: CREATE OR ALTER VIEW dbo.vw_Name AS SELECT ...;   -- then GO
--           LEFT JOIN        keeps ALL rows of the left table; NULLs where the right side has no match
--                            Syntax: FROM a LEFT JOIN b ON b.key = a.key
--           COUNT(DISTINCT)  counts unique values; needed when joins repeat a row per line
--                            Syntax: COUNT(DISTINCT o.OrderID)
--           Query a View     select from the view like a table; filter and sort OUTSIDE the view
--                            Syntax: SELECT * FROM dbo.vw_Name WHERE ... ORDER BY ...
GO   -- CREATE VIEW must start its own batch
CREATE OR ALTER VIEW dbo.vw_CustomerSales AS
SELECT c.CustomerID,
       c.FirstName + N' ' + c.LastName AS CustomerName,
       COUNT(DISTINCT o.OrderID) AS OrderCount,
       ISNULL(SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)), 0) AS TotalSales
FROM Customers AS c
LEFT JOIN Orders     AS o  ON o.CustomerID = c.CustomerID
LEFT JOIN OrderItems AS oi ON oi.OrderID   = o.OrderID
GROUP BY c.CustomerID, c.FirstName, c.LastName;
GO

SELECT *
FROM dbo.vw_CustomerSales
WHERE OrderCount >= 2
ORDER BY TotalSales DESC;
-- Expected: 12 rows
-- Note: CREATE OR ALTER (SQL Server 2016 SP1+) lets the script be re-run. The view
-- stays in the database. COUNT(DISTINCT o.OrderID) is essential: after joining
-- OrderItems there is one row per LINE, so COUNT(o.OrderID) would count lines. ORDER BY
-- goes in the query, not in the view.
GO

-- Q4.3  Category performance View
-- Create a View named vw_CategorySales that displays each category's total net sales
-- and units sold. Then retrieve the categories ranked from highest to lowest sales.
-- Use     : Categories(CategoryID, CategoryName);  Products(ProductID, CategoryID);
--           OrderItems(ProductID, Quantity, UnitPrice, Discount)
-- Concept : CREATE VIEW   saves a SELECT as a named virtual table; must be the only statement in its batch
--                         Syntax: CREATE OR ALTER VIEW dbo.vw_Name AS SELECT ...;   -- then GO
--           LEFT JOIN     keeps ALL rows of the left table; NULLs where the right side has no match
--                         Syntax: FROM a LEFT JOIN b ON b.key = a.key
--           Query a View  select from the view like a table; filter and sort OUTSIDE the view
--                         Syntax: SELECT * FROM dbo.vw_Name WHERE ... ORDER BY ...
GO   -- CREATE VIEW must start its own batch
CREATE OR ALTER VIEW dbo.vw_CategorySales AS
SELECT cat.CategoryID,
       cat.CategoryName,
       ISNULL(SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)), 0) AS TotalNetSales,
       ISNULL(SUM(oi.Quantity), 0) AS UnitsSold
FROM Categories AS cat
LEFT JOIN Products   AS p  ON p.CategoryID = cat.CategoryID
LEFT JOIN OrderItems AS oi ON oi.ProductID = p.ProductID
GROUP BY cat.CategoryID, cat.CategoryName;
GO

SELECT *
FROM dbo.vw_CategorySales
ORDER BY TotalNetSales DESC;
-- Expected: 7 rows
-- Note: CREATE OR ALTER (SQL Server 2016 SP1+) lets the script be re-run. The view
-- stays in the database. LEFT JOINs keep every category (Wearables shows 0); with INNER
-- JOINs it would disappear.
GO

-- Q4.4  Employee performance View
-- Create a View named vw_EmployeePerformance that shows each employee's ID, full name,
-- department, number of orders handled, and total net sales. Include employees with
-- zero orders. Then retrieve employees who have handled at least two orders.
-- Use     : Employees(EmployeeID, FirstName, LastName, Department);  Orders(OrderID,
--           EmployeeID);  OrderItems(OrderID, Quantity, UnitPrice, Discount)
-- Concept : CREATE VIEW      saves a SELECT as a named virtual table; must be the only statement in its batch
--                            Syntax: CREATE OR ALTER VIEW dbo.vw_Name AS SELECT ...;   -- then GO
--           LEFT JOIN        keeps ALL rows of the left table; NULLs where the right side has no match
--                            Syntax: FROM a LEFT JOIN b ON b.key = a.key
--           COUNT(DISTINCT)  counts unique values; needed when joins repeat a row per line
--                            Syntax: COUNT(DISTINCT o.OrderID)
--           Query a View     select from the view like a table; filter and sort OUTSIDE the view
--                            Syntax: SELECT * FROM dbo.vw_Name WHERE ... ORDER BY ...
GO   -- CREATE VIEW must start its own batch
CREATE OR ALTER VIEW dbo.vw_EmployeePerformance AS
SELECT e.EmployeeID,
       e.FirstName + N' ' + e.LastName AS FullName,
       e.Department,
       COUNT(DISTINCT o.OrderID) AS OrdersHandled,
       ISNULL(SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)), 0) AS TotalNetSales
FROM Employees AS e
LEFT JOIN Orders     AS o  ON o.EmployeeID = e.EmployeeID
LEFT JOIN OrderItems AS oi ON oi.OrderID   = o.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName, e.Department;
GO

SELECT *
FROM dbo.vw_EmployeePerformance
WHERE OrdersHandled >= 2
ORDER BY TotalNetSales DESC;
-- Expected: 4 rows
-- Note: CREATE OR ALTER (SQL Server 2016 SP1+) lets the script be re-run. The view
-- stays in the database. Online orders have no employee, so their sales are not
-- credited to anyone here.
GO

-- Q4.5  Monthly sales View
-- Create a View named vw_MonthlySales that contains the year, month, and total net
-- sales for each month with recorded sales. Then query the View to display monthly
-- sales in chronological order.
-- Use     : Orders(OrderID, OrderDate);  OrderItems(OrderID, Quantity, UnitPrice,
--           Discount)
-- Concept : CREATE VIEW   saves a SELECT as a named virtual table; must be the only statement in its batch
--                         Syntax: CREATE OR ALTER VIEW dbo.vw_Name AS SELECT ...;   -- then GO
--           YEAR / MONTH  extract the year or month number from a date for grouping
--                         Syntax: GROUP BY YEAR(d), MONTH(d)
--           Query a View  select from the view like a table; filter and sort OUTSIDE the view
--                         Syntax: SELECT * FROM dbo.vw_Name WHERE ... ORDER BY ...
GO   -- CREATE VIEW must start its own batch
CREATE OR ALTER VIEW dbo.vw_MonthlySales AS
SELECT YEAR(o.OrderDate)  AS SalesYear,
       MONTH(o.OrderDate) AS SalesMonth,
       SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
FROM Orders AS o
INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate);
GO

SELECT SalesYear, SalesMonth, TotalSales
FROM dbo.vw_MonthlySales
ORDER BY SalesYear, SalesMonth;
-- Expected: 18 rows
-- Note: CREATE OR ALTER (SQL Server 2016 SP1+) lets the script be re-run. The view
-- stays in the database. The view cannot contain ORDER BY: sort when you query it.
GO


/* =====================================================================
   TOPIC 5 | WINDOW FUNCTIONS
   ---------------------------------------------------------------------
   Window functions perform calculations across related rows without
   collapsing the individual rows into a single row per group.

   Syntax
     SELECT
         column1,
         window_function() OVER (
             PARTITION BY group_column
             ORDER BY sort_column
         ) AS Result
     FROM TableName;
   ===================================================================== */

-- Q5.1  Customer sales ranking
-- Calculate each customer's total net sales and rank customers from highest to lowest
-- sales. Display the customer ID, total sales, and sales rank. Use RANK().
-- Use     : Orders(OrderID, CustomerID);  OrderItems(OrderID, Quantity, UnitPrice,
--           Discount)
-- Concept : CTE (WITH)  names a result set so the next step can query it like a table
--                       Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           RANK()      rank with gaps after ties (1, 2, 2, 4)
--                       Syntax: RANK() OVER (ORDER BY col DESC)
WITH CustomerSales AS (
    SELECT o.CustomerID,
           SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
    FROM Orders AS o
    INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
    GROUP BY o.CustomerID
)
SELECT CustomerID,
       TotalSales,
       RANK() OVER (ORDER BY TotalSales DESC) AS SalesRank
FROM CustomerSales
ORDER BY SalesRank;
-- Expected: 16 rows

-- Q5.2  Top-priced products per category
-- Rank products by unit price within each category and return the top three price ranks
-- per category. Display the product name, category ID, unit price, and rank. Use
-- DENSE_RANK().
-- Use     : Products(ProductName, CategoryID, UnitPrice)
-- Concept : DENSE_RANK()  rank without gaps after ties (1, 2, 2, 3)
--                         Syntax: DENSE_RANK() OVER (PARTITION BY grp ORDER BY col DESC)
--           CTE (WITH)    names a result set so the next step can query it like a table
--                         Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
WITH RankedProducts AS (
    SELECT ProductName, CategoryID, UnitPrice,
           DENSE_RANK() OVER (PARTITION BY CategoryID
                              ORDER BY UnitPrice DESC) AS PriceRank
    FROM Products
)
SELECT ProductName, CategoryID, UnitPrice, PriceRank
FROM RankedProducts
WHERE PriceRank <= 3
ORDER BY CategoryID, PriceRank;
-- Expected: 17 rows
-- Note: A window function cannot be used in WHERE directly: compute it in a CTE, then
-- filter.

-- Q5.3  Cumulative monthly sales
-- Calculate total net sales per month and year, then calculate cumulative sales from
-- the beginning of each year through each month. Display monthly sales and cumulative
-- sales.
-- Use     : Orders(OrderID, OrderDate);  OrderItems(OrderID, Quantity, UnitPrice,
--           Discount)
-- Concept : CTE (WITH)                  names a result set so the next step can query it like a table
--                                       Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           SUM() OVER (running total)  cumulative total in order, restarting per partition
--                                       Syntax: SUM(x) OVER (PARTITION BY grp ORDER BY o ROWS UNBOUNDED PRECEDING)
WITH MonthlySales AS (
    SELECT YEAR(o.OrderDate)  AS SalesYear,
           MONTH(o.OrderDate) AS SalesMonth,
           SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
    FROM Orders AS o
    INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
)
SELECT SalesYear, SalesMonth, TotalSales,
       SUM(TotalSales) OVER (PARTITION BY SalesYear
                             ORDER BY SalesMonth
                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS CumulativeSales
FROM MonthlySales
ORDER BY SalesYear, SalesMonth;
-- Expected: 18 rows
-- Note: PARTITION BY SalesYear restarts the running total each January.

-- Q5.4  Month-over-month sales comparison
-- Calculate monthly net sales and compare each month with the previous month. Display
-- the current month's sales, previous month's sales, and the difference between them.
-- Use LAG().
-- Use     : Orders(OrderID, OrderDate);  OrderItems(OrderID, Quantity, UnitPrice,
--           Discount)
-- Concept : CTE (WITH)  names a result set so the next step can query it like a table
--                       Syntax: WITH name AS (SELECT ...) SELECT ... FROM name
--           LAG()       value from the previous row in the window order
--                       Syntax: LAG(x) OVER (ORDER BY o)
WITH MonthlySales AS (
    SELECT YEAR(o.OrderDate)  AS SalesYear,
           MONTH(o.OrderDate) AS SalesMonth,
           SUM(oi.Quantity * oi.UnitPrice * (1 - oi.Discount)) AS TotalSales
    FROM Orders AS o
    INNER JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
)
SELECT SalesYear, SalesMonth,
       TotalSales AS CurrentMonthSales,
       LAG(TotalSales) OVER (ORDER BY SalesYear, SalesMonth) AS PreviousMonthSales,
       TotalSales - LAG(TotalSales) OVER (ORDER BY SalesYear, SalesMonth) AS Difference
FROM MonthlySales
ORDER BY SalesYear, SalesMonth;
-- Expected: 18 rows
-- Note: The first month has no previous month, so PreviousMonthSales and Difference are
-- NULL. Every month from Jan 2025 to Jun 2026 has sales, so "previous row" is always
-- the previous calendar month here.

-- Q5.5  Employee salary comparison
-- Display every employee's name, department, and salary alongside the average salary of
-- their department and the difference between the employee's salary and that average.
-- Use AVG() OVER (PARTITION BY Department).
-- Use     : Employees(FirstName, LastName, Department, Salary)
-- Concept : AVG() OVER (PARTITION BY)  group average shown on every row without collapsing rows
--                                      Syntax: AVG(x) OVER (PARTITION BY grp)
SELECT FirstName, LastName, Department, Salary,
       AVG(Salary) OVER (PARTITION BY Department) AS DeptAvgSalary,
       Salary - AVG(Salary) OVER (PARTITION BY Department) AS DiffFromDeptAvg
FROM Employees
ORDER BY Department, Salary DESC;
-- Expected: 8 rows
-- Note: Compare with CTE Q5: same department average, but every employee row is kept.

-- End of instructor script.

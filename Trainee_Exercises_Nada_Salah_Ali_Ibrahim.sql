/* =====================================================================
   TechNovaDB: Trainee Exercises (SOLVED)
   Student : Nada Salah Ali Ibrahim
   Database: TechNovaDB  (run 01_TechNovaDB_Setup.sql first)
   ===================================================================== */

USE TechNovaDB;
GO


-- Exercise 1
-- The finance team needs a price list showing each product name, brand and unit price.
-- Return the columns: ProductName, Brand, UnitPrice.
SELECT ProductName, Brand, UnitPrice
FROM Products;
-- Expected: 24 rows

-- Exercise 2
-- Show each product's name and its stock value in thousands of EGP (StockQty x
-- UnitPrice / 1000). Return the columns: ProductName, Stock Value (K EGP).
SELECT ProductName,
       StockQty * UnitPrice / 1000 AS [Stock Value (K EGP)]
FROM Products;
-- Expected: 24 rows

-- Exercise 3
-- HR wants each employee's name and daily rate, assuming 22 working days a month
-- (Salary / 22). Return the columns: FirstName, LastName, DailyRate.
SELECT FirstName, LastName,
       Salary / 22 AS DailyRate
FROM Employees;
-- Expected: 8 rows

-- Exercise 4
-- Which brands do we sell in each category? Show each category and brand pair once.
-- Return the columns: CategoryID, Brand.
SELECT DISTINCT CategoryID, Brand
FROM Products;
-- Expected: 17 rows

-- Exercise 5
-- Create a customer directory with one column in the format 'FirstName LastName -
-- Segment'. Return the columns: CustomerDirectory.
SELECT FirstName + N' ' + LastName + N' - ' + Segment AS CustomerDirectory
FROM Customers;
-- Expected: 20 rows

-- Exercise 6
-- Which audio products (CategoryID 5) are still being sold? Return the columns:
-- ProductName, UnitPrice.
SELECT ProductName, UnitPrice
FROM Products
WHERE CategoryID = 5
  AND Discontinued = 0;
-- Expected: 2 rows

-- Exercise 7
-- Which orders were placed in December 2025? Return the columns: OrderID, OrderDate,
-- Status.
SELECT OrderID, OrderDate, Status
FROM Orders
WHERE OrderDate BETWEEN '2025-12-01' AND '2025-12-31';
-- Expected: 3 rows

-- Exercise 8
-- Which customers joined during 2025? Return the columns: FirstName, LastName,
-- JoinDate.
SELECT FirstName, LastName, JoinDate
FROM Customers
WHERE JoinDate BETWEEN '2025-01-01' AND '2025-12-31';
-- Expected: 6 rows

-- Exercise 9
-- Which smartphones or tablets cost more than 15,000 EGP? Return the columns:
-- ProductName, CategoryID, UnitPrice.
SELECT ProductName, CategoryID, UnitPrice
FROM Products
WHERE CategoryID IN (2, 3)
  AND UnitPrice > 15000;
-- Expected: 4 rows

-- Exercise 10
-- Find all products whose name contains the word 'Phone'. Return the columns:
-- ProductName.
SELECT ProductName
FROM Products
WHERE ProductName LIKE N'%Phone%';
-- Expected: 4 rows

-- Exercise 11
-- Which customers have a first name starting with 'M' or 'S'? Return the columns:
-- FirstName, LastName.
SELECT FirstName, LastName
FROM Customers
WHERE FirstName LIKE N'M%'
   OR FirstName LIKE N'S%';
-- Expected: 5 rows

-- Exercise 12
-- Which customers have no city recorded? Return the columns: CustomerID, FirstName,
-- LastName.
SELECT CustomerID, FirstName, LastName
FROM Customers
WHERE City IS NULL;
-- Expected: 1 row

-- Exercise 13
-- Which Store orders are still open (neither Delivered nor Cancelled)? Return the
-- columns: OrderID, Status, EmployeeID.
SELECT OrderID, Status, EmployeeID
FROM Orders
WHERE Channel = N'Store'
  AND Status NOT IN (N'Delivered', N'Cancelled');
-- Expected: 7 rows

-- Exercise 14
-- Which products launched before 2023 are still being sold? Return the columns:
-- ProductName, LaunchDate.
SELECT ProductName, LaunchDate
FROM Products
WHERE LaunchDate < '2023-01-01'
  AND Discontinued = 0;
-- Expected: 2 rows

-- Exercise 15
-- Who are our 5 highest-paid employees? Highest first. Return the columns: FirstName,
-- LastName, Salary.
SELECT TOP (5) FirstName, LastName, Salary
FROM Employees
ORDER BY Salary DESC;
-- Expected: 5 rows

-- Exercise 16
-- How many orders came through each channel? Return the columns: Channel, Orders.
SELECT Channel, COUNT(*) AS Orders
FROM Orders
GROUP BY Channel;
-- Expected: 2 rows

-- Exercise 17
-- What is the total stock value (StockQty x UnitPrice) of each category? Highest first.
-- Return the columns: CategoryID, StockValue.
SELECT CategoryID, SUM(StockQty * UnitPrice) AS StockValue
FROM Products
GROUP BY CategoryID
ORDER BY StockValue DESC;
-- Expected: 6 rows

-- Exercise 18
-- For each brand, how many products do we have and what is the most expensive price?
-- Return the columns: Brand, Products, TopPrice.
SELECT Brand, COUNT(*) AS Products, MAX(UnitPrice) AS TopPrice
FROM Products
GROUP BY Brand;
-- Expected: 4 rows

-- Exercise 19
-- How many Business and how many Consumer customers do we have in each city? Return the
-- columns: City, Segment, Customers.
SELECT City, Segment, COUNT(*) AS Customers
FROM Customers
GROUP BY City, Segment
ORDER BY City, Segment;
-- Expected: 8 rows

-- Exercise 20
-- Which products appear in 4 or more order lines? Return the columns: ProductID,
-- OrderLines.
SELECT ProductID, COUNT(*) AS OrderLines
FROM OrderItems
GROUP BY ProductID
HAVING COUNT(*) >= 4
ORDER BY OrderLines DESC;
-- Expected: 9 rows

-- Exercise 21
-- Which order statuses have more than 5 orders? Return the columns: Status, Orders.
SELECT Status, COUNT(*) AS Orders
FROM Orders
GROUP BY Status
HAVING COUNT(*) > 5;
-- Expected: 2 rows

-- Exercise 22
-- In which months of 2025 did we receive 3 or more orders? Return the columns:
-- OrderMonth, Orders.
SELECT MONTH(OrderDate) AS OrderMonth, COUNT(*) AS Orders
FROM Orders
WHERE OrderDate BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY MONTH(OrderDate)
HAVING COUNT(*) >= 3
ORDER BY OrderMonth;
-- Expected: 6 rows

-- Exercise 23
-- Which customers have ordered through both channels (Online and Store)? Return the
-- columns: CustomerID, Channels.
SELECT CustomerID, COUNT(DISTINCT Channel) AS Channels
FROM Orders
GROUP BY CustomerID
HAVING COUNT(DISTINCT Channel) = 2;
-- Expected: 9 rows

-- Exercise 24
-- Which employees were hired before the Sales Manager? Return the columns: FirstName,
-- LastName, HireDate.
SELECT FirstName, LastName, HireDate
FROM Employees
WHERE HireDate < (SELECT HireDate
                  FROM Employees
                  WHERE JobTitle = N'Sales Manager');
-- Expected: 1 row

-- Exercise 25
-- Which products are more expensive than our most expensive audio product (CategoryID
-- 5)? Return the columns: ProductName, UnitPrice.
SELECT ProductName, UnitPrice
FROM Products
WHERE UnitPrice > (SELECT MAX(UnitPrice)
                   FROM Products
                   WHERE CategoryID = 5);
-- Expected: 11 rows

-- Exercise 26
-- Which customers placed at least one order in 2026? Return the columns: CustomerID,
-- FirstName, LastName.
SELECT CustomerID, FirstName, LastName
FROM Customers
WHERE CustomerID IN (SELECT CustomerID
                     FROM Orders
                     WHERE OrderDate >= '2026-01-01');
-- Expected: 9 rows

-- Exercise 27
-- Which products have never been sold with a discount? Return the columns: ProductID,
-- ProductName.
SELECT ProductID, ProductName
FROM Products
WHERE ProductID NOT IN (SELECT ProductID
                        FROM OrderItems
                        WHERE Discount > 0);
-- Expected: 6 rows

-- Exercise 28
-- For each product, how many units have been sold in total? Show 0 for products never
-- sold. Return the columns: ProductName, UnitsSold.
SELECT p.ProductName,
       ISNULL((SELECT SUM(oi.Quantity)
               FROM OrderItems AS oi
               WHERE oi.ProductID = p.ProductID), 0) AS UnitsSold
FROM Products AS p
ORDER BY UnitsSold DESC;
-- Expected: 24 rows

-- Exercise 29
-- Which customers have at least one order containing a line with a 15% discount? Return
-- the columns: CustomerID, FirstName, LastName.
SELECT c.CustomerID, c.FirstName, c.LastName
FROM Customers AS c
WHERE EXISTS (SELECT 1
              FROM Orders AS o
              WHERE o.CustomerID = c.CustomerID
                AND EXISTS (SELECT 1
                            FROM OrderItems AS oi
                            WHERE oi.OrderID = o.OrderID
                              AND oi.Discount = 0.15));
-- Expected: 9 rows

-- Exercise 30
-- Which Business customers have never placed an order? Return the columns: CustomerID,
-- FirstName, LastName.
SELECT c.CustomerID, c.FirstName, c.LastName
FROM Customers AS c
WHERE c.Segment = N'Business'
  AND NOT EXISTS (SELECT 1
                  FROM Orders AS o
                  WHERE o.CustomerID = c.CustomerID);
-- Expected: 1 row

-- Exercise 31
-- What percentage of all orders were cancelled? Return the columns: CancelledPct.
SELECT COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Orders) AS CancelledPct
FROM Orders
WHERE Status = N'Cancelled';
-- Expected: 1 row

-- Exercise 32
-- How many orders have 1 line, how many have 2 lines, and so on? Return the columns:
-- Lines, Orders.
SELECT t.Lines, COUNT(*) AS Orders
FROM (SELECT OrderID, COUNT(*) AS Lines
      FROM OrderItems
      GROUP BY OrderID) AS t
GROUP BY t.Lines
ORDER BY t.Lines;
-- Expected: 3 rows

-- End of exercises.

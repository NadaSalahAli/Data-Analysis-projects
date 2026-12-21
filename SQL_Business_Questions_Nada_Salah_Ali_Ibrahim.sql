/* =====================================================================
   TechNovaDB — SQL Business Questions (SOLVED)
   Student : Nada Salah Ali Ibrahim
   Database: TechNovaDB  (run 01_TechNovaDB_Setup.sql first)
   Scope   : SELECT → DISTINCT → WHERE → BETWEEN/IN/LIKE → NULL →
             ORDER BY/TOP → Aggregates → GROUP BY → HAVING →
             Scalar / Multi-row / Correlated subqueries → EXISTS →
             Derived tables
   ===================================================================== */

USE TechNovaDB;
GO



/* =====================================================================
   SECTION 01 | SELECT & FROM — Retrieving Columns
   Deck topic 1 (slides 6–9)
   Goal: Choose which columns to return, rename them with aliases, and create calculated columns.
   ===================================================================== */


-- D1.1
-- Look at the whole Products table so we know what we are working with.
-- Use     : Products
-- Concept : SELECT *  returns every column of the table
--                     Syntax: SELECT * FROM <table>;
SELECT *
FROM Products;
-- Expected: 24 rows
-- Teaching note: SELECT * is fine for exploring. In real reports, list the columns you
-- need: it is faster, clearer, and does not break when the table changes.

-- D1.2
-- Show only the product name and its price.
-- Use     : Products(ProductName, UnitPrice)
-- Concept : SELECT / FROM  SELECT lists the columns to return; FROM names the table
--                          Syntax: SELECT <col1>, <col2> FROM <table>;
SELECT ProductName, UnitPrice
FROM Products;
-- Expected: 24 rows
-- Teaching note: Column order in the result follows the SELECT list, not the table.

-- D1.3
-- Show each customer's first name and last name with friendlier headers: 'First Name'
-- and 'Last Name'.
-- Use     : Customers(FirstName, LastName)
-- Concept : AS  gives a column or calculation a name in the result
--               Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
SELECT FirstName AS [First Name],
       LastName  AS [Last Name]
FROM Customers;
-- Expected: 20 rows
-- Teaching note: Aliases with spaces need square brackets (or double quotes). AS is
-- optional but makes the intent obvious.

-- D1.4
-- For every product, show its name, price, and the price including 14% VAT (call it
-- PriceWithVAT).
-- Use     : Products(ProductName, UnitPrice)
-- Concept : AS                 gives a column or calculation a name in the result
--                              Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           Calculated column  an expression worked out for each row; it is not stored in the table
--                              Syntax: SELECT <col1> * <col2> AS <alias> FROM <table>;
SELECT ProductName,
       UnitPrice,
       UnitPrice * 1.14 AS PriceWithVAT
FROM Products;
-- Expected: 24 rows
-- Teaching note: A calculated column does not change the table; it only exists in the
-- result. Without an alias the column has no name.

-- D1.5
-- Show each order line's total value before discount: Quantity × UnitPrice.
-- Use     : OrderItems(OrderItemID, OrderID, Quantity, UnitPrice)
-- Concept : AS                 gives a column or calculation a name in the result
--                              Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           Calculated column  an expression worked out for each row; it is not stored in the table
--                              Syntax: SELECT <col1> * <col2> AS <alias> FROM <table>;
SELECT OrderItemID, OrderID, Quantity, UnitPrice,
       Quantity * UnitPrice AS LineTotal
FROM OrderItems;
-- Expected: 73 rows
-- Teaching note: Grain check: one row = one product line inside an order, not one
-- order.


/* =====================================================================
   SECTION 02 | DISTINCT — Removing Duplicate Rows
   Deck topic 2 (slides 10–12)
   Goal: Return each unique value (or combination of values) once.
   ===================================================================== */


-- D2.1
-- Which cities do our customers come from? First try without DISTINCT, then with it.
-- Use     : Customers(City)
-- Concept : DISTINCT  removes duplicate rows; compares ALL selected columns together
--                     Syntax: SELECT DISTINCT <col1> [, <col2>] FROM <table>;
SELECT City FROM Customers;            -- 20 rows, many repeats

SELECT DISTINCT City
FROM Customers;
-- Expected: 20 rows | 6 rows
-- Teaching note: Point out that NULL appears once in the DISTINCT result: DISTINCT
-- treats all NULLs as one group.

-- D2.2
-- Which brands do we sell?
-- Use     : Products(Brand)
-- Concept : DISTINCT  removes duplicate rows; compares ALL selected columns together
--                     Syntax: SELECT DISTINCT <col1> [, <col2>] FROM <table>;
SELECT DISTINCT Brand
FROM Products;
-- Expected: 4 rows
-- Teaching note: NULL appears again. Ask: is NULL a brand? (It means 'unbranded /
-- unknown'.)

-- D2.3
-- Which combinations of Channel and Status exist in Orders?
-- Use     : Orders(Status, Channel)
-- Concept : DISTINCT  removes duplicate rows; compares ALL selected columns together
--                     Syntax: SELECT DISTINCT <col1> [, <col2>] FROM <table>;
SELECT DISTINCT Channel, Status
FROM Orders;
-- Expected: 8 rows
-- Teaching note: DISTINCT applies to the whole row, not to the first column only.


/* =====================================================================
   SECTION 03 | WHERE — Filtering Rows with Conditions
   Deck topic 3 (slides 14–17)
   Goal: Keep only the rows that meet a condition, using comparison and logical operators.
   ===================================================================== */


-- D3.1
-- Show products that cost more than 20,000 EGP.
-- Use     : Products(ProductName, UnitPrice)
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
SELECT ProductName, UnitPrice
FROM Products
WHERE UnitPrice > 20000;
-- Expected: 6 rows

-- D3.2
-- Show all customers who live in Alexandria.
-- Use     : Customers(CustomerID, FirstName, LastName, City)
-- Values  : Customers.City = Alexandria | Cairo | Giza | Mansoura | Tanta | NULL
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
SELECT CustomerID, FirstName, LastName, City
FROM Customers
WHERE City = N'Alexandria';
-- Expected: 5 rows
-- Teaching note: Text and dates go inside single quotes; numbers do not.

-- D3.3
-- Show orders placed on or after 1 January 2026.
-- Use     : Orders(OrderID, OrderDate, Status)
-- Values  : Orders.OrderDate: DATE, write as 'YYYY-MM-DD'; data runs 2025-01-10 to
--           2026-06-10
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
SELECT OrderID, OrderDate, Status
FROM Orders
WHERE OrderDate >= '2026-01-01';
-- Expected: 10 rows
-- Teaching note: Use the 'YYYY-MM-DD' format for date literals: SQL Server reads it
-- reliably.

-- D3.4
-- Show Store orders that are Delivered.
-- Use     : Orders(OrderID, Status, Channel)
-- Values  : Orders.Status = Cancelled | Delivered | Pending | Shipped
-- Values  : Orders.Channel = Online | Store
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           AND    every condition must be TRUE
--                  Syntax: WHERE <condition1> AND <condition2>
SELECT OrderID, Channel, Status
FROM Orders
WHERE Channel = N'Store'
  AND Status  = N'Delivered';
-- Expected: 11 rows

-- D3.5
-- Show products that are out of stock OR discontinued.
-- Use     : Products(ProductName, StockQty, Discontinued)
-- Values  : Products.Discontinued: 1 = discontinued, 0 = still sold
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           OR     at least one condition must be TRUE
--                  Syntax: WHERE <condition1> OR <condition2>
SELECT ProductName, StockQty, Discontinued
FROM Products
WHERE StockQty = 0
   OR Discontinued = 1;
-- Expected: 5 rows

-- D3.6
-- Precedence trap: Nova or Zenix products that cost more than 30,000. Run the wrong
-- version first, then fix it with parentheses.
-- Use     : Products(ProductName, Brand, UnitPrice)
-- Values  : Products.Brand = Nova | Orbit | Zenix | NULL
-- Concept : WHERE     keeps only rows where the condition is TRUE (row filter)
--                     Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           AND / OR  mixing them: AND runs before OR, so group with ( )
--                     Syntax: WHERE (<condition1> OR <condition2>) AND <condition3>
-- Wrong: AND is evaluated before OR
SELECT ProductName, Brand, UnitPrice
FROM Products
WHERE Brand = N'Nova' OR Brand = N'Zenix' AND UnitPrice > 30000;

-- Right
SELECT ProductName, Brand, UnitPrice
FROM Products
WHERE (Brand = N'Nova' OR Brand = N'Zenix')
  AND UnitPrice > 30000;
-- Expected: 10 rows | 3 rows
-- Teaching note: The wrong version returns cheap Nova products too. Rule: when you mix
-- AND and OR, always use parentheses.


/* =====================================================================
   SECTION 04 | BETWEEN, IN & LIKE — Special Filter Operators
   Deck topic 4 (slides 18–20)
   Goal: Filter by ranges, lists of values, and text patterns.
   ===================================================================== */


-- D4.1
-- Products priced between 5,000 and 20,000 EGP (inclusive).
-- Use     : Products(ProductName, UnitPrice)
-- Concept : WHERE    keeps only rows where the condition is TRUE (row filter)
--                    Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           BETWEEN  inclusive range: low AND high are both included; low value first
--                    Syntax: WHERE <column> BETWEEN <low> AND <high>
SELECT ProductName, UnitPrice
FROM Products
WHERE UnitPrice BETWEEN 5000 AND 20000;
-- Expected: 7 rows
-- Teaching note: BETWEEN includes both ends. Smaller value first, or it returns
-- nothing.

-- D4.2
-- Orders placed in the first quarter of 2026.
-- Use     : Orders(OrderID, OrderDate)
-- Values  : Orders.OrderDate: DATE, write as 'YYYY-MM-DD'; data runs 2025-01-10 to
--           2026-06-10
-- Concept : WHERE    keeps only rows where the condition is TRUE (row filter)
--                    Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           BETWEEN  inclusive range: low AND high are both included; low value first
--                    Syntax: WHERE <column> BETWEEN <low> AND <high>
SELECT OrderID, OrderDate
FROM Orders
WHERE OrderDate BETWEEN '2026-01-01' AND '2026-03-31';
-- Expected: 6 rows
-- Teaching note: Safe here because OrderDate is DATE. With DATETIME columns, prefer >=
-- start AND < next-day.

-- D4.3
-- Customers from Cairo, Giza or Alexandria.
-- Use     : Customers(FirstName, LastName, City)
-- Values  : Customers.City = Alexandria | Cairo | Giza | Mansoura | Tanta | NULL
-- Concept : WHERE      keeps only rows where the condition is TRUE (row filter)
--                      Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           IN (list)  matches any value in the list; short for several = joined by OR
--                      Syntax: WHERE <column> IN (<value1>, <value2>, ...)
SELECT FirstName, LastName, City
FROM Customers
WHERE City IN (N'Cairo', N'Giza', N'Alexandria');
-- Expected: 15 rows
-- Teaching note: IN is a short way to write several = conditions joined by OR.

-- D4.4
-- Products whose name starts with 'Nova'.
-- Use     : Products(ProductName)
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           LIKE   text pattern: % = any characters, _ = exactly one character
--                  Syntax: WHERE <column> LIKE '<pattern>'     -- % = any chars, _ = one char
SELECT ProductName
FROM Products
WHERE ProductName LIKE N'Nova%';
-- Expected: 7 rows

-- D4.5
-- Products whose name contains 'USB' anywhere.
-- Use     : Products(ProductName)
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           LIKE   text pattern: % = any characters, _ = exactly one character
--                  Syntax: WHERE <column> LIKE '<pattern>'     -- % = any chars, _ = one char
SELECT ProductName
FROM Products
WHERE ProductName LIKE N'%USB%';
-- Expected: 2 rows
-- Teaching note: % = any number of characters (including none). _ = exactly one
-- character.

-- D4.6
-- Customers whose first name has exactly 4 letters.
-- Use     : Customers(FirstName)
-- Concept : WHERE  keeps only rows where the condition is TRUE (row filter)
--                  Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           LIKE   text pattern: % = any characters, _ = exactly one character
--                  Syntax: WHERE <column> LIKE '<pattern>'     -- % = any chars, _ = one char
SELECT FirstName
FROM Customers
WHERE FirstName LIKE N'____';
-- Expected: 7 rows
-- Teaching note: Four underscores = four characters.


/* =====================================================================
   SECTION 05 | NULL — Working with Missing Values
   Deck topic 5 (slides 21–25)
   Goal: Find, exclude and replace missing values correctly.
   ===================================================================== */


-- D5.1
-- Find customers with no email. First try = NULL (returns nothing), then IS NULL.
-- Use     : Customers(FirstName, LastName, Email)
-- Values  : Customers.Email: NULL in 3 of 20 rows
-- Concept : WHERE    keeps only rows where the condition is TRUE (row filter)
--                    Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           IS NULL  the only correct test for a missing value (= NULL never matches)
--                    Syntax: WHERE <column> IS NULL
-- Wrong: returns 0 rows
SELECT FirstName, LastName, Email
FROM Customers
WHERE Email = NULL;

-- Right
SELECT FirstName, LastName, Email
FROM Customers
WHERE Email IS NULL;
-- Expected: 0 rows | 3 rows
-- Teaching note: NULL = NULL is UNKNOWN, not TRUE. WHERE keeps only TRUE rows.

-- D5.2
-- Find orders that have shipped (ShippedDate is filled).
-- Use     : Orders(OrderID, ShippedDate, Status)
-- Values  : Orders.ShippedDate: NULL = Pending or Cancelled
-- Concept : WHERE        keeps only rows where the condition is TRUE (row filter)
--                        Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           IS NOT NULL  keeps rows where the value is present
--                        Syntax: WHERE <column> IS NOT NULL
SELECT OrderID, Status, ShippedDate
FROM Orders
WHERE ShippedDate IS NOT NULL;
-- Expected: 26 rows

-- D5.3
-- Show every product with its brand; display 'Generic' instead of NULL.
-- Use     : Products(ProductName, Brand)
-- Values  : Products.Brand = Nova | Orbit | Zenix | NULL
-- Concept : AS      gives a column or calculation a name in the result
--                   Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           ISNULL  ISNULL(x, y) returns y when x is NULL (SQL Server, 2 arguments)
--                   Syntax: ISNULL(<column>, <replacement>)
SELECT ProductName,
       ISNULL(Brand, N'Generic') AS Brand
FROM Products;
-- Expected: 24 rows
-- Teaching note: ISNULL(x, y) returns y when x is NULL. COALESCE(a, b, c, ...) returns
-- the first non-NULL value and is standard SQL.

-- D5.4
-- Show each employee's commission rate, treating NULL as 0.
-- Use     : Employees(FirstName, LastName, Commission)
-- Values  : Employees.Commission: a rate: 0.05 = 5%; NULL = not on commission
-- Concept : COALESCE  returns the first non-NULL value from a list (standard SQL)
--                     Syntax: COALESCE(<value1>, <value2>, ..., <fallback>)
SELECT FirstName, LastName,
       Commission,
       COALESCE(Commission, 0) AS CommissionRate
FROM Employees;
-- Expected: 8 rows

-- D5.5
-- Show a contact for each customer: Email if available, else Phone, else 'No contact'.
-- Use     : Customers(FirstName, LastName, Email, Phone)
-- Values  : Customers.Email: NULL in 3 of 20 rows
-- Values  : Customers.Phone: NULL in 3 of 20 rows
-- Concept : COALESCE  returns the first non-NULL value from a list (standard SQL)
--                     Syntax: COALESCE(<value1>, <value2>, ..., <fallback>)
SELECT FirstName, LastName,
       COALESCE(Email, Phone, N'No contact') AS BestContact
FROM Customers;
-- Expected: 20 rows

-- D5.6
-- The <> trap: customers not in Cairo. Count the rows, then add the NULL city back
-- explicitly.
-- Use     : Customers(FirstName, City)
-- Values  : Customers.City = Alexandria | Cairo | Giza | Mansoura | Tanta | NULL
-- Concept : WHERE    keeps only rows where the condition is TRUE (row filter)
--                    Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           OR       at least one condition must be TRUE
--                    Syntax: WHERE <condition1> OR <condition2>
--           <>       not equal; rows where the column is NULL are dropped too
--                    Syntax: WHERE <column> <> <value>
--           IS NULL  the only correct test for a missing value (= NULL never matches)
--                    Syntax: WHERE <column> IS NULL
SELECT FirstName, City
FROM Customers
WHERE City <> N'Cairo';                -- NULL city is missing

SELECT FirstName, City
FROM Customers
WHERE City <> N'Cairo' OR City IS NULL;
-- Expected: 13 rows | 14 rows
-- Teaching note: Any comparison with NULL is UNKNOWN, so the row is silently dropped.


/* =====================================================================
   SECTION 06 | ORDER BY & TOP — Sorting and Limiting Results
   Deck topic 6 (slides 26–28)
   Goal: Sort results by one or more columns and return only the first N rows.
   ===================================================================== */


-- D6.1
-- Products from most to least expensive.
-- Use     : Products(ProductName, UnitPrice)
-- Concept : ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT ProductName, UnitPrice
FROM Products
ORDER BY UnitPrice DESC;
-- Expected: 24 rows

-- D6.2
-- Customers sorted by city, then by last name within each city.
-- Use     : Customers(FirstName, LastName, City)
-- Concept : ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT City, LastName, FirstName
FROM Customers
ORDER BY City ASC, LastName ASC;
-- Expected: 20 rows
-- Teaching note: NULLs come first in ascending order in SQL Server.

-- D6.3
-- Sort by a calculated column using its alias.
-- Use     : Products(ProductName, UnitPrice, StockQty)
-- Concept : AS                 gives a column or calculation a name in the result
--                              Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           Calculated column  an expression worked out for each row; it is not stored in the table
--                              Syntax: SELECT <col1> * <col2> AS <alias> FROM <table>;
--           ORDER BY           sorts the final result; ASC is default, DESC = largest first
--                              Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT ProductName, StockQty * UnitPrice AS StockValue
FROM Products
ORDER BY StockValue DESC;
-- Expected: 24 rows
-- Teaching note: ORDER BY runs after SELECT, so it can use the alias. WHERE cannot (see
-- the processing-order slide).

-- D6.4
-- The 3 most expensive products.
-- Use     : Products(ProductName, UnitPrice)
-- Concept : TOP       returns the first N rows of the sorted result (needs ORDER BY)
--                     Syntax: SELECT TOP (<n>) <cols> FROM <table> ORDER BY <col> DESC;
--           ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT TOP (3) ProductName, UnitPrice
FROM Products
ORDER BY UnitPrice DESC;
-- Expected: 3 rows
-- Teaching note: TOP without ORDER BY gives 'some' 3 rows, not the top 3.

-- D6.5
-- The 5 most recent orders, including ties on the last date.
-- Use     : Orders(OrderID, OrderDate)
-- Concept : TOP        returns the first N rows of the sorted result (needs ORDER BY)
--                      Syntax: SELECT TOP (<n>) <cols> FROM <table> ORDER BY <col> DESC;
--           WITH TIES  TOP also returns rows tied with the last row
--                      Syntax: SELECT TOP (<n>) WITH TIES <cols> FROM <table> ORDER BY <col>;
--           ORDER BY   sorts the final result; ASC is default, DESC = largest first
--                      Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT TOP (5) WITH TIES OrderID, OrderDate
FROM Orders
ORDER BY OrderDate DESC;
-- Expected: 6 rows (WITH TIES)
-- Teaching note: WITH TIES requires ORDER BY. Here it returns 6 rows: the 5th and 6th
-- most recent orders share the same date (2026-03-27).


/* =====================================================================
   SECTION 07 | Aggregate Functions — Summarizing Many Rows
   Deck topic 7 (slides 30–33)
   Goal: Reduce many rows to one value with COUNT, SUM, AVG, MIN and MAX.
   ===================================================================== */


-- D7.1
-- How many customers do we have?
-- Use     : Customers
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
SELECT COUNT(*) AS TotalCustomers
FROM Customers;
-- Expected: 1 row

-- D7.2
-- COUNT(*) vs COUNT(column) vs COUNT(DISTINCT column) on Customers.
-- Use     : Customers(Email, City)
-- Concept : COUNT(*)         counts rows, including rows with NULLs
--                            Syntax: SELECT COUNT(*) FROM <table>;
--           COUNT(column)    counts non-NULL values in the column
--                            Syntax: SELECT COUNT(<column>) FROM <table>;
--           COUNT(DISTINCT)  counts unique non-NULL values
--                            Syntax: SELECT COUNT(DISTINCT <column>) FROM <table>;
SELECT COUNT(*)             AS AllRows,
       COUNT(Email)         AS RowsWithEmail,
       COUNT(City)          AS RowsWithCity,
       COUNT(DISTINCT City) AS UniqueCities
FROM Customers;
-- Expected: 1 row
-- Teaching note: COUNT(*) counts rows. COUNT(column) skips NULLs. COUNT(DISTINCT
-- column) counts unique non-NULL values.

-- D7.3
-- Total units sold and total gross sales value.
-- Use     : OrderItems(Quantity, UnitPrice)
-- Concept : SUM  adds up values; ignores NULLs
--                Syntax: SELECT SUM(<column or expression>) FROM <table>;
SELECT SUM(Quantity)             AS UnitsSold,
       SUM(Quantity * UnitPrice) AS GrossSales
FROM OrderItems;
-- Expected: 1 row

-- D7.4
-- Lowest, highest and average product price.
-- Use     : Products(UnitPrice)
-- Concept : AVG        average of non-NULL values; on INT columns the result is INT
--                      Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           MIN / MAX  smallest / largest value (numbers, dates or text)
--                      Syntax: SELECT MIN(<column>), MAX(<column>) FROM <table>;
SELECT MIN(UnitPrice) AS Cheapest,
       MAX(UnitPrice) AS MostExpensive,
       AVG(UnitPrice) AS AveragePrice
FROM Products;
-- Expected: 1 row

-- D7.5
-- The AVG + NULL trap: average commission rate. Compare AVG(Commission) with
-- AVG(ISNULL(Commission, 0)).
-- Use     : Employees(Commission)
-- Values  : Employees.Commission: a rate: 0.05 = 5%; NULL = not on commission
-- Concept : AVG     average of non-NULL values; on INT columns the result is INT
--                   Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           ISNULL  ISNULL(x, y) returns y when x is NULL (SQL Server, 2 arguments)
--                   Syntax: ISNULL(<column>, <replacement>)
SELECT AVG(Commission)              AS AvgOfCommissioned,
       AVG(ISNULL(Commission, 0))   AS AvgOfAllEmployees
FROM Employees;
-- Expected: 1 row
-- Teaching note: AVG ignores NULLs: the first divides by 5 people, the second by 8.
-- Which one is 'right' depends on the business question.

-- D7.6
-- Aggregates respect WHERE: how many Delivered orders, and what is the first and last
-- order date among them?
-- Use     : Orders(OrderDate, Status)
-- Values  : Orders.Status = Cancelled | Delivered | Pending | Shipped
-- Concept : COUNT(*)   counts rows, including rows with NULLs
--                      Syntax: SELECT COUNT(*) FROM <table>;
--           MIN / MAX  smallest / largest value (numbers, dates or text)
--                      Syntax: SELECT MIN(<column>), MAX(<column>) FROM <table>;
--           WHERE      keeps only rows where the condition is TRUE (row filter)
--                      Syntax: SELECT <cols> FROM <table> WHERE <condition>;
SELECT COUNT(*)       AS DeliveredOrders,
       MIN(OrderDate) AS FirstDelivered,
       MAX(OrderDate) AS LastDelivered
FROM Orders
WHERE Status = N'Delivered';
-- Expected: 1 row
-- Teaching note: WHERE filters rows first; the aggregates summarize what is left.


/* =====================================================================
   SECTION 08 | GROUP BY — Summarizing per Group
   Deck topic 8 (slides 34–38)
   Goal: Split rows into groups and calculate one summary row per group.
   ===================================================================== */


-- D8.1
-- How many products are in each category?
-- Use     : Products(CategoryID)
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
SELECT CategoryID, COUNT(*) AS ProductCount
FROM Products
GROUP BY CategoryID;
-- Expected: 6 rows
-- Teaching note: One output row per CategoryID. Category 7 (Wearables) is missing: it
-- has no products, so no group exists.

-- D8.2
-- How many orders per status?
-- Use     : Orders(Status)
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
SELECT Status, COUNT(*) AS Orders
FROM Orders
GROUP BY Status;
-- Expected: 4 rows

-- D8.3
-- Common mistake: add ProductName to the SELECT. Run it and read the error.
-- Use     : Products(ProductName, CategoryID)
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
-- Error: ProductName is neither grouped nor aggregated
SELECT CategoryID, ProductName, COUNT(*)
FROM Products
GROUP BY CategoryID;
-- Expected: error Msg 8120 (intentional)
-- Teaching note: Msg 8120. Each group has many product names; SQL cannot choose one.
-- Every SELECT column must be in GROUP BY or inside an aggregate.

-- D8.4
-- Average, min and max price per brand.
-- Use     : Products(Brand, UnitPrice)
-- Concept : COUNT(*)   counts rows, including rows with NULLs
--                      Syntax: SELECT COUNT(*) FROM <table>;
--           AVG        average of non-NULL values; on INT columns the result is INT
--                      Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           MIN / MAX  smallest / largest value (numbers, dates or text)
--                      Syntax: SELECT MIN(<column>), MAX(<column>) FROM <table>;
--           GROUP BY   one result row per group; SELECT only grouped or aggregated columns
--                      Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
SELECT Brand,
       COUNT(*)       AS Products,
       AVG(UnitPrice) AS AvgPrice,
       MIN(UnitPrice) AS MinPrice,
       MAX(UnitPrice) AS MaxPrice
FROM Products
GROUP BY Brand;
-- Expected: 4 rows
-- Teaching note: NULL Brand forms its own group.

-- D8.5
-- Orders per Channel and Status (grouping by two columns).
-- Use     : Orders(Status, Channel)
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT Channel, Status, COUNT(*) AS Orders
FROM Orders
GROUP BY Channel, Status
ORDER BY Channel, Status;
-- Expected: 8 rows

-- D8.6
-- Units sold and gross sales per product, best sellers first.
-- Use     : OrderItems(ProductID, Quantity, UnitPrice)
-- Concept : AS        gives a column or calculation a name in the result
--                     Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           SUM       adds up values; ignores NULLs
--                     Syntax: SELECT SUM(<column or expression>) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT ProductID,
       SUM(Quantity)             AS UnitsSold,
       SUM(Quantity * UnitPrice) AS GrossSales
FROM OrderItems
GROUP BY ProductID
ORDER BY GrossSales DESC;
-- Expected: 20 rows


/* =====================================================================
   SECTION 09 | HAVING — Filtering Groups (WHERE vs HAVING)
   Deck topic 9 (slides 39–42)
   Goal: Filter groups after aggregation, and understand the logical processing order.
   ===================================================================== */


-- D9.1
-- Categories that have more than 3 products.
-- Use     : Products(CategoryID)
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           HAVING    filters groups after GROUP BY; can use aggregates
--                     Syntax: GROUP BY <col> HAVING <AGG>(<col2>) <operator> <value>
SELECT CategoryID, COUNT(*) AS ProductCount
FROM Products
GROUP BY CategoryID
HAVING COUNT(*) > 3;
-- Expected: 3 rows

-- D9.2
-- Common mistake: put the aggregate in WHERE. Run it and read the error.
-- Use     : Products(CategoryID)
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           WHERE     keeps only rows where the condition is TRUE (row filter)
--                     Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
-- Error: aggregates are not allowed in WHERE
SELECT CategoryID, COUNT(*) AS ProductCount
FROM Products
WHERE COUNT(*) > 3
GROUP BY CategoryID;
-- Expected: error Msg 147 (intentional)
-- Teaching note: Msg 147. WHERE runs before groups exist, so there is nothing to count
-- yet.

-- D9.3
-- WHERE and HAVING together: among non-cancelled orders, customers with 3 or more
-- orders.
-- Use     : Orders(CustomerID, Status)
-- Values  : Orders.Status = Cancelled | Delivered | Pending | Shipped
-- Concept : COUNT(*)  counts rows, including rows with NULLs
--                     Syntax: SELECT COUNT(*) FROM <table>;
--           WHERE     keeps only rows where the condition is TRUE (row filter)
--                     Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           <>        not equal; rows where the column is NULL are dropped too
--                     Syntax: WHERE <column> <> <value>
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           HAVING    filters groups after GROUP BY; can use aggregates
--                     Syntax: GROUP BY <col> HAVING <AGG>(<col2>) <operator> <value>
--           ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT CustomerID, COUNT(*) AS Orders
FROM Orders
WHERE Status <> N'Cancelled'      -- row filter (before grouping)
GROUP BY CustomerID
HAVING COUNT(*) >= 3               -- group filter (after grouping)
ORDER BY Orders DESC;
-- Expected: 7 rows

-- D9.4
-- Products whose total units sold exceed 5.
-- Use     : OrderItems(ProductID, Quantity)
-- Concept : AS        gives a column or calculation a name in the result
--                     Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           SUM       adds up values; ignores NULLs
--                     Syntax: SELECT SUM(<column or expression>) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           HAVING    filters groups after GROUP BY; can use aggregates
--                     Syntax: GROUP BY <col> HAVING <AGG>(<col2>) <operator> <value>
--           ORDER BY  sorts the final result; ASC is default, DESC = largest first
--                     Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT ProductID, SUM(Quantity) AS UnitsSold
FROM OrderItems
GROUP BY ProductID
HAVING SUM(Quantity) > 5
ORDER BY UnitsSold DESC;
-- Expected: 13 rows

-- D9.5
-- Processing-order demo: the alias works in ORDER BY but not in HAVING or WHERE.
-- Use     : OrderItems(ProductID, Quantity)
-- Concept : AS        gives a column or calculation a name in the result
--                     Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           SUM       adds up values; ignores NULLs
--                     Syntax: SELECT SUM(<column or expression>) FROM <table>;
--           GROUP BY  one result row per group; SELECT only grouped or aggregated columns
--                     Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           HAVING    filters groups after GROUP BY; can use aggregates
--                     Syntax: GROUP BY <col> HAVING <AGG>(<col2>) <operator> <value>
-- Error: HAVING runs before SELECT, so the alias does not exist yet
SELECT ProductID, SUM(Quantity) AS UnitsSold
FROM OrderItems
GROUP BY ProductID
HAVING UnitsSold > 5;
-- Expected: error Msg 207 Invalid column name (intentional)
-- Teaching note: Order: FROM → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY
-- → TOP.


/* =====================================================================
   SECTION 10 | Scalar Subqueries — One Value Inside Another Query
   Deck topic 10 (slides 44–47)
   Goal: Use a query that returns exactly one value as part of a condition or a column.
   ===================================================================== */


-- D10.1
-- Step 1: what is the average product price? Step 2: which products cost more than
-- that? Then combine into one query.
-- Use     : Products(ProductName, UnitPrice)
-- Concept : AVG              average of non-NULL values; on INT columns the result is INT
--                            Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           WHERE            keeps only rows where the condition is TRUE (row filter)
--                            Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Scalar subquery  inner SELECT returning ONE value, used like a constant
--                            Syntax: WHERE <column> > (SELECT <one value> FROM <table>)
--           ORDER BY         sorts the final result; ASC is default, DESC = largest first
--                            Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
-- Step 1 (run alone)
SELECT AVG(UnitPrice) FROM Products;

-- Step 2: nest it
SELECT ProductName, UnitPrice
FROM Products
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM Products)
ORDER BY UnitPrice DESC;
-- Expected: 1 row | 9 rows
-- Teaching note: Always run the inner query alone first. It must return one row and one
-- column.

-- D10.2
-- The most expensive product (no TOP).
-- Use     : Products(ProductName, UnitPrice)
-- Concept : MIN / MAX        smallest / largest value (numbers, dates or text)
--                            Syntax: SELECT MIN(<column>), MAX(<column>) FROM <table>;
--           WHERE            keeps only rows where the condition is TRUE (row filter)
--                            Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Scalar subquery  inner SELECT returning ONE value, used like a constant
--                            Syntax: WHERE <column> > (SELECT <one value> FROM <table>)
SELECT ProductName, UnitPrice
FROM Products
WHERE UnitPrice = (SELECT MAX(UnitPrice) FROM Products);
-- Expected: 1 row

-- D10.3
-- The most recent order(s).
-- Use     : Orders(OrderID, CustomerID, OrderDate)
-- Concept : MIN / MAX        smallest / largest value (numbers, dates or text)
--                            Syntax: SELECT MIN(<column>), MAX(<column>) FROM <table>;
--           WHERE            keeps only rows where the condition is TRUE (row filter)
--                            Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Scalar subquery  inner SELECT returning ONE value, used like a constant
--                            Syntax: WHERE <column> > (SELECT <one value> FROM <table>)
SELECT OrderID, CustomerID, OrderDate
FROM Orders
WHERE OrderDate = (SELECT MAX(OrderDate) FROM Orders);
-- Expected: 1 row

-- D10.4
-- Scalar subquery in SELECT: show each product's price next to the overall average and
-- the difference.
-- Use     : Products(ProductName, UnitPrice)
-- Concept : AS               gives a column or calculation a name in the result
--                            Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           AVG              average of non-NULL values; on INT columns the result is INT
--                            Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           Scalar subquery  inner SELECT returning ONE value, used like a constant
--                            Syntax: WHERE <column> > (SELECT <one value> FROM <table>)
SELECT ProductName, UnitPrice,
       (SELECT AVG(UnitPrice) FROM Products)             AS AvgPrice,
       UnitPrice - (SELECT AVG(UnitPrice) FROM Products) AS DiffFromAvg
FROM Products;
-- Expected: 24 rows

-- D10.5
-- Error demo: the inner query returns more than one value.
-- Use     : Categories(CategoryID, CategoryName);  Products(ProductName, CategoryID)
-- Values  : Categories.CategoryName = Accessories | Audio | Laptops | Smart Home |
--           Smartphones | Tablets | Wearables
-- Concept : WHERE            keeps only rows where the condition is TRUE (row filter)
--                            Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           LIKE             text pattern: % = any characters, _ = exactly one character
--                            Syntax: WHERE <column> LIKE '<pattern>'     -- % = any chars, _ = one char
--           Scalar subquery  inner SELECT returning ONE value, used like a constant
--                            Syntax: WHERE <column> > (SELECT <one value> FROM <table>)
-- Error: subquery returned more than 1 value
SELECT ProductName
FROM Products
WHERE CategoryID = (SELECT CategoryID FROM Categories WHERE CategoryName LIKE N'S%');
-- Expected: error Msg 512 (intentional)
-- Teaching note: Two categories start with S (Smartphones, Smart Home). Fix: use IN
-- (next topic).


/* =====================================================================
   SECTION 11 | Multi-row Subqueries — IN and NOT IN
   Deck topic 11 (slides 48–50)
   Goal: Use a subquery that returns a list of values, and avoid the NOT IN + NULL trap.
   ===================================================================== */


-- D11.1
-- Products in any category whose name starts with 'S' (fixing the previous error with
-- IN).
-- Use     : Categories(CategoryID, CategoryName);  Products(ProductName, CategoryID)
-- Values  : Categories.CategoryName = Accessories | Audio | Laptops | Smart Home |
--           Smartphones | Tablets | Wearables
-- Concept : WHERE          keeps only rows where the condition is TRUE (row filter)
--                          Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           LIKE           text pattern: % = any characters, _ = exactly one character
--                          Syntax: WHERE <column> LIKE '<pattern>'     -- % = any chars, _ = one char
--           IN (subquery)  inner SELECT returns a one-column list; keeps rows whose value is in it
--                          Syntax: WHERE <column> IN (SELECT <one column> FROM <table2>)
SELECT ProductName, CategoryID
FROM Products
WHERE CategoryID IN (SELECT CategoryID
                     FROM Categories
                     WHERE CategoryName LIKE N'S%');
-- Expected: 8 rows

-- D11.2
-- Customers who have placed at least one order.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(CustomerID)
-- Concept : WHERE          keeps only rows where the condition is TRUE (row filter)
--                          Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           IN (subquery)  inner SELECT returns a one-column list; keeps rows whose value is in it
--                          Syntax: WHERE <column> IN (SELECT <one column> FROM <table2>)
SELECT CustomerID, FirstName, LastName
FROM Customers
WHERE CustomerID IN (SELECT CustomerID FROM Orders);
-- Expected: 16 rows
-- Teaching note: The subquery returns a list (with repeats). IN only asks 'is it in the
-- list?', so repeats do not matter.

-- D11.3
-- Products that have never been sold.
-- Use     : Products(ProductID, ProductName);  OrderItems(ProductID)
-- Concept : WHERE              keeps only rows where the condition is TRUE (row filter)
--                              Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           NOT IN (subquery)  rows whose value is not in the list; returns NOTHING if the list
--                              holds a NULL
--                              Syntax: WHERE <col> NOT IN (SELECT <col> FROM <table2> WHERE <col> IS NOT NULL)
SELECT ProductID, ProductName
FROM Products
WHERE ProductID NOT IN (SELECT ProductID FROM OrderItems);
-- Expected: 4 rows
-- Teaching note: Safe: OrderItems.ProductID is NOT NULL.

-- D11.4
-- THE NULL TRAP: employees who never handled an order. Expect at least the non-sales
-- staff... but the result is empty!
-- Use     : Employees(EmployeeID, FirstName, LastName);  Orders(EmployeeID)
-- Values  : Orders.EmployeeID: NULL = Online order (no employee)
-- Concept : WHERE              keeps only rows where the condition is TRUE (row filter)
--                              Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           NOT IN (subquery)  rows whose value is not in the list; returns NOTHING if the list
--                              holds a NULL
--                              Syntax: WHERE <col> NOT IN (SELECT <col> FROM <table2> WHERE <col> IS NOT NULL)
SELECT EmployeeID, FirstName, LastName
FROM Employees
WHERE EmployeeID NOT IN (SELECT EmployeeID FROM Orders);   -- 0 rows!
-- Expected: 0 rows
-- Teaching note: Orders.EmployeeID contains NULL (online orders). x NOT IN (2, 3, NULL)
-- means x<>2 AND x<>3 AND x<>NULL → UNKNOWN → no row passes.

-- D11.5
-- Fix the trap: exclude NULLs inside the subquery (or use NOT EXISTS, topic 13).
-- Use     : Employees(EmployeeID, FirstName, LastName);  Orders(EmployeeID)
-- Values  : Orders.EmployeeID: NULL = Online order (no employee)
-- Concept : WHERE              keeps only rows where the condition is TRUE (row filter)
--                              Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           IS NOT NULL        keeps rows where the value is present
--                              Syntax: WHERE <column> IS NOT NULL
--           NOT IN (subquery)  rows whose value is not in the list; returns NOTHING if the list
--                              holds a NULL
--                              Syntax: WHERE <col> NOT IN (SELECT <col> FROM <table2> WHERE <col> IS NOT NULL)
SELECT EmployeeID, FirstName, LastName
FROM Employees
WHERE EmployeeID NOT IN (SELECT EmployeeID
                         FROM Orders
                         WHERE EmployeeID IS NOT NULL);
-- Expected: 4 rows


/* =====================================================================
   SECTION 12 | Correlated Subqueries — The Inner Query Depends on the Outer Row
   Deck topic 12 (slides 51–53)
   Goal: Compare each row with a value calculated for its own group.
   ===================================================================== */


-- D12.1
-- Compare: products above the OVERALL average (topic 10) vs products above THEIR
-- CATEGORY's average.
-- Use     : Products(ProductName, CategoryID, UnitPrice)
-- Concept : AVG                  average of non-NULL values; on INT columns the result is INT
--                                Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           ORDER BY             sorts the final result; ASC is default, DESC = largest first
--                                Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT p.ProductName, p.CategoryID, p.UnitPrice
FROM Products AS p
WHERE p.UnitPrice > (SELECT AVG(p2.UnitPrice)
                     FROM Products AS p2
                     WHERE p2.CategoryID = p.CategoryID)
ORDER BY p.CategoryID;
-- Expected: 10 rows
-- Teaching note: The inner query uses p.CategoryID from the outer row, so it is re-
-- evaluated for each outer row. Table aliases (p, p2) are required to tell the two
-- copies apart.

-- D12.2
-- Show each product with the average price of its own category as a column.
-- Use     : Products(ProductName, CategoryID, UnitPrice)
-- Concept : AVG                  average of non-NULL values; on INT columns the result is INT
--                                Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
SELECT p.ProductName, p.CategoryID, p.UnitPrice,
       (SELECT AVG(p2.UnitPrice)
        FROM Products AS p2
        WHERE p2.CategoryID = p.CategoryID) AS CategoryAvg
FROM Products AS p;
-- Expected: 24 rows

-- D12.3
-- For each customer, count their orders using a correlated subquery in SELECT.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(CustomerID)
-- Concept : AS                   gives a column or calculation a name in the result
--                                Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           COUNT(*)             counts rows, including rows with NULLs
--                                Syntax: SELECT COUNT(*) FROM <table>;
--           Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           ORDER BY             sorts the final result; ASC is default, DESC = largest first
--                                Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT c.CustomerID, c.FirstName, c.LastName,
       (SELECT COUNT(*)
        FROM Orders AS o
        WHERE o.CustomerID = c.CustomerID) AS OrderCount
FROM Customers AS c
ORDER BY OrderCount DESC;
-- Expected: 20 rows
-- Teaching note: Customers with no orders show 0 (COUNT of nothing = 0), unlike GROUP
-- BY on Orders, which cannot show them.

-- D12.4
-- Each customer's most recent order.
-- Use     : Orders(OrderID, CustomerID, OrderDate)
-- Concept : MIN / MAX            smallest / largest value (numbers, dates or text)
--                                Syntax: SELECT MIN(<column>), MAX(<column>) FROM <table>;
--           Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           ORDER BY             sorts the final result; ASC is default, DESC = largest first
--                                Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT o.CustomerID, o.OrderID, o.OrderDate
FROM Orders AS o
WHERE o.OrderDate = (SELECT MAX(o2.OrderDate)
                     FROM Orders AS o2
                     WHERE o2.CustomerID = o.CustomerID)
ORDER BY o.CustomerID;
-- Expected: 16 rows


/* =====================================================================
   SECTION 13 | EXISTS & NOT EXISTS — Checking Whether Related Rows Exist
   Deck topic 13 (slides 54–56)
   Goal: Test for the presence or absence of matching rows; compare EXISTS with IN.
   ===================================================================== */


-- D13.1
-- Customers who have at least one order (EXISTS version). Compare with the IN version
-- from topic 11.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(CustomerID)
-- Concept : Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           EXISTS               TRUE if the inner query returns at least one row
--                                Syntax: WHERE EXISTS (SELECT 1 FROM <table2> AS b WHERE b.<key> = a.<key>)
SELECT c.CustomerID, c.FirstName, c.LastName
FROM Customers AS c
WHERE EXISTS (SELECT 1
              FROM Orders AS o
              WHERE o.CustomerID = c.CustomerID);
-- Expected: 16 rows
-- Teaching note: EXISTS only checks whether at least one row comes back; what you
-- SELECT inside does not matter (SELECT 1 is a convention).

-- D13.2
-- Categories with no products.
-- Use     : Categories(CategoryID, CategoryName);  Products(CategoryID)
-- Concept : Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           NOT EXISTS           TRUE if the inner query returns no rows; safe with NULLs
--                                Syntax: WHERE NOT EXISTS (SELECT 1 FROM <table2> AS b WHERE b.<key> = a.<key>)
SELECT cat.CategoryID, cat.CategoryName
FROM Categories AS cat
WHERE NOT EXISTS (SELECT 1
                  FROM Products AS p
                  WHERE p.CategoryID = cat.CategoryID);
-- Expected: 1 row

-- D13.3
-- The NULL-trap query from topic 11, rewritten with NOT EXISTS. It works without any
-- NULL handling.
-- Use     : Employees(EmployeeID, FirstName, LastName);  Orders(EmployeeID)
-- Concept : Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           NOT EXISTS           TRUE if the inner query returns no rows; safe with NULLs
--                                Syntax: WHERE NOT EXISTS (SELECT 1 FROM <table2> AS b WHERE b.<key> = a.<key>)
SELECT e.EmployeeID, e.FirstName, e.LastName
FROM Employees AS e
WHERE NOT EXISTS (SELECT 1
                  FROM Orders AS o
                  WHERE o.EmployeeID = e.EmployeeID);
-- Expected: 4 rows
-- Teaching note: NOT EXISTS only asks 'did any row match?'. NULL EmployeeIDs never
-- match, so they simply do not count.

-- D13.4
-- Customers who have an order that is still Pending.
-- Use     : Customers(CustomerID, FirstName, LastName);  Orders(CustomerID, Status)
-- Values  : Orders.Status = Cancelled | Delivered | Pending | Shipped
-- Concept : Table alias          short name for a table (p, o); required when a table appears twice
--                                Syntax: FROM <table> AS <alias>   -- then use <alias>.<column>
--           WHERE                keeps only rows where the condition is TRUE (row filter)
--                                Syntax: SELECT <cols> FROM <table> WHERE <condition>;
--           AND                  every condition must be TRUE
--                                Syntax: WHERE <condition1> AND <condition2>
--           Correlated subquery  inner query uses a column of the outer row, so it runs per outer
--                                row
--                                Syntax: WHERE a.<col> > (SELECT AVG(b.<col>) FROM <table> AS b WHERE b.<key> = a.<key>)
--           EXISTS               TRUE if the inner query returns at least one row
--                                Syntax: WHERE EXISTS (SELECT 1 FROM <table2> AS b WHERE b.<key> = a.<key>)
SELECT c.CustomerID, c.FirstName, c.LastName
FROM Customers AS c
WHERE EXISTS (SELECT 1
              FROM Orders AS o
              WHERE o.CustomerID = c.CustomerID
                AND o.Status = N'Pending');
-- Expected: 7 rows


/* =====================================================================
   SECTION 14 | Subqueries in FROM — Derived Tables
   Deck topic 14 (slides 57–58)
   Goal: Treat the result of a query as a temporary table, to aggregate in two steps.
   ===================================================================== */


-- D14.1
-- Step 1: gross value per order. Step 2: average order value across orders.
-- Use     : OrderItems(OrderID, Quantity, UnitPrice)
-- Concept : AS             gives a column or calculation a name in the result
--                          Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           SUM            adds up values; ignores NULLs
--                          Syntax: SELECT SUM(<column or expression>) FROM <table>;
--           AVG            average of non-NULL values; on INT columns the result is INT
--                          Syntax: SELECT AVG(<column>) FROM <table>;     -- AVG(<int_col> * 1.0) for decimals
--           Derived table  a subquery in FROM used as a temporary table; needs an alias
--                          Syntax: SELECT ... FROM (SELECT ... FROM <table> ...) AS <alias>;
--           GROUP BY       one result row per group; SELECT only grouped or aggregated columns
--                          Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
-- Step 1 (run alone): one row per order
SELECT OrderID, SUM(Quantity * UnitPrice) AS OrderValue
FROM OrderItems
GROUP BY OrderID;

-- Step 2: average of the per-order totals
SELECT AVG(t.OrderValue) AS AvgOrderValue
FROM (SELECT OrderID, SUM(Quantity * UnitPrice) AS OrderValue
      FROM OrderItems
      GROUP BY OrderID) AS t;
-- Expected: 40 rows | 1 row
-- Teaching note: AVG directly on OrderItems would be average per LINE, a different
-- grain. The derived table fixes the grain to one row per order. The alias (AS t) is
-- mandatory.

-- D14.2
-- How many customers fall into each order-count band (1, 2, 3+)?
-- Use     : Orders(CustomerID)
-- Concept : AS             gives a column or calculation a name in the result
--                          Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           COUNT(*)       counts rows, including rows with NULLs
--                          Syntax: SELECT COUNT(*) FROM <table>;
--           Derived table  a subquery in FROM used as a temporary table; needs an alias
--                          Syntax: SELECT ... FROM (SELECT ... FROM <table> ...) AS <alias>;
--           GROUP BY       one result row per group; SELECT only grouped or aggregated columns
--                          Syntax: SELECT <col>, <AGG>(<col2>) FROM <table> GROUP BY <col>;
--           ORDER BY       sorts the final result; ASC is default, DESC = largest first
--                          Syntax: ORDER BY <col1> [ASC | DESC], <col2> [ASC | DESC]
SELECT OrderCount, COUNT(*) AS Customers
FROM (SELECT CustomerID, COUNT(*) AS OrderCount
      FROM Orders
      GROUP BY CustomerID) AS c
GROUP BY OrderCount
ORDER BY OrderCount;
-- Expected: 5 rows
-- Teaching note: A distribution: 'aggregate of an aggregate' always needs two steps.

-- D14.3
-- Filter on a calculated alias by moving the calculation into a derived table.
-- Use     : Products(ProductName, UnitPrice, StockQty)
-- Concept : SELECT *       returns every column of the table
--                          Syntax: SELECT * FROM <table>;
--           AS             gives a column or calculation a name in the result
--                          Syntax: <column or expression> AS <alias>      -- [Alias With Spaces]
--           Derived table  a subquery in FROM used as a temporary table; needs an alias
--                          Syntax: SELECT ... FROM (SELECT ... FROM <table> ...) AS <alias>;
--           WHERE          keeps only rows where the condition is TRUE (row filter)
--                          Syntax: SELECT <cols> FROM <table> WHERE <condition>;
SELECT *
FROM (SELECT ProductName, StockQty * UnitPrice AS StockValue
      FROM Products) AS s
WHERE s.StockValue > 100000;
-- Expected: 12 rows
-- Teaching note: The outer WHERE can use StockValue because the inner query already
-- created it.

-- End of demonstration script.

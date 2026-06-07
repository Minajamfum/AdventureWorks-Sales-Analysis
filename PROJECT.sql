--ANALYS IN TABLE PER CUSTOMERS:
CREATE VIEW BASIC_ANALYS_ON_ORDERS AS
SELECT AVG(T.sum_sales) as avg_sell , MAX(T.sum_sales) as max_order_salesamout , MIN(T.sum_sales) as min_order_salesamount
FROM(SELECT CustomerKey , SUM(SalesAmount) AS sum_sales 
		FROM dbo.FactInternetSales
		GROUP BY CustomerKey) AS T;
GO;

--basic analys in internet sell
SELECT COUNT(*) as total_orders, SUM(SalesAmount) as sum_orders , AVG(SalesAmount) AS avg_orders , MAX(SalesAmount) as max_order , Min(SalesAmount) as min_order
FROM dbo.FactInternetSales 

--basic analys in rese
SELECT COUNT(*) as total_orders, SUM(SalesAmount) as sum_orders , AVG(SalesAmount) AS avg_orders , MAX(SalesAmount) as max_order , Min(SalesAmount) as min_order
FROM dbo.FactResellerSales 
GO;
---SELL PER YEARS
CREATE VIEW SALES_PER_YEARS AS
SELECT YEAR(OrderDate)AS Years,'online' as sell_channel , SUM(SalesAmount) as total_sell
FROM DBO.FactInternetSales 
GROUP BY YEAR(OrderDate)
UNION
SELECT YEAR(OrderDate)AS Years,'reseller' as sell_channel , SUM(SalesAmount) as total_sell
FROM DBO.FactResellerSales
GROUP BY YEAR(OrderDate)

---
GO;
CREATE VIEW AVG_AGE_PER_YEARS AS
SELECT YEAR(S.OrderDate) AS YEARS ,AVG(2026 - YEAR(C.BirthDate)) AS avg_age
FROM DBO.FactInternetSales AS S INNER JOIN DBO.DimCustomer AS C ON S.CustomerKey = C.CustomerKey
GROUP BY YEAR(S.OrderDate)

--analys gender
GO;

CREATE VIEW CUSTOMER_GENDER AS
SELECT 'MALE' AS GENDER,COUNT(*) AS COUNT_OF_ORDERS
FROM DBO.FactInternetSales AS S INNER JOIN DBO.DimCustomer AS C ON S.CustomerKey = C.CustomerKey
WHERE C.Gender = 'M'
UNION 
SELECT 'FEMALE' AS GENDER,COUNT(*) AS COUNT_OF_ORDERS
FROM DBO.FactInternetSales AS S INNER JOIN DBO.DimCustomer AS C ON S.CustomerKey = C.CustomerKey
WHERE C.Gender = 'F'


---ANALYS CITIES 
SELECT TOP(10) G.City, SUM(S.SalesAmount) AS SUM_SELL_PER_CITY
FROM DBO.FactInternetSales AS S INNER JOIN DBO.DimCustomer AS C ON S.CustomerKey = C.CustomerKey
		INNER JOIN DBO.DimGeography AS G ON C.GeographyKey = G.GeographyKey
GROUP BY G.City
ORDER BY SUM_SELL_PER_CITY DESC



---CUSTOMER_LEVEL
SELECT CustomerKey ,
		CASE 
		WHEN Sum(SalesAmount) >= 9000 THEN 'GOLDEN'
		WHEN Sum(SalesAmount) >= 6000AND Sum(SalesAmount) < 9000 THEN 'SILVER'
		ELSE 'NORMAL'
		END AS CUSTOMER_LEVEL
FROM dbo.FactInternetSales
GROUP BY CustomerKey
GO ;

--- CHECK GOLDEN CUSTOMERS PROPERTIES FOR ONLINE SALES
DROP VIEW IF EXISTS GOLDEN_CUSTOMERS;
GO;

CREATE VIEW GOLDEN_CUSTOMERS AS

SELECT T.CustomerKey ,T.sum_sell, C.FirstName, C.LastName, C.EnglishEducation, C.EnglishOccupation, C.Gender,2026-YEAR(C.BirthDate)AS Age, C.MaritalStatus , C.TotalChildren , C.HouseOwnerFlag
FROM (SELECT CustomerKey ,Sum(SalesAmount) as sum_sell,
		CASE 
		WHEN Sum(SalesAmount) >= 9000 THEN 'GOLDEN'
		WHEN Sum(SalesAmount) >= 6000 AND Sum(SalesAmount) < 9000 THEN 'SILVER'
		ELSE 'NORMAL'
		END AS CUSTOMER_LEVEL
		FROM dbo.FactInternetSales
		GROUP BY CustomerKey) AS T INNER JOIN DBO.DimCustomer AS C ON T.CustomerKey = C.CustomerKey
WHERE T.CUSTOMER_LEVEL = 'GOLDEN'


---average per city and customers

SELECT g.City , AVG(t.sum_sell) AS avg_sell_city
FROM (SELECT CustomerKey , SUM(SalesAmount) as sum_sell FROM dbo.FactInternetSales GROUP BY CustomerKey) as t INNER JOIN dbo.DimCustomer as c 
		on c.CustomerKey = t.CustomerKey
		INNER JOIN dbo.DimGeography as g on g.GeographyKey = c.GeographyKey

GROUP BY G.City



--CHECK CITY BY CUSTOMERS
DROP VIEW IF EXISTS CUSTOMERS_SALES_BY_CITY;
GO;

CREATE VIEW CUSTOMERS_SALES_BY_CITY AS
SELECT S.CustomerKey, G.City, AVG(S.SalesAmount) AS Total_shop
FROM DBO.FactInternetSales AS S INNER JOIN DBO.DimCustomer AS C ON S.CustomerKey = C.CustomerKey
		INNER JOIN DBO.DimGeography AS G ON C.GeographyKey = G.GeographyKey
GROUP BY S.CustomerKey , G.City
GO;

---connect to category and category benefits
DROP VIEW IF EXISTS PRODUCT_CATEGORY_BENEFIT
GO;

CREATE VIEW PRODUCT_CATEGORY_BENEFIT AS 
SELECT pc.EnglishProductCategoryName, SUM(s.SalesAmount - s.TotalProductCost) as benefit
FROM dbo.FactInternetSales as s INNER JOIN dbo.DimProduct as p on s.ProductKey = p.ProductKey
		INNER JOIN dbo.DimProductSubcategory as ps on p.ProductSubcategoryKey = ps.ProductSubcategoryKey
		INNER JOIN dbo.DimProductCategory as pc on pc.ProductCategoryKey = ps.ProductCategoryKey
GROUP BY pc.EnglishProductCategoryName



--- analys subcategory benefit
DROP VIEW IF EXISTS PRODUCT_SUBCATEGORY_BENEFIT
GO;

CREATE VIEW PRODUCT_SUBCATEGORY_BENEFIT AS 
SELECT ps.EnglishProductSubcategoryName , SUM(s.SalesAmount - s.TotalProductCost) as benefit
FROM dbo.FactInternetSales as s INNER JOIN dbo.DimProduct as p on s.ProductKey = p.ProductKey
		INNER JOIN dbo.DimProductSubcategory as ps on p.ProductSubcategoryKey = ps.ProductSubcategoryKey
GROUP BY ps.EnglishProductSubcategoryName


---- ANALYS ORDER QUANTITY AND SALES AMOUNT PER ORDERS
DROP VIEW IF EXISTS QUANTITY_SALESAMOUNT
GO;

CREATE VIEW QUANTITY_SALESAMOUNT AS
SELECT SalesOrderNumber, SUM(SalesAmount) AS SUM_SELL , SUM(OrderQuantity) AS SUM_QUANTITY
FROM dbo.FactInternetSales
GROUP BY SalesOrderNumber;
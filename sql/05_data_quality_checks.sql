-- CHECK 1 - MISSING CUSTOMER ID
SELECT COUNT(*) AS Missing_Customer_ID
FROM dbo.RetailCombined WHERE Customer_ID IS NULL;

-- Check 2 - Negative or zero quantity
SELECT COUNT(*) AS Negative_Qty
FROM dbo.RetailCombined WHERE Quantity <= 0;

-- check 3 - MISSING DESCRIPTION
SELECT COUNT(*) AS Missing_Description
FROM dbo.RetailCombined
WHERE Description IS NULL;

-- CHECK 4 - EXACT DUPLICATE ROWS
SELECT Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country,
	COUNT(*) AS ExactDupeCount
FROM dbo.RetailCombined
GROUP BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
HAVING COUNT(*) > 1;

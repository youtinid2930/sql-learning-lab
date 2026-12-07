-- Everything in this problem related to the product, the means group by product
CREATE VIEW vw_ProductSalesSummary AS
SELECT 
	P.ProductID,
	P.ProductName,
	C.CategoryName,
	P.UnitPrice AS CurrentPrice,
	COALESCE(PS.TotalQuantitySold, 0) TotalQuantitySold,
	COALESCE(PS.TotalRevenue, 0) TotalRevenue,
    COALESCE(PS.TotalOrders, 0) TotalOrders,
    PS.LastSaleDate
FROM Products AS P
LEFT JOIN Categories AS C ON C.CategoryID = P.CategoryID
LEFT JOIN ( 
	SELECT
	OI.ProductID,
    SUM(OI.Quantity) TotalQuantitySold,
	SUM(OI.Quantity * OI.UnitPrice) TotalRevenue,
	COUNT(DISTINCT(OI.OrderID)) TotalOrders,
	MAX(O.OrderDate) LastSaleDate
	FROM Orders AS O
	INNER JOIN OrderItems AS OI ON O.OrderID = OI.OrderID
	WHERE O.Status = 'Completed'
	GROUP BY OI.ProductID
	) AS PS ON PS.ProductID = P.ProductID;
GO


SELECT * FROM vw_ProductSalesSummary
ORDER BY ProductName;
GO
-- Calculate Monthly Revenue For each customer
WITH MonthlyRevenue AS (
	SELECT
		C.CustomerID,
		SUM(OI.Quantity * OI.UnitPrice) AS MonthlyRevenue,
		DATEFROMPARTS(YEAR(O.OrderDate),MONTH(O.OrderDate),1) SalesMonth
	FROM Customers c
	INNER JOIN Orders O ON C.CustomerID = O.CustomerID
	INNER JOIN OrderItems OI ON O.OrderID = OI.OrderID 
	WHERE O.Status = 'Completed'
	GROUP BY C.CustomerID, DATEFROMPARTS(YEAR(O.OrderDate),MONTH(O.OrderDate), 1)
)
-- Customers that have at least two month
, QualifiedCustomers AS (
	SELECT 
		CustomerID
	FROM MonthlyRevenue 
	GROUP BY CustomerID
	HAVING COUNT(*) >= 2
)
-- Present the Overall Evolution
, MonthlyRevenueEvolution AS (
	SELECT
		C.CustomerID,
		C.FullName CustomerName,
		MR.SalesMonth,
		MR.MonthlyRevenue,
		PMR.PreviousMonthRevenue,
	    (MR.MonthlyRevenue - PMR.PreviousMonthRevenue) RevenueDifference,
	    SUM(MR.MonthlyRevenue) OVER(PARTITION BY C.CustomerID ORDER BY MR.SalesMonth
	    								ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningTotal,
	    CASE 
	    	WHEN (MR.MonthlyRevenue - PMR.PreviousMonthRevenue) > 0 THEN 'Increasing'
	    	WHEN (MR.MonthlyRevenue - PMR.PreviousMonthRevenue) < 0 THEN 'Decreasing'
	    	ELSE 'Stable'
	    END AS RevenueTrend
	FROM Customers C
	INNER JOIN MonthlyRevenue MR ON C.CustomerID = MR.CustomerID
	INNER JOIN QualifiedCustomers QC ON C.CustomerID = QC.CustomerID
	INNER JOIN (
		SELECT
		    CustomerID,
		    SalesMonth,
			LAG(MonthlyRevenue, 1) OVER(PARTITION BY CustomerID ORDER BY SalesMonth) PreviousMonthRevenue
		FROM MonthlyRevenue
		) AS PMR ON C.CustomerID = PMR.CustomerID AND MR.SalesMonth = PMR.SalesMonth
)
-- Output: Only Increasing, Sorted with customers and months
SELECT 
*
FROM MonthlyRevenueEvolution
WHERE RevenueTrend = 'Increasing'
ORDER BY CustomerID, SalesMonth
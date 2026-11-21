# Problem 05 — Monthly Revenue Evolution

## What to Do

- Calculate monthly revenue per customer using `GROUP BY`.
- Use `DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)` to group orders by calendar month.
- Filter completed orders before aggregation.
- Use a separate aggregation to identify customers with at least two recorded sales months.
- Use `LAG()` with `PARTITION BY CustomerID` to retrieve the previous recorded month's revenue.
- Join the `LAG()` result using both `CustomerID` and `SalesMonth`.
- Use `SUM() OVER()` to calculate cumulative revenue.
- Partition window functions by customer to keep calculations independent.
- Use `CASE` to classify revenue evolution.
- Filter increasing months in the outer query, after calculating the trend.

## What to Avoid

- Don't count orders to determine the number of recorded sales months.
- Don't use `HAVING COUNT(*) >= 2` inside the monthly aggregation.
- Don't forget `PARTITION BY CustomerID` in window functions.
- Don't join monthly results using only `CustomerID`; include `SalesMonth`.
- Don't confuse the previous recorded sales month with the previous calendar month.
- Don't calculate running totals without specifying the correct partition and ordering.
- Don't filter window-function results in the same query-level `WHERE` clause.
- Don't replace `NULL` from the first `LAG()` result with zero unless the business requirement calls for it.

## Key Reminders

- **Aggregate first, apply window functions second, filter last.**
- `LAG()` retrieves a value from the previous row within an ordered partition.
- `SUM() OVER()` calculates cumulative values without grouping away individual rows.
- `COUNT(*)` on monthly revenue records counts recorded sales months.
- A JOIN using multiple columns can match records at the correct level of detail.

## Important Distinction

`MonthlyRevenue` has one row per customer per month.

Therefore:
- `COUNT(*)` grouped by `CustomerID` = number of recorded sales months.
- `COUNT(*)` inside the monthly aggregation = number of joined order-item rows, not number of months.
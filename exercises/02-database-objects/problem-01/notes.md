# Problem 01 — Product Sales Summary

## What to Do

- Identify the report's grain before writing the query: one row per product.
- Use `Products` as the main table to preserve all products.
- Aggregate completed sales data in a derived table, grouped by `ProductID`.
- Join the aggregated results to `Products` using `LEFT JOIN`.
- Use `SUM(Quantity)` to calculate total quantity sold.
- Calculate revenue using the historical price stored in `OrderItems.UnitPrice`.
- Use `COUNT(DISTINCT OrderID)` to count unique completed orders.
- Use `MAX(OrderDate)` to retrieve the last completed sale date.
- Apply `COALESCE()` in the outer query to replace `NULL` numerical results with zero for products without sales.
- Use `Products.ProductID` in the final result, not the nullable `ProductID` from the derived table.
- Apply `ORDER BY ProductName` when querying the view, not inside the view definition.

## What to Avoid

- Don't use `INNER JOIN` between `Products` and sales data when products without sales must be included.
- Don't put `WHERE O.Status = 'Completed'` in the outer query after a `LEFT JOIN`; it can eliminate products without matching sales.
- Don't calculate revenue using the current product price.
- Don't forget to filter completed orders inside the sales aggregation.
- Don't count order-item rows instead of distinct orders.
- Don't aggregate at the wrong level of detail: the sales aggregation must be grouped by `ProductID`.
- Don't apply `COALESCE()` only inside the derived table: products with no matching aggregate row still receive `NULL` after the `LEFT JOIN`.
- Don't replace `NULL` dates with zero or an arbitrary date.
- Don't assume a view guarantees the order of its returned rows.

## Key Reminders

- **Identify the grain before choosing the `GROUP BY`.**
- A derived table can aggregate data before joining it to another table.
- `LEFT JOIN` preserves unmatched rows from the left table.
- A `WHERE` condition on the right-side table can unintentionally eliminate unmatched rows.
- `COALESCE()` must handle `NULL` values produced by the outer `LEFT JOIN`.
- `MAX()` can retrieve the latest date.
- `COUNT(DISTINCT ...)` counts unique values.
- A view stores a query definition; apply sorting when selecting from it.
- Validate the result: the view should have the same number of rows as `Products`, with no duplicate `ProductID`.

## Important Distinction

- `Products.UnitPrice` represents the current product price.
- `OrderItems.UnitPrice` represents the price at the time of purchase.
- A `LEFT JOIN` to the aggregated sales data produces `NULL` values when a product has no completed sales.
- `COALESCE()` in the outer `SELECT` converts those missing numerical results to zero, while `LastSaleDate` correctly remains `NULL`.

Use the historical price when calculating past sales revenue.
# Problem 1 — Product Sales Summary

**Level:** Intermediate  
**Topics:** Views + Joins + Aggregation + Subquery

## Problem Description

Management wants to analyze the sales performance of each product.

Create a reusable database view that provides sales statistics for every product, including products that have never been sold.

## Expected Columns

| Column | Description |
|---|---|
| ProductID | Product identifier |
| ProductName | Product name |
| CategoryName | Product category |
| CurrentPrice | Current product price |
| TotalQuantitySold | Total quantity sold |
| TotalRevenue | Total sales revenue |
| TotalOrders | Number of distinct completed orders containing the product |
| LastSaleDate | Date of the most recent completed sale |

## Requirements

1. Consider completed orders only.
2. Include all products, even those without completed sales.
3. Calculate total quantity sold for each product.
4. Calculate total revenue using `OrderItems.UnitPrice`, not `Products.UnitPrice`.
5. Count distinct completed orders containing each product.
6. Retrieve the date of the most recent completed sale.
7. Return `0` for quantity, revenue, and order count when a product has no completed sales.
8. Return `NULL` for `LastSaleDate` when a product has no completed sales.
9. Return exactly one row per product.
10. Sort results by product name.

## Objective

Create a view named `vw_ProductSalesSummary` that provides a reusable overview of product sales performance.
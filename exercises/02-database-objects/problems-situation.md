# Database Setup

We'll use a new e-commerce management database.

## Why E-commerce Management?

Because it provides realistic relationships between products, suppliers, customers, orders, and warehouses, with enough data to practice:

- Views
- Temporary Tables
- Stored Procedures
- Parameters
- Transactions
- Error Handling
- Database Objects

## Database Schema

We'll work with ten tables:

| Table | Purpose |
|---|---|
| Categories | Product categories |
| Products | Product catalog |
| Suppliers | Supplier information |
| ProductSuppliers | Products supplied by suppliers |
| Customers | Customer information |
| Orders | Customer orders and statuses |
| OrderItems | Products, quantities, and purchase prices |
| Warehouses | Warehouse information |
| Inventory | Current stock per product and warehouse |
| StockMovements | Historical stock movements |

## Relationships

- One category can contain multiple products.
- One product can have multiple suppliers.
- One supplier can provide multiple products.
- One customer can have multiple orders.
- One order can contain multiple products.
- One product can appear in multiple orders.
- One warehouse can store multiple products.
- One product can be stored in multiple warehouses.
- One product can have multiple stock movements.
- One warehouse can have multiple stock movements.

## Database Relationships Overview

- `Categories` → `Products` (One-to-Many)
- `Products` ↔ `Suppliers` (Many-to-Many through `ProductSuppliers`)
- `Customers` → `Orders` (One-to-Many)
- `Orders` → `OrderItems` (One-to-Many)
- `Products` → `OrderItems` (One-to-Many)
- `Products` ↔ `Warehouses` (Many-to-Many through `Inventory`)
- `Products` → `StockMovements` (One-to-Many)
- `Warehouses` → `StockMovements` (One-to-Many)

The `OrderItems`, `ProductSuppliers`, and `Inventory` tables act as junction tables implementing Many-to-Many relationships.

The `Inventory` table uses a composite primary key (`ProductID`, `WarehouseID`) to ensure that each product has only one inventory record per warehouse.

Run the `setup.sql` complete script in SQL Server.

/*
    Module 02 — Database Objects
    Database: SQLEcommerceManagement02
    SQL Server / T-SQL

    WARNING:
    This script drops and recreates the database if it already exists.
*/

USE master;
GO

IF DB_ID(N'SQLEcommerceManagement02') IS NOT NULL
BEGIN
    ALTER DATABASE SQLEcommerceManagement02
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE SQLEcommerceManagement02;
END;
GO

CREATE DATABASE SQLEcommerceManagement02;
GO

USE SQLEcommerceManagement02;
GO

/* =========================================================
   1. PRODUCT MANAGEMENT
   ========================================================= */

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(500)
);
GO

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    SKU NVARCHAR(50) NOT NULL UNIQUE,
    ProductName NVARCHAR(150) NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID),

    CONSTRAINT CK_Products_UnitPrice
        CHECK (UnitPrice >= 0)
);
GO

CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(150) NOT NULL,
    Email NVARCHAR(150) UNIQUE,
    Phone NVARCHAR(30),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE ProductSuppliers (
    ProductID INT NOT NULL,
    SupplierID INT NOT NULL,
    SupplierProductCode NVARCHAR(100),
    SupplyPrice DECIMAL(12,2) NOT NULL,
    IsPreferred BIT NOT NULL DEFAULT 0,

    CONSTRAINT PK_ProductSuppliers
        PRIMARY KEY (ProductID, SupplierID),

    CONSTRAINT FK_ProductSuppliers_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_ProductSuppliers_Suppliers
        FOREIGN KEY (SupplierID)
        REFERENCES Suppliers(SupplierID),

    CONSTRAINT CK_ProductSuppliers_SupplyPrice
        CHECK (SupplyPrice >= 0)
);
GO

/* =========================================================
   2. CUSTOMER AND SALES MANAGEMENT
   ========================================================= */

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(150) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    Phone NVARCHAR(30),
    City NVARCHAR(100),
    RegistrationDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE)
);
GO

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Pending',

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT CK_Orders_Status
        CHECK (Status IN ('Pending', 'Processing', 'Completed', 'Cancelled'))
);
GO

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT CK_OrderItems_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_OrderItems_UnitPrice
        CHECK (UnitPrice >= 0)
);
GO

/* =========================================================
   3. WAREHOUSE AND INVENTORY MANAGEMENT
   ========================================================= */

CREATE TABLE Warehouses (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName NVARCHAR(150) NOT NULL UNIQUE,
    City NVARCHAR(100) NOT NULL,
    Address NVARCHAR(250)
);
GO

CREATE TABLE Inventory (
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    QuantityOnHand INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 10,
    LastUpdated DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Inventory
        PRIMARY KEY (ProductID, WarehouseID),

    CONSTRAINT FK_Inventory_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_Inventory_Warehouses
        FOREIGN KEY (WarehouseID)
        REFERENCES Warehouses(WarehouseID),

    CONSTRAINT CK_Inventory_QuantityOnHand
        CHECK (QuantityOnHand >= 0),

    CONSTRAINT CK_Inventory_ReorderLevel
        CHECK (ReorderLevel >= 0)
);
GO

CREATE TABLE StockMovements (
    MovementID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    MovementType NVARCHAR(20) NOT NULL,
    Quantity INT NOT NULL,
    MovementDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Reference NVARCHAR(100),
    Notes NVARCHAR(500),

    CONSTRAINT FK_StockMovements_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_StockMovements_Warehouses
        FOREIGN KEY (WarehouseID)
        REFERENCES Warehouses(WarehouseID),

    CONSTRAINT CK_StockMovements_Type
        CHECK (MovementType IN ('IN', 'OUT', 'ADJUSTMENT')),

    CONSTRAINT CK_StockMovements_Quantity
        CHECK (
            (MovementType IN ('IN', 'OUT') AND Quantity > 0)
            OR
            (MovementType = 'ADJUSTMENT' AND Quantity <> 0)
        )
);
GO

/* =========================================================
   4. SAMPLE DATA
   ========================================================= */

/* Categories */

INSERT INTO Categories (CategoryName, Description)
VALUES
    ('Electronics', 'Electronic devices and equipment'),
    ('Computers', 'Computers and computer components'),
    ('Accessories', 'Computer and electronic accessories'),
    ('Office Equipment', 'Equipment for offices');
GO

/* Products */

INSERT INTO Products (CategoryID, SKU, ProductName, UnitPrice, IsActive)
VALUES
    (1, 'ELEC-001', 'Smartphone X', 4500.00, 1),
    (1, 'ELEC-002', 'Wireless Headphones', 850.00, 1),
    (1, 'ELEC-003', 'Smart Watch', 1200.00, 1),
    (2, 'COMP-001', 'Laptop Pro 15', 12500.00, 1),
    (2, 'COMP-002', 'Mechanical Keyboard', 650.00, 1),
    (2, 'COMP-003', 'Gaming Monitor', 3200.00, 1),
    (3, 'ACCS-001', 'Wireless Mouse', 250.00, 1),
    (3, 'ACCS-002', 'USB-C Hub', 400.00, 1),
    (4, 'OFFC-001', 'Laser Printer', 2100.00, 1),
    (4, 'OFFC-002', 'Office Chair', 1800.00, 1);
GO

/* Suppliers */

INSERT INTO Suppliers (SupplierName, Email, Phone)
VALUES
    ('Tech Distribution', 'contact@techdist.example', '0600000001'),
    ('Global Electronics', 'sales@globalelec.example', '0600000002'),
    ('Office Solutions', 'info@officesolutions.example', '0600000003');
GO

/* Product-Supplier relationships */

INSERT INTO ProductSuppliers
    (ProductID, SupplierID, SupplierProductCode, SupplyPrice, IsPreferred)
VALUES
    (1, 1, 'TD-SM-X', 3900.00, 1),
    (1, 2, 'GE-SM-X', 4000.00, 0),
    (2, 1, 'TD-WH-01', 650.00, 1),
    (2, 2, 'GE-WH-01', 680.00, 0),
    (3, 2, 'GE-SW-01', 900.00, 1),
    (4, 1, 'TD-LP-15', 10800.00, 1),
    (4, 2, 'GE-LP-15', 11000.00, 0),
    (5, 1, 'TD-KB-01', 450.00, 1),
    (6, 2, 'GE-MON-01', 2700.00, 1),
    (7, 1, 'TD-MOU-01', 150.00, 1),
    (8, 2, 'GE-HUB-01', 280.00, 1),
    (9, 3, 'OS-PR-01', 1750.00, 1),
    (10, 3, 'OS-CH-01', 1400.00, 1);
GO

/* Customers */

INSERT INTO Customers (FullName, Email, Phone, City, RegistrationDate)
VALUES
    ('Ahmed Benali', 'ahmed@example.com', '0611111111', 'Agadir', '2025-01-10'),
    ('Sara Amrani', 'sara@example.com', '0622222222', 'Casablanca', '2025-02-15'),
    ('Yassine Alaoui', 'yassine@example.com', '0633333333', 'Marrakech', '2025-03-20'),
    ('Salma Idrissi', 'salma@example.com', '0644444444', 'Rabat', '2025-04-05'),
    ('Omar Tazi', 'omar@example.com', '0655555555', 'Fes', '2025-05-12'),
    ('Nadia Karim', 'nadia@example.com', '0666666666', 'Tangier', '2025-06-18'),
    ('Hamza Fassi', 'hamza@example.com', '0677777777', 'Oujda', '2025-07-22'),
    ('Imane Saidi', 'imane@example.com', '0688888888', 'Agadir', '2025-08-30');
GO

/* Orders */

INSERT INTO Orders (CustomerID, OrderDate, Status)
VALUES
    (1, '2025-01-15', 'Completed'),
    (1, '2025-02-10', 'Completed'),
    (1, '2025-03-05', 'Pending'),
    (2, '2025-01-20', 'Completed'),
    (2, '2025-03-12', 'Completed'),
    (3, '2025-02-01', 'Cancelled'),
    (3, '2025-02-18', 'Completed'),
    (4, '2025-01-25', 'Completed'),
    (4, '2025-02-25', 'Processing'),
    (5, '2025-03-01', 'Completed'),
    (5, '2025-04-10', 'Completed'),
    (6, '2025-02-14', 'Pending'),
    (6, '2025-03-20', 'Completed'),
    (7, '2025-01-30', 'Completed'),
    (7, '2025-04-15', 'Cancelled'),
    (2, '2025-04-20', 'Completed'),
    (5, '2025-05-05', 'Completed');
GO

/* Order items
   UnitPrice represents the price at the time of purchase,
   not necessarily the product's current price.
*/

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
VALUES
    (1, 1, 1, 4500.00),
    (1, 7, 2, 250.00),
    (2, 2, 1, 850.00),
    (2, 8, 1, 400.00),
    (3, 3, 1, 1200.00),
    (4, 4, 1, 12500.00),
    (4, 5, 1, 650.00),
    (5, 6, 1, 3200.00),
    (5, 7, 2, 250.00),
    (6, 1, 1, 4500.00),
    (7, 2, 2, 850.00),
    (7, 8, 1, 400.00),
    (8, 9, 1, 2100.00),
    (8, 10, 1, 1800.00),
    (9, 5, 2, 650.00),
    (10, 4, 1, 12500.00),
    (10, 7, 1, 250.00),
    (11, 1, 1, 4500.00),
    (11, 3, 1, 1200.00),
    (12, 2, 1, 850.00),
    (13, 6, 2, 3200.00),
    (13, 8, 2, 400.00),
    (14, 7, 3, 250.00),
    (14, 5, 1, 650.00),
    (15, 9, 1, 2100.00),
    (16, 4, 1, 12500.00),
    (16, 2, 1, 850.00),
    (17, 10, 2, 1800.00),
    (17, 8, 1, 400.00);
GO

/* Warehouses */

INSERT INTO Warehouses (WarehouseName, City, Address)
VALUES
    ('Central Warehouse', 'Casablanca', 'Industrial Zone, Casablanca'),
    ('Southern Warehouse', 'Agadir', 'Industrial Zone, Agadir'),
    ('Northern Warehouse', 'Tangier', 'Industrial Zone, Tangier');
GO

/* Inventory */

INSERT INTO Inventory
    (ProductID, WarehouseID, QuantityOnHand, ReorderLevel)
VALUES
    (1, 1, 20, 5),
    (1, 2, 10, 5),
    (2, 1, 35, 10),
    (2, 2, 15, 5),
    (3, 1, 8, 10),
    (3, 2, 12, 5),
    (4, 1, 6, 3),
    (4, 3, 4, 2),
    (5, 1, 40, 10),
    (5, 2, 20, 5),
    (6, 1, 5, 5),
    (6, 3, 8, 3),
    (7, 1, 60, 15),
    (7, 2, 25, 10),
    (8, 1, 30, 10),
    (8, 2, 15, 5),
    (9, 1, 7, 5),
    (9, 3, 5, 3),
    (10, 1, 12, 5),
    (10, 2, 6, 3);
GO

/* Stock movements
   IN and OUT quantities are positive.
   ADJUSTMENT quantities can be positive or negative.
*/

INSERT INTO StockMovements
    (ProductID, WarehouseID, MovementType, Quantity, MovementDate, Reference, Notes)
VALUES
    (1, 1, 'IN', 25, '2025-01-02', 'PO-001', 'Initial stock receipt'),
    (1, 1, 'OUT', 5, '2025-01-15', 'SO-001', 'Stock issued'),
    (1, 2, 'IN', 10, '2025-01-03', 'PO-002', 'Initial stock receipt'),

    (2, 1, 'IN', 40, '2025-01-04', 'PO-003', 'Initial stock receipt'),
    (2, 1, 'OUT', 5, '2025-02-10', 'SO-002', 'Stock issued'),
    (2, 2, 'IN', 15, '2025-01-05', 'PO-004', 'Initial stock receipt'),

    (3, 1, 'IN', 10, '2025-01-06', 'PO-005', 'Initial stock receipt'),
    (3, 1, 'OUT', 2, '2025-02-01', 'SO-003', 'Stock issued'),
    (3, 2, 'IN', 12, '2025-01-07', 'PO-006', 'Initial stock receipt'),

    (4, 1, 'IN', 8, '2025-01-08', 'PO-007', 'Initial stock receipt'),
    (4, 1, 'OUT', 2, '2025-03-01', 'SO-004', 'Stock issued'),
    (4, 3, 'IN', 4, '2025-01-09', 'PO-008', 'Initial stock receipt'),

    (5, 1, 'IN', 45, '2025-01-10', 'PO-009', 'Initial stock receipt'),
    (5, 1, 'OUT', 5, '2025-02-25', 'SO-005', 'Stock issued'),
    (5, 2, 'IN', 20, '2025-01-11', 'PO-010', 'Initial stock receipt'),

    (6, 1, 'IN', 7, '2025-01-12', 'PO-011', 'Initial stock receipt'),
    (6, 1, 'OUT', 2, '2025-03-20', 'SO-006', 'Stock issued'),
    (6, 3, 'IN', 8, '2025-01-13', 'PO-012', 'Initial stock receipt'),

    (7, 1, 'IN', 65, '2025-01-14', 'PO-013', 'Initial stock receipt'),
    (7, 1, 'OUT', 5, '2025-01-30', 'SO-007', 'Stock issued'),
    (7, 2, 'IN', 25, '2025-01-15', 'PO-014', 'Initial stock receipt'),

    (8, 1, 'IN', 30, '2025-01-16', 'PO-015', 'Initial stock receipt'),
    (8, 2, 'IN', 15, '2025-01-17', 'PO-016', 'Initial stock receipt'),

    (9, 1, 'IN', 7, '2025-01-18', 'PO-017', 'Initial stock receipt'),
    (9, 3, 'IN', 5, '2025-01-19', 'PO-018', 'Initial stock receipt'),

    (10, 1, 'IN', 12, '2025-01-20', 'PO-019', 'Initial stock receipt'),
    (10, 2, 'IN', 6, '2025-01-21', 'PO-020', 'Initial stock receipt'),

    (3, 1, 'ADJUSTMENT', -2, '2025-03-15', 'ADJ-001', 'Damaged stock adjustment');
GO

/* =========================================================
   5. BASIC VALIDATION
   ========================================================= */

SELECT 'Categories' AS TableName, COUNT(*) AS TotalRows FROM Categories
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Suppliers', COUNT(*) FROM Suppliers
UNION ALL
SELECT 'ProductSuppliers', COUNT(*) FROM ProductSuppliers
UNION ALL
SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'OrderItems', COUNT(*) FROM OrderItems
UNION ALL
SELECT 'Warehouses', COUNT(*) FROM Warehouses
UNION ALL
SELECT 'Inventory', COUNT(*) FROM Inventory
UNION ALL
SELECT 'StockMovements', COUNT(*) FROM StockMovements;
GO

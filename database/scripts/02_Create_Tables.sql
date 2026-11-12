
/*
==================================================
PROJECT: JESSY - ONLINE PET SHOP
FILE: 02_Create_Tables.sql
DBMS: Microsoft SQL Server
==================================================
*/

USE JessyPetShop;
GO

/* ================================================
   1. USERS
   Stores customer and administrator accounts.
================================================ */

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Phone NVARCHAR(20),
    UserRole NVARCHAR(20) NOT NULL DEFAULT 'Customer',
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT UQ_Users_Email UNIQUE (Email),

    CONSTRAINT CK_Users_Role
        CHECK (UserRole IN ('Customer', 'Admin'))
);
GO

/* ================================================
   2. ADDRESSES
   One user can have multiple delivery addresses.
================================================ */

CREATE TABLE Addresses (
    AddressID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    Country NVARCHAR(100) NOT NULL,
    City NVARCHAR(100) NOT NULL,
    Street NVARCHAR(150) NOT NULL,
    Building NVARCHAR(30),
    Apartment NVARCHAR(30),
    PostalCode NVARCHAR(20),
    IsDefault BIT NOT NULL DEFAULT 0,

    CONSTRAINT FK_Addresses_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID)
        ON DELETE CASCADE
);
GO

/* ================================================
   3. CATEGORIES
   Supports parent and subcategories.
================================================ */

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    ParentCategoryID INT NULL,
    CategoryName NVARCHAR(100) NOT NULL,
    Slug NVARCHAR(120) NOT NULL,
    Description NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT UQ_Categories_Slug UNIQUE (Slug),

    CONSTRAINT FK_Categories_Parent
        FOREIGN KEY (ParentCategoryID)
        REFERENCES Categories(CategoryID)
);
GO

/* ================================================
   4. PRODUCTS
   Stores all products available in Jessy.
================================================ */

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(150) NOT NULL,
    Slug NVARCHAR(180) NOT NULL,
    SKU NVARCHAR(50) NOT NULL,
    Description NVARCHAR(MAX),
    PetType NVARCHAR(20) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    DiscountPrice DECIMAL(10,2) NULL,
    StockQuantity INT NOT NULL DEFAULT 0,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT UQ_Products_Slug UNIQUE (Slug),
    CONSTRAINT UQ_Products_SKU UNIQUE (SKU),

    CONSTRAINT CK_Products_PetType
        CHECK (PetType IN ('Dog', 'Cat', 'Both')),

    CONSTRAINT CK_Products_Price
        CHECK (Price >= 0),

    CONSTRAINT CK_Products_Discount
        CHECK (
            DiscountPrice IS NULL
            OR (
                DiscountPrice >= 0
                AND DiscountPrice < Price
            )
        ),

    CONSTRAINT CK_Products_Stock
        CHECK (StockQuantity >= 0)
);
GO

/* ================================================
   5. PRODUCT_CATEGORIES
   Many-to-many relationship between products
   and categories.
================================================ */

CREATE TABLE ProductCategories (
    ProductID INT NOT NULL,
    CategoryID INT NOT NULL,

    CONSTRAINT PK_ProductCategories
        PRIMARY KEY (ProductID, CategoryID),

    CONSTRAINT FK_ProductCategories_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
        ON DELETE CASCADE,

    CONSTRAINT FK_ProductCategories_Categories
        FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
        ON DELETE CASCADE
);
GO

/* ================================================
   6. PRODUCT_IMAGES
   One product can have multiple images.
================================================ */

CREATE TABLE ProductImages (
    ImageID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    ImageURL NVARCHAR(500) NOT NULL,
    IsMainImage BIT NOT NULL DEFAULT 0,
    DisplayOrder INT NOT NULL DEFAULT 0,

    CONSTRAINT FK_ProductImages_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
        ON DELETE CASCADE
);
GO

-- Only one main image per product
CREATE UNIQUE INDEX UX_ProductImages_Main
ON ProductImages(ProductID)
WHERE IsMainImage = 1;
GO




/* ================================================
   7. CARTS
================================================ */

CREATE TABLE Carts (
    CartID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    CartStatus NVARCHAR(20) NOT NULL DEFAULT 'Active',
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Carts_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID)
        ON DELETE CASCADE,

    CONSTRAINT CK_Carts_Status
        CHECK (CartStatus IN ('Active', 'Converted', 'Abandoned'))
);
GO

CREATE UNIQUE INDEX UX_Carts_ActiveUser
ON Carts(UserID)
WHERE CartStatus = 'Active';
GO

/* ================================================
   8. CART_ITEMS
================================================ */

CREATE TABLE CartItems (
    CartItemID INT IDENTITY(1,1) PRIMARY KEY,
    CartID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 1,

    CONSTRAINT FK_CartItems_Carts
        FOREIGN KEY (CartID)
        REFERENCES Carts(CartID)
        ON DELETE CASCADE,

    CONSTRAINT FK_CartItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_CartItems_Product
        UNIQUE (CartID, ProductID),

    CONSTRAINT CK_CartItems_Quantity
        CHECK (Quantity > 0)
);
GO

/* ================================================
   9. WISHLISTS
================================================ */

CREATE TABLE Wishlists (
    WishlistID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL UNIQUE,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Wishlists_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID)
        ON DELETE CASCADE
);
GO

/* ================================================
   10. WISHLIST_ITEMS
================================================ */

CREATE TABLE WishlistItems (
    WishlistItemID INT IDENTITY(1,1) PRIMARY KEY,
    WishlistID INT NOT NULL,
    ProductID INT NOT NULL,
    AddedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_WishlistItems_Wishlists
        FOREIGN KEY (WishlistID)
        REFERENCES Wishlists(WishlistID)
        ON DELETE CASCADE,

    CONSTRAINT FK_WishlistItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_WishlistItems_Product
        UNIQUE (WishlistID, ProductID)
);
GO

/* ================================================
   11. ORDERS
================================================ */

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ShippingAddressID INT NULL,

    OrderStatus NVARCHAR(25) NOT NULL DEFAULT 'Pending',

    -- Address snapshot
    ShippingCountry NVARCHAR(100) NOT NULL,
    ShippingCity NVARCHAR(100) NOT NULL,
    ShippingStreet NVARCHAR(150) NOT NULL,
    ShippingBuilding NVARCHAR(30),
    ShippingApartment NVARCHAR(30),
    ShippingPostalCode NVARCHAR(20),

    Subtotal DECIMAL(10,2) NOT NULL,
    ShippingFee DECIMAL(10,2) NOT NULL DEFAULT 0,
    DiscountAmount DECIMAL(10,2) NOT NULL DEFAULT 0,
    TotalAmount DECIMAL(10,2) NOT NULL,

    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Orders_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_Orders_Addresses
        FOREIGN KEY (ShippingAddressID)
        REFERENCES Addresses(AddressID)
        ON DELETE SET NULL,

    CONSTRAINT CK_Orders_Status
        CHECK (
            OrderStatus IN (
                'Pending', 'Confirmed', 'Processing',
                'Shipped', 'Delivered', 'Cancelled'
            )
        ),

    CONSTRAINT CK_Orders_Amounts
        CHECK (
            Subtotal >= 0
            AND ShippingFee >= 0
            AND DiscountAmount >= 0
            AND DiscountAmount <= Subtotal
            AND TotalAmount = Subtotal + ShippingFee - DiscountAmount
        )
);
GO

/* ================================================
   12. ORDER_ITEMS
================================================ */

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NULL,

    ProductName NVARCHAR(150) NOT NULL,
    SKU NVARCHAR(50) NOT NULL,

    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,

    LineTotal AS (Quantity * UnitPrice) PERSISTED,

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
        ON DELETE CASCADE,

    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
        ON DELETE SET NULL,

    CONSTRAINT CK_OrderItems_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_OrderItems_Price
        CHECK (UnitPrice >= 0)
);
GO

/* ================================================
   13. ORDER_STATUS_HISTORY
================================================ */

CREATE TABLE OrderStatusHistory (
    HistoryID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    PreviousStatus NVARCHAR(25) NULL,
    NewStatus NVARCHAR(25) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Note NVARCHAR(500),

    CONSTRAINT FK_OrderStatusHistory_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
        ON DELETE CASCADE
);
GO

/* ================================================
   14. PAYMENTS
================================================ */

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    Amount DECIMAL(10,2) NOT NULL,
    TransactionReference NVARCHAR(255),
    PaidAt DATETIME2 NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Payments_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT CK_Payments_Method
        CHECK (
            PaymentMethod IN ('Card', 'PayPal', 'CashOnDelivery')
        ),

    CONSTRAINT CK_Payments_Status
        CHECK (
            PaymentStatus IN ('Pending', 'Completed', 'Failed', 'Refunded')
        ),

    CONSTRAINT CK_Payments_Amount
        CHECK (Amount >= 0)
);
GO

/* ================================================
   15. SHIPMENTS
================================================ */

CREATE TABLE Shipments (
    ShipmentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    Carrier NVARCHAR(100),
    TrackingNumber NVARCHAR(100),
    ShipmentStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    ShippedAt DATETIME2 NULL,
    DeliveredAt DATETIME2 NULL,

    CONSTRAINT FK_Shipments_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT CK_Shipments_Status
        CHECK (
            ShipmentStatus IN (
                'Pending', 'Preparing', 'InTransit',
                'Delivered', 'Returned'
            )
        )
);
GO

/* ================================================
   16. REVIEWS
================================================ */

CREATE TABLE Reviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Rating TINYINT NOT NULL,
    Comment NVARCHAR(1000),
    IsApproved BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Reviews_Users
        FOREIGN KEY (UserID)
        REFERENCES Users(UserID),

    CONSTRAINT FK_Reviews_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_Reviews_UserProduct
        UNIQUE (UserID, ProductID),

    CONSTRAINT CK_Reviews_Rating
        CHECK (Rating BETWEEN 1 AND 5)
);
GO

/* ================================================
   INDEXES
================================================ */

CREATE INDEX IX_Products_Name
ON Products(ProductName);

CREATE INDEX IX_Products_PetType
ON Products(PetType);

CREATE INDEX IX_Orders_UserID
ON Orders(UserID);

CREATE INDEX IX_Orders_CreatedAt
ON Orders(CreatedAt);

CREATE INDEX IX_OrderItems_OrderID
ON OrderItems(OrderID);

CREATE INDEX IX_Reviews_ProductID
ON Reviews(ProductID);

CREATE INDEX IX_Addresses_UserID
ON Addresses(UserID);
GO

PRINT 'Jessy database tables created successfully!';
GO

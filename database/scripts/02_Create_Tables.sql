
USE JessyPetShop;
GO


-- 1. USERS
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(255) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    Phone NVARCHAR(20),
    UserRole NVARCHAR(20) NOT NULL DEFAULT 'Customer',
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    CHECK (UserRole IN ('Customer', 'Admin'))
);
GO


-- 2. ADDRESSES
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

    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO


-- 3. CATEGORIES
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    ParentCategoryID INT,
    CategoryName NVARCHAR(100) NOT NULL,
    Slug NVARCHAR(120) NOT NULL UNIQUE,
    Description NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,

    FOREIGN KEY (ParentCategoryID) REFERENCES Categories(CategoryID)
);
GO


-- 4. PRODUCTS
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(150) NOT NULL,
    Slug NVARCHAR(180) NOT NULL UNIQUE,
    SKU NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(MAX),
    PetType NVARCHAR(20) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    DiscountPrice DECIMAL(10,2),
    StockQuantity INT NOT NULL DEFAULT 0,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    CHECK (PetType IN ('Dog', 'Cat', 'Both')),
    CHECK (Price >= 0),
    CHECK (DiscountPrice IS NULL OR (DiscountPrice >= 0 AND DiscountPrice < Price)),
    CHECK (StockQuantity >= 0)
);
GO


-- 5. PRODUCT CATEGORIES
CREATE TABLE ProductCategories (
    ProductID INT NOT NULL,
    CategoryID INT NOT NULL,

    PRIMARY KEY (ProductID, CategoryID),

    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO


-- 6. PRODUCT IMAGES
CREATE TABLE ProductImages (
    ImageID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    ImageURL NVARCHAR(500) NOT NULL,
    IsMainImage BIT NOT NULL DEFAULT 0,
    DisplayOrder INT NOT NULL DEFAULT 0,

    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    CHECK (DisplayOrder >= 0)
);
GO


-- 7. CARTS
CREATE TABLE Carts (
    CartID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    CartStatus NVARCHAR(20) NOT NULL DEFAULT 'Active',
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    CHECK (CartStatus IN ('Active', 'Converted', 'Abandoned'))
);
GO


-- 8. CART ITEMS
CREATE TABLE CartItems (
    CartItemID INT IDENTITY(1,1) PRIMARY KEY,
    CartID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 1,

    FOREIGN KEY (CartID) REFERENCES Carts(CartID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    UNIQUE (CartID, ProductID),
    CHECK (Quantity > 0)
);
GO


-- 9. WISHLISTS
CREATE TABLE Wishlists (
    WishlistID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL UNIQUE,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO


-- 10. WISHLIST ITEMS
CREATE TABLE WishlistItems (
    WishlistItemID INT IDENTITY(1,1) PRIMARY KEY,
    WishlistID INT NOT NULL,
    ProductID INT NOT NULL,
    AddedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (WishlistID) REFERENCES Wishlists(WishlistID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    UNIQUE (WishlistID, ProductID)
);
GO


-- 11. ORDERS
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ShippingAddressID INT,
    OrderStatus NVARCHAR(25) NOT NULL DEFAULT 'Pending',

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

    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (ShippingAddressID) REFERENCES Addresses(AddressID),

    CHECK (OrderStatus IN (
        'Pending', 'Confirmed', 'Processing',
        'Shipped', 'Delivered', 'Cancelled'
    )),
    CHECK (Subtotal >= 0),
    CHECK (ShippingFee >= 0),
    CHECK (DiscountAmount >= 0 AND DiscountAmount <= Subtotal),
    CHECK (TotalAmount = Subtotal + ShippingFee - DiscountAmount)
);
GO


-- 12. ORDER ITEMS
CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT,
    ProductName NVARCHAR(150) NOT NULL,
    SKU NVARCHAR(50) NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,

    LineTotal AS (Quantity * UnitPrice),

    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    CHECK (Quantity > 0),
    CHECK (UnitPrice >= 0)
);
GO


-- 13. ORDER STATUS HISTORY
CREATE TABLE OrderStatusHistory (
    HistoryID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    PreviousStatus NVARCHAR(25),
    NewStatus NVARCHAR(25) NOT NULL,
    ChangedAt DATETIME NOT NULL DEFAULT GETDATE(),
    Note NVARCHAR(500),

    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);
GO


-- 14. PAYMENTS
CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    Amount DECIMAL(10,2) NOT NULL,
    TransactionReference NVARCHAR(255),
    PaidAt DATETIME,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),

    CHECK (PaymentMethod IN ('Card', 'PayPal', 'CashOnDelivery')),
    CHECK (PaymentStatus IN ('Pending', 'Completed', 'Failed', 'Refunded')),
    CHECK (Amount >= 0)
);
GO


-- 15. SHIPMENTS
CREATE TABLE Shipments (
    ShipmentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    Carrier NVARCHAR(100),
    TrackingNumber NVARCHAR(100),
    ShipmentStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    ShippedAt DATETIME,
    DeliveredAt DATETIME,

    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),

    CHECK (ShipmentStatus IN (
        'Pending', 'Preparing', 'InTransit',
        'Delivered', 'Returned'
    ))
);
GO


-- 16. REVIEWS
CREATE TABLE Reviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Rating TINYINT NOT NULL,
    Comment NVARCHAR(1000),
    IsApproved BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    UNIQUE (UserID, ProductID),
    CHECK (Rating BETWEEN 1 AND 5)
);
GO


PRINT 'All 16 tables created successfully!';
GO

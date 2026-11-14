
USE JessyPetShop;
GO

-- 1. USERS
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    Phone NVARCHAR(20),
    UserRole NVARCHAR(20) NOT NULL DEFAULT 'Customer',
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

    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- 3. CATEGORIES
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500)
);
GO

-- 4. PRODUCTS
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(150) NOT NULL,
    Description NVARCHAR(MAX),
    PetType NVARCHAR(20) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT NOT NULL DEFAULT 0,

    CHECK (PetType IN ('Dog', 'Cat', 'Both')),
    CHECK (Price >= 0),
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

    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- 7. CARTS
CREATE TABLE Carts (
    CartID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (UserID) REFERENCES Users(UserID)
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

    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- 10. WISHLIST ITEMS
CREATE TABLE WishlistItems (
    WishlistItemID INT IDENTITY(1,1) PRIMARY KEY,
    WishlistID INT NOT NULL,
    ProductID INT NOT NULL,

    FOREIGN KEY (WishlistID) REFERENCES Wishlists(WishlistID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    UNIQUE (WishlistID, ProductID)
);
GO

-- 11. ORDERS
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ShippingAddressID INT NOT NULL,
    OrderStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    TotalAmount DECIMAL(10,2) NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (ShippingAddressID) REFERENCES Addresses(AddressID),

    CHECK (OrderStatus IN (
        'Pending', 'Processing', 'Shipped',
        'Delivered', 'Cancelled'
    )),
    CHECK (TotalAmount >= 0)
);
GO

-- 12. ORDER ITEMS
CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,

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
    PreviousStatus NVARCHAR(20),
    NewStatus NVARCHAR(20) NOT NULL,
    ChangedAt DATETIME NOT NULL DEFAULT GETDATE(),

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

    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),

    CHECK (PaymentMethod IN ('Card', 'PayPal', 'CashOnDelivery')),
    CHECK (PaymentStatus IN ('Pending', 'Completed', 'Failed')),
    CHECK (Amount >= 0)
);
GO

-- 15. SHIPMENTS
CREATE TABLE Shipments (
    ShipmentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    TrackingNumber NVARCHAR(100),
    ShipmentStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',

    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),

    CHECK (ShipmentStatus IN (
        'Pending', 'Preparing', 'InTransit', 'Delivered'
    ))
);
GO

-- 16. REVIEWS
CREATE TABLE Reviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Rating INT NOT NULL,
    Comment NVARCHAR(1000),

    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),

    UNIQUE (UserID, ProductID),
    CHECK (Rating BETWEEN 1 AND 5)
);
GO

PRINT 'All 16 tables created successfully!';
GO

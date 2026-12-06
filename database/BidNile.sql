
CREATE DATABASE BidNile;
GO

USE BidNile;
GO


--task2--  Create Four Schemas
CREATE SCHEMA Geography;
GO

CREATE SCHEMA Identity1;
GO

CREATE SCHEMA Inventory;
GO

CREATE SCHEMA Trading;
GO



--A. Geography Tables
CREATE TABLE Geography.Country
(
    CountryCode CHAR(2) NOT NULL,
    NameEn NVARCHAR(60) NOT NULL,
    NameAr NVARCHAR(60) NULL,
    PhoneCode VARCHAR(5) NOT NULL,

    CONSTRAINT PK_Country
        PRIMARY KEY (CountryCode),

    CONSTRAINT CK_Country_Code
        CHECK (CountryCode IN ('EG', 'SA', 'AE'))
);
GO

CREATE TABLE Geography.City
(
    CityId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(60) NOT NULL,
    CountryCode CHAR(2) NOT NULL,

    CONSTRAINT PK_City
        PRIMARY KEY (CityId),

    CONSTRAINT UQ_City_Name_Country
        UNIQUE (Name, CountryCode)
);
GO


--B. Identity Tables
CREATE TABLE Identity1.Member
(
    MemberId UNIQUEIDENTIFIER NOT NULL
        CONSTRAINT DF_Member_Id DEFAULT NEWID(),

    FullName NVARCHAR(100) NOT NULL,
    Email VARCHAR(254) NOT NULL,
    Mobile VARCHAR(16) NOT NULL,
    NationalId VARCHAR(20) NOT NULL,
    BirthDate DATE NOT NULL,

    IsVerified BIT NOT NULL
        CONSTRAINT DF_Member_IsVerified DEFAULT 0,

    RegisteredAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Member_RegisteredAt DEFAULT SYSDATETIME(),

    CityId INT NOT NULL,
    InvitedByMemberId UNIQUEIDENTIFIER NULL,

    CONSTRAINT PK_Member PRIMARY KEY (MemberId),

    CONSTRAINT UQ_Member_Email UNIQUE (Email),

    CONSTRAINT UQ_Member_NationalId UNIQUE (NationalId),

    CONSTRAINT CK_Member_BirthDate
        CHECK (BirthDate <= DATEADD(YEAR, -18, CONVERT(DATE, GETDATE())))
);
GO




CREATE TABLE Identity1.Wallet
(
    MemberId UNIQUEIDENTIFIER NOT NULL,

    Balance DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Wallet_Balance DEFAULT 0,

    HeldAmount DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Wallet_HeldAmount DEFAULT 0,

    Currency CHAR(3) NOT NULL
        CONSTRAINT DF_Wallet_Currency DEFAULT 'EGP',

    LastUpdatedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Wallet_LastUpdatedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Wallet PRIMARY KEY (MemberId),

    CONSTRAINT CK_Wallet_Balance
        CHECK (Balance >= 0),

    CONSTRAINT CK_Wallet_HeldAmount
        CHECK (HeldAmount >= 0 AND HeldAmount <= Balance)
);
GO




CREATE TABLE Identity1.Employee
(
    MemberId UNIQUEIDENTIFIER NOT NULL,
    WarehouseId INT NOT NULL,

    CONSTRAINT PK_Employee PRIMARY KEY (MemberId)
);
GO


--C. Inventory Tables
CREATE TABLE Inventory.Warehouse
(
    WarehouseId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(80) NOT NULL,
    Capacity INT NOT NULL,
    CityId INT NOT NULL,
    Latitude FLOAT NOT NULL,
    Longitude FLOAT NOT NULL,

    ManagerEmployeeId UNIQUEIDENTIFIER NOT NULL,
    ManagerSince DATE NOT NULL,

    CONSTRAINT PK_Warehouse PRIMARY KEY (WarehouseId),

    CONSTRAINT UQ_Warehouse_Name UNIQUE (Name),

    CONSTRAINT UQ_Warehouse_Manager
        UNIQUE (ManagerEmployeeId),

    CONSTRAINT CK_Warehouse_Capacity
        CHECK (Capacity > 0),

    CONSTRAINT CK_Warehouse_Latitude
        CHECK (Latitude BETWEEN -90 AND 90),

    CONSTRAINT CK_Warehouse_Longitude
        CHECK (Longitude BETWEEN -180 AND 180)
);
GO


CREATE TABLE Inventory.Category
(
    CategoryCode INT NOT NULL,
    ParentCategoryCode INT NULL,

    NameEn NVARCHAR(50) NOT NULL,
    NameAr NVARCHAR(50) NULL,

    Commission DECIMAL(5,2) NOT NULL,

    CONSTRAINT PK_Category PRIMARY KEY (CategoryCode),

    CONSTRAINT UQ_Category_NameEn UNIQUE (NameEn),

    CONSTRAINT CK_Category_Commission
        CHECK (Commission BETWEEN 0 AND 30)
);
GO


CREATE TABLE Inventory.Item
(
    ItemId INT IDENTITY(1,1) NOT NULL,

    SellerMemberId UNIQUEIDENTIFIER NOT NULL,
    CategoryCode INT NOT NULL,

    Title NVARCHAR(150) NOT NULL,
    Description NVARCHAR(MAX) NULL,

    ConditionScore TINYINT NOT NULL,

    Specifications NVARCHAR(MAX) NOT NULL,

    WarehouseId INT NULL,
    InspectorEmployeeId UNIQUEIDENTIFIER NOT NULL,

    ListedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Item_ListedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Item PRIMARY KEY (ItemId),

    CONSTRAINT CK_Item_ConditionScore
        CHECK (ConditionScore BETWEEN 1 AND 10),

    CONSTRAINT CK_Item_Specifications
        CHECK (ISJSON(Specifications) = 1),

    CONSTRAINT CK_Item_Seller_Inspector
        CHECK (SellerMemberId <> InspectorEmployeeId)
);
GO



CREATE TABLE Inventory.ItemPhoto
(
    ItemId INT NOT NULL,
    Position TINYINT NOT NULL,

    PhotoUrl VARCHAR(500) NOT NULL,

    IsMain BIT NOT NULL
        CONSTRAINT DF_ItemPhoto_IsMain DEFAULT 0,

    CONSTRAINT PK_ItemPhoto
        PRIMARY KEY (ItemId, Position),

    CONSTRAINT CK_ItemPhoto_Position
        CHECK (Position BETWEEN 1 AND 20)
);
GO


--D. Trading Tables
CREATE TABLE Trading.Auction
(
    AuctionId INT IDENTITY(1,1) NOT NULL,
    ItemId INT NOT NULL,

    StartingPrice DECIMAL(12,2) NOT NULL,
    ReservePrice DECIMAL(12,2) NULL,

    BidIncrement DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Auction_BidIncrement DEFAULT 50,

    StartAt DATETIMEOFFSET NOT NULL,
    EndAt DATETIMEOFFSET NOT NULL,

    Status VARCHAR(20) NOT NULL
        CONSTRAINT DF_Auction_Status DEFAULT 'Draft',

    CONSTRAINT PK_Auction PRIMARY KEY (AuctionId),

    CONSTRAINT CK_Auction_StartingPrice
        CHECK (StartingPrice > 0),

    CONSTRAINT CK_Auction_ReservePrice
        CHECK (ReservePrice IS NULL OR ReservePrice >= StartingPrice),

    CONSTRAINT CK_Auction_BidIncrement
        CHECK (BidIncrement > 0),

    CONSTRAINT CK_Auction_Dates
        CHECK (EndAt > StartAt),

    CONSTRAINT CK_Auction_Status
        CHECK (Status IN ('Draft', 'Live', 'Ended', 'Cancelled'))
);
GO


CREATE TABLE Trading.Bid
(
    BidId BIGINT IDENTITY(1,1) NOT NULL,

    AuctionId INT NOT NULL,
    MemberId UNIQUEIDENTIFIER NOT NULL,

    Amount DECIMAL(12,2) NOT NULL,

    PlacedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Bid_PlacedAt DEFAULT SYSDATETIME(),

    IPAddress VARCHAR(45) NOT NULL,

    CONSTRAINT PK_Bid PRIMARY KEY (BidId),

    CONSTRAINT UQ_Bid_Auction_Amount
        UNIQUE (AuctionId, Amount),

    CONSTRAINT CK_Bid_Amount
        CHECK (Amount > 0)
);
GO



CREATE TABLE Trading.AuctionFollow
(
    MemberId UNIQUEIDENTIFIER NOT NULL,
    AuctionId INT NOT NULL,

    FollowedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_AuctionFollow_FollowedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_AuctionFollow
        PRIMARY KEY (MemberId, AuctionId)
);
GO

--------------------------------------------------------------------------------------------------------------------------------------------------
--3.1 – Add All Foreign Keys

-- Geography
ALTER TABLE Geography.City
ADD CONSTRAINT FK_City_Country
FOREIGN KEY (CountryCode)
REFERENCES Geography.Country(CountryCode);
GO

-- Identity
ALTER TABLE Identity1.Member
ADD CONSTRAINT FK_Member_City
FOREIGN KEY (CityId)
REFERENCES Geography.City(CityId);
GO

ALTER TABLE Identity1.Member
ADD CONSTRAINT FK_Member_InvitedBy
FOREIGN KEY (InvitedByMemberId)
REFERENCES Identity1.Member(MemberId);
GO

ALTER TABLE Identity1.Wallet
ADD CONSTRAINT FK_Wallet_Member
FOREIGN KEY (MemberId)
REFERENCES Identity1.Member(MemberId);
GO

ALTER TABLE Identity1.Employee
ADD CONSTRAINT FK_Employee_Member
FOREIGN KEY (MemberId)
REFERENCES Identity1.Member(MemberId);
GO

ALTER TABLE Identity1.Employee
ADD CONSTRAINT FK_Employee_Warehouse
FOREIGN KEY (WarehouseId)
REFERENCES Inventory.Warehouse(WarehouseId);
GO

-- Inventory
ALTER TABLE Inventory.Warehouse
ADD CONSTRAINT FK_Warehouse_City
FOREIGN KEY (CityId)
REFERENCES Geography.City(CityId);
GO

ALTER TABLE Inventory.Warehouse
ADD CONSTRAINT FK_Warehouse_Manager
FOREIGN KEY (ManagerEmployeeId)
REFERENCES Identity1.Employee(MemberId);
GO

ALTER TABLE Inventory.Category
ADD CONSTRAINT FK_Category_Parent
FOREIGN KEY (ParentCategoryCode)
REFERENCES Inventory.Category(CategoryCode);
GO

ALTER TABLE Inventory.Item
ADD CONSTRAINT FK_Item_Seller
FOREIGN KEY (SellerMemberId)
REFERENCES Identity1.Member(MemberId);
GO

ALTER TABLE Inventory.Item
ADD CONSTRAINT FK_Item_Category
FOREIGN KEY (CategoryCode)
REFERENCES Inventory.Category(CategoryCode);
GO

ALTER TABLE Inventory.Item
ADD CONSTRAINT FK_Item_Warehouse
FOREIGN KEY (WarehouseId)
REFERENCES Inventory.Warehouse(WarehouseId);
GO

ALTER TABLE Inventory.Item
ADD CONSTRAINT FK_Item_Inspector
FOREIGN KEY (InspectorEmployeeId)
REFERENCES Identity1.Employee(MemberId);
GO

ALTER TABLE Inventory.ItemPhoto
ADD CONSTRAINT FK_ItemPhoto_Item
FOREIGN KEY (ItemId)
REFERENCES Inventory.Item(ItemId)
ON DELETE CASCADE;
GO

-- Trading
ALTER TABLE Trading.Auction
ADD CONSTRAINT FK_Auction_Item
FOREIGN KEY (ItemId)
REFERENCES Inventory.Item(ItemId);
GO

ALTER TABLE Trading.Bid
ADD CONSTRAINT FK_Bid_Auction
FOREIGN KEY (AuctionId)
REFERENCES Trading.Auction(AuctionId);
GO

ALTER TABLE Trading.Bid
ADD CONSTRAINT FK_Bid_Member
FOREIGN KEY (MemberId)
REFERENCES Identity1.Member(MemberId);
GO

ALTER TABLE Trading.AuctionFollow
ADD CONSTRAINT FK_AuctionFollow_Member
FOREIGN KEY (MemberId)
REFERENCES Identity1.Member(MemberId);
GO

ALTER TABLE Trading.AuctionFollow
ADD CONSTRAINT FK_AuctionFollow_Auction
FOREIGN KEY (AuctionId)
REFERENCES Trading.Auction(AuctionId);

-----------------------------------------------------------------------------------------------------------------------------------------
--3.2 – Add AppLanguage

ALTER TABLE Identity1.Member
ADD AppLanguage CHAR(2) NOT NULL
    CONSTRAINT DF_Member_AppLanguage DEFAULT 'ar'
    WITH VALUES;
GO

---3.3 – Add IsFeatured

ALTER TABLE Inventory.Item
ADD IsFeatured BIT NOT NULL
    CONSTRAINT DF_Item_IsFeatured DEFAULT 0
    WITH VALUES;
GO

--3.4 – Rename Columns

EXEC sp_rename
    'Trading.Bid.IPAddress',
    'DeviceIp',
    'COLUMN';
GO

EXEC sp_rename
    '[Inventory].[Warehouse].[Capacity]',
    'MaxItems',
    'COLUMN';
GO


--3.5 – Change FullName Length

ALTER TABLE Identity1.Member
ALTER COLUMN FullName NVARCHAR(150) NOT NULL;
GO


--3.6 – Change MaxItems to SMALLINT


--First – Drop the old CHECK
ALTER TABLE Inventory.Warehouse
DROP CONSTRAINT CK_Warehouse_MaxItems;
GO


--Second – Change Data Type
ALTER TABLE Inventory.Warehouse
ALTER COLUMN MaxItems SMALLINT NOT NULL;
GO


--Third – Recreate CHECK
ALTER TABLE Inventory.Warehouse
ADD CONSTRAINT CK_Warehouse_MaxItems
CHECK (MaxItems > 0);
GO


--3.7 – Change Commission Maximum to 25

ALTER TABLE Inventory.Category
DROP CONSTRAINT CK_Category_Commission;
GO

ALTER TABLE Inventory.Category
ADD CONSTRAINT CK_Category_Commission
CHECK (Commission BETWEEN 0 AND 25);
GO

--3.8 – Add PendingReview Status

ALTER TABLE Trading.Auction
DROP CONSTRAINT CK_Auction_Status;
GO

ALTER TABLE Trading.Auction
DROP CONSTRAINT DF_Auction_Status;
GO

ALTER TABLE Trading.Auction
ADD CONSTRAINT CK_Auction_Status
CHECK
(
    Status IN
    (
        'Draft',
        'PendingReview',
        'Live',
        'Ended',
        'Cancelled'
    )
);
GO

ALTER TABLE Trading.Auction
ADD CONSTRAINT DF_Auction_Status
DEFAULT 'PendingReview' FOR Status;
GO

--3.9 – Add BuyNowPrice
ALTER TABLE Trading.Auction
ADD BuyNowPrice DECIMAL(12,2) NULL;
GO


ALTER TABLE Trading.Auction
WITH CHECK
ADD CONSTRAINT CK_Auction_BuyNowPrice
CHECK
(
    BuyNowPrice IS NULL
    OR BuyNowPrice > StartingPrice
);
GO

---3.10 – Make Mobile Unique
ALTER TABLE Identity1.Member
ADD CONSTRAINT UQ_Member_Mobile
UNIQUE (Mobile);
GO


SELECT Mobile, COUNT(*) AS DuplicateCount
FROM Identity1.Member
GROUP BY Mobile
HAVING COUNT(*) > 1;

---3.11 – Add VerifiedAt and Drop IsVerified

ALTER TABLE Identity1.Member
ADD VerifiedAt DATETIME2(3) NULL;
GO

ALTER TABLE Identity1.Member
DROP CONSTRAINT DF_Member_IsVerified;
GO

ALTER TABLE Identity1.Member
DROP COLUMN IsVerified;
GO

---3.12 – Create Marketing and Transfer Table
CREATE SCHEMA Marketing;
GO

ALTER SCHEMA Marketing
TRANSFER Trading.AuctionFollow;
GO


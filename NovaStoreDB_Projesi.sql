-- NovaStore için hazırladığım SQL Server çalışması
-- Script SQL Server Management Studio'da çalıştırılabilir.

-- 1) Veritabanını oluştur
IF DB_ID(N'NovaStoreDB') IS NULL
BEGIN
    CREATE DATABASE NovaStoreDB;
END;
GO

USE NovaStoreDB;
GO

-- 2) Script tekrar çalışırsa eski tabloları temizle.
-- Veritabanını tamamen silmiyorum, sadece bu projedeki tabloları siliyorum.
-- Önce view'i, sonra ilişkili tabloları kaldırmak gerekiyor.
DROP VIEW IF EXISTS dbo.vw_SiparisOzet;
GO

DROP TABLE IF EXISTS dbo.OrderDetails;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Products;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.Categories;
GO

-- 3) Tablolar

-- 3.1 Kategoriler
CREATE TABLE dbo.Categories
(
    CategoryID INT IDENTITY(1,1) NOT NULL,
    CategoryName VARCHAR(50) NOT NULL,

    CONSTRAINT PK_Categories PRIMARY KEY (CategoryID),
    CONSTRAINT CK_Categories_CategoryName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(CategoryName))) > 0)
);
GO

-- 3.2 Müşteriler
CREATE TABLE dbo.Customers
(
    CustomerID INT IDENTITY(1,1) NOT NULL,
    FullName VARCHAR(50) NOT NULL,
    City VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL,

    CONSTRAINT PK_Customers PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email),
    CONSTRAINT CK_Customers_FullName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(FullName))) > 0),
    CONSTRAINT CK_Customers_Email_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(Email))) > 0)
);
GO

-- 3.3 Ürünler
CREATE TABLE dbo.Products
(
    ProductID INT IDENTITY(1,1) NOT NULL,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    Stock INT NOT NULL CONSTRAINT DF_Products_Stock DEFAULT (0),
    CategoryID INT NOT NULL,

    CONSTRAINT PK_Products PRIMARY KEY (ProductID),
    CONSTRAINT CK_Products_ProductName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(ProductName))) > 0),
    CONSTRAINT CK_Products_Price_NonNegative
        CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock_NonNegative
        CHECK (Stock >= 0),
    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID)
);
GO

-- 3.4 Siparişler
CREATE TABLE dbo.Orders
(
    OrderID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()),
    TotalAmount DECIMAL(10,2) NOT NULL,

    CONSTRAINT PK_Orders PRIMARY KEY (OrderID),
    CONSTRAINT CK_Orders_TotalAmount_NonNegative
        CHECK (TotalAmount >= 0),
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID)
);
GO

-- 3.5 Sipariş detayları
CREATE TABLE dbo.OrderDetails
(
    DetailID INT IDENTITY(1,1) NOT NULL,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,

    CONSTRAINT PK_OrderDetails PRIMARY KEY (DetailID),
    CONSTRAINT CK_OrderDetails_Quantity_Positive
        CHECK (Quantity > 0),
    CONSTRAINT UQ_OrderDetails_Order_Product UNIQUE (OrderID, ProductID),
    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

-- 4) Örnek verileri ekleyelim

-- 4.1 Kategoriler
INSERT INTO dbo.Categories (CategoryName)
VALUES
    (N'Elektronik'),
    (N'Giyim'),
    (N'Kitap'),
    (N'Kozmetik'),
    (N'Ev ve Yaşam');
GO

-- 4.2 Ürünler
-- CategoryID'leri direkt sayı olarak yazmak yerine kategori adından buluyorum.
INSERT INTO dbo.Products (ProductName, Price, Stock, CategoryID)
SELECT v.ProductName, v.Price, v.Stock, c.CategoryID
FROM
(
    VALUES
        (N'Kablosuz Kulaklık',       CAST(1299.90 AS DECIMAL(10,2)), 12, N'Elektronik'),
        (N'Mekanik Klavye',          CAST(1899.00 AS DECIMAL(10,2)), 25, N'Elektronik'),
        (N'Akıllı Saat',             CAST(2499.50 AS DECIMAL(10,2)),  8, N'Elektronik'),
        (N'Basic Tişört',            CAST(349.90 AS DECIMAL(10,2)),  34, N'Giyim'),
        (N'Kot Pantolon',            CAST(899.90 AS DECIMAL(10,2)),  17, N'Giyim'),
        (N'Spor Ayakkabı',           CAST(1599.00 AS DECIMAL(10,2)),  6, N'Giyim'),
        (N'SQL Öğreniyorum',         CAST(425.00 AS DECIMAL(10,2)),  42, N'Kitap'),
        (N'Modern Veritabanı Sistemleri', CAST(675.00 AS DECIMAL(10,2)), 11, N'Kitap'),
        (N'Yüz Temizleme Jeli',      CAST(289.90 AS DECIMAL(10,2)),  28, N'Kozmetik'),
        (N'Nemlendirici Krem',       CAST(379.90 AS DECIMAL(10,2)),   9, N'Kozmetik'),
        (N'Masa Lambası',            CAST(549.00 AS DECIMAL(10,2)),  31, N'Ev ve Yaşam'),
        (N'Kahve Makinesi',          CAST(2199.00 AS DECIMAL(10,2)), 14, N'Ev ve Yaşam')
) AS v(ProductName, Price, Stock, CategoryName)
INNER JOIN dbo.Categories AS c
    ON c.CategoryName = v.CategoryName;
GO

-- 4.3 Müşteriler
INSERT INTO dbo.Customers (FullName, City, Email)
VALUES
    (N'Ahmet Yılmaz', N'İstanbul',  'ahmet.yilmaz@novastore.test'),
    (N'Zeynep Kaya',  N'Ankara',    'zeynep.kaya@novastore.test'),
    (N'Mehmet Demir', N'İzmir',     'mehmet.demir@novastore.test'),
    (N'Elif Şahin',   N'Bursa',     'elif.sahin@novastore.test'),
    (N'Can Aydın',    N'Antalya',   'can.aydin@novastore.test'),
    (N'Selin Çelik',  N'Eskişehir', 'selin.celik@novastore.test');
GO

-- 4.4 Siparişler
-- Tarihleri bugünden geriye doğru oluşturdum.
-- Tutarı şimdilik 0 verip detaylardan sonra hesaplayacağım.
INSERT INTO dbo.Orders (CustomerID, OrderDate, TotalAmount)
VALUES
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'ahmet.yilmaz@novastore.test'), DATEADD(DAY, -3,   GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'ahmet.yilmaz@novastore.test'), DATEADD(DAY, -60,  GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'zeynep.kaya@novastore.test'),  DATEADD(DAY, -7,   GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'zeynep.kaya@novastore.test'),  DATEADD(DAY, -90,  GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'mehmet.demir@novastore.test'),  DATEADD(DAY, -15,  GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'mehmet.demir@novastore.test'),  DATEADD(DAY, -120, GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'elif.sahin@novastore.test'),    DATEADD(DAY, -25,  GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'elif.sahin@novastore.test'),    DATEADD(DAY, -180, GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'can.aydin@novastore.test'),     DATEADD(DAY, -40,  GETDATE()), CAST(0.00 AS DECIMAL(10,2))),
    ((SELECT CustomerID FROM dbo.Customers WHERE Email = 'can.aydin@novastore.test'),     DATEADD(DAY, -240, GETDATE()), CAST(0.00 AS DECIMAL(10,2)));
GO

-- 4.5 Sipariş detayları
-- Her siparişte iki ürün olacak şekilde örnek kayıt ekliyorum.
-- ID'leri sabit yazmamak için alt sorgu kullanıyorum.
INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity)
VALUES
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'ahmet.yilmaz@novastore.test' ORDER BY o.OrderDate DESC), (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Kablosuz Kulaklık'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'ahmet.yilmaz@novastore.test' ORDER BY o.OrderDate DESC), (SELECT ProductID FROM dbo.Products WHERE ProductName = N'SQL Öğreniyorum'), 2),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'ahmet.yilmaz@novastore.test' ORDER BY o.OrderDate ASC),  (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Spor Ayakkabı'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'ahmet.yilmaz@novastore.test' ORDER BY o.OrderDate ASC),  (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Masa Lambası'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'zeynep.kaya@novastore.test' ORDER BY o.OrderDate DESC),  (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Basic Tişört'), 3),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'zeynep.kaya@novastore.test' ORDER BY o.OrderDate DESC),  (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Nemlendirici Krem'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'zeynep.kaya@novastore.test' ORDER BY o.OrderDate ASC),   (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Mekanik Klavye'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'zeynep.kaya@novastore.test' ORDER BY o.OrderDate ASC),   (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Yüz Temizleme Jeli'), 2),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'mehmet.demir@novastore.test' ORDER BY o.OrderDate DESC),  (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Kot Pantolon'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'mehmet.demir@novastore.test' ORDER BY o.OrderDate DESC),  (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Kahve Makinesi'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'mehmet.demir@novastore.test' ORDER BY o.OrderDate ASC),   (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Modern Veritabanı Sistemleri'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'mehmet.demir@novastore.test' ORDER BY o.OrderDate ASC),   (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Kablosuz Kulaklık'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'elif.sahin@novastore.test' ORDER BY o.OrderDate DESC),    (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Akıllı Saat'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'elif.sahin@novastore.test' ORDER BY o.OrderDate DESC),    (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Basic Tişört'), 2),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'elif.sahin@novastore.test' ORDER BY o.OrderDate ASC),     (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Masa Lambası'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'elif.sahin@novastore.test' ORDER BY o.OrderDate ASC),     (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Nemlendirici Krem'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'can.aydin@novastore.test' ORDER BY o.OrderDate DESC),     (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Spor Ayakkabı'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'can.aydin@novastore.test' ORDER BY o.OrderDate DESC),     (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Kahve Makinesi'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'can.aydin@novastore.test' ORDER BY o.OrderDate ASC),      (SELECT ProductID FROM dbo.Products WHERE ProductName = N'Kot Pantolon'), 1),
    ((SELECT TOP (1) o.OrderID FROM dbo.Orders AS o INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID WHERE c.Email = 'can.aydin@novastore.test' ORDER BY o.OrderDate ASC),      (SELECT ProductID FROM dbo.Products WHERE ProductName = N'SQL Öğreniyorum'), 1);
GO

-- 4.6 Sipariş toplamlarını ürün fiyatı ve adet üzerinden hesapla
UPDATE o
SET o.TotalAmount = hesaplanan.ToplamTutar
FROM dbo.Orders AS o
INNER JOIN
(
    SELECT od.OrderID,
           CAST(SUM(p.Price * od.Quantity) AS DECIMAL(10,2)) AS ToplamTutar
    FROM dbo.OrderDetails AS od
    INNER JOIN dbo.Products AS p ON p.ProductID = od.ProductID
    GROUP BY od.OrderID
) AS hesaplanan
    ON hesaplanan.OrderID = o.OrderID;
GO

-- 5) Rapor sorguları

-- Sorgu 1: Stoku 20'den az olan ürünler
SELECT
    p.ProductName AS [Ürün Adı],
    p.Stock AS [Stok Miktarı]
FROM dbo.Products AS p
WHERE p.Stock < 20
ORDER BY p.Stock DESC;
GO

-- Sorgu 2: Müşteri ve sipariş bilgileri
SELECT
    c.FullName AS [Müşteri Adı],
    c.City AS [Şehir],
    o.OrderDate AS [Sipariş Tarihi],
    o.TotalAmount AS [Toplam Tutar]
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate DESC;
GO

-- Sorgu 3: Ahmet Yılmaz'ın aldığı ürünler
SELECT
    c.FullName AS [Müşteri Adı],
    o.OrderDate AS [Sipariş Tarihi],
    p.ProductName AS [Ürün Adı],
    p.Price AS [Ürün Fiyatı],
    od.Quantity AS [Alınan Adet],
    cat.CategoryName AS [Kategori Adı]
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderDetails AS od ON od.OrderID = o.OrderID
INNER JOIN dbo.Products AS p ON p.ProductID = od.ProductID
INNER JOIN dbo.Categories AS cat ON cat.CategoryID = p.CategoryID
WHERE c.FullName = N'Ahmet Yılmaz'
ORDER BY o.OrderDate DESC, p.ProductName;
GO

-- Sorgu 4: Kategorilerde kaç ürün var?
SELECT
    c.CategoryName AS [Kategori Adı],
    COUNT(p.ProductID) AS [Ürün Sayısı]
FROM dbo.Categories AS c
LEFT JOIN dbo.Products AS p ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
ORDER BY [Ürün Sayısı] DESC, c.CategoryName;
GO

-- Sorgu 5: Müşterilerin toplam harcaması
SELECT
    c.FullName AS [Müşteri Adı],
    c.City AS [Şehir],
    COUNT(DISTINCT o.OrderID) AS [Sipariş Sayısı],
    CAST(COALESCE(SUM(o.TotalAmount), 0.00) AS DECIMAL(10,2)) AS [Toplam Ciro]
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FullName, c.City
ORDER BY [Toplam Ciro] DESC, c.FullName;
GO

-- Sorgu 6: Siparişlerin üzerinden kaç gün geçmiş?
SELECT
    o.OrderID AS [Sipariş ID],
    c.FullName AS [Müşteri Adı],
    o.OrderDate AS [Sipariş Tarihi],
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS [Geçen Gün Sayısı]
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderDate ASC;
GO

-- 6) Sipariş özeti için view
DROP VIEW IF EXISTS dbo.vw_SiparisOzet;
GO

CREATE VIEW dbo.vw_SiparisOzet
AS
SELECT
    c.FullName AS [Müşteri Adı],
    o.OrderDate AS [Sipariş Tarihi],
    p.ProductName AS [Ürün Adı],
    od.Quantity AS [Adet]
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderDetails AS od ON od.OrderID = o.OrderID
INNER JOIN dbo.Products AS p ON p.ProductID = od.ProductID;
GO

-- View çalışıyor mu diye kontrol ediyorum.
SELECT *
FROM dbo.vw_SiparisOzet
ORDER BY [Sipariş Tarihi] DESC;
GO

-- 7) Basit kontroller

-- 7.1 Tablolarda kaç kayıt var?
SELECT N'Categories' AS [Tablo Adı], COUNT(*) AS [Kayıt Sayısı] FROM dbo.Categories
UNION ALL
SELECT N'Products', COUNT(*) FROM dbo.Products
UNION ALL
SELECT N'Customers', COUNT(*) FROM dbo.Customers
UNION ALL
SELECT N'Orders', COUNT(*) FROM dbo.Orders
UNION ALL
SELECT N'OrderDetails', COUNT(*) FROM dbo.OrderDetails;
GO

-- 7.2 Sipariş toplamlarını tekrar kontrol et.
-- Fark sütununda 0.00 görmem gerekiyor.
SELECT
    o.OrderID AS [Sipariş ID],
    o.TotalAmount AS [Orders Toplamı],
    CAST(COALESCE(SUM(p.Price * od.Quantity), 0.00) AS DECIMAL(10,2)) AS [Detaylardan Hesaplanan Toplam],
    CAST(o.TotalAmount - CAST(COALESCE(SUM(p.Price * od.Quantity), 0.00) AS DECIMAL(10,2)) AS DECIMAL(10,2)) AS [Fark]
FROM dbo.Orders AS o
LEFT JOIN dbo.OrderDetails AS od ON od.OrderID = o.OrderID
LEFT JOIN dbo.Products AS p ON p.ProductID = od.ProductID
GROUP BY o.OrderID, o.TotalAmount
ORDER BY o.OrderID;
GO

-- Beklediğim sonuçlar:
-- 5 kategori, 12 ürün, 6 müşteri ve 10 sipariş olmalı.
-- En az 10 sipariş detayı olmalı.
-- Ahmet Yılmaz'ın en az 2 siparişi olmalı.
-- En az bir müşterinin hiç siparişi olmamalı.

-- 8) Yedek alma
-- Şimdilik yorumda bırakıyorum. Klasör ve izinler hazırsa açılabilir.
-- C:\Yedek klasörü önceden oluşturulmalı.
-- SQL Server servis hesabının bu klasöre yazma izni olmalı.
-- BACKUP DATABASE NovaStoreDB
-- TO DISK = N'C:\Yedek\NovaStoreDB.bak'
-- WITH
--     INIT,
--     NAME = N'NovaStoreDB Tam Yedek',
--     STATS = 10;
-- GO

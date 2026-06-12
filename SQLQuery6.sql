
-- ШАГ 1: ПРОВЕРКА И СОЗДАНИЕ БАЗ ДАННЫХ

USE master;
GO

IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'ShopManyDB') CREATE DATABASE ShopManyDB;
GO
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'HospitalDB') CREATE DATABASE HospitalDB;
GO
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'FurnitureShopDB') CREATE DATABASE FurnitureShopDB;
GO


-- ШАГ 2: БАЗА ДАННЫХ ShopManyDB

USE ShopManyDB;
GO

-- Удаляем таблицы в обратном порядке зависимостей, если они уже существовали
IF OBJECT_ID('OrderDetails', 'U') IS NOT NULL DROP TABLE OrderDetails;
IF OBJECT_ID('Orders', 'U') IS NOT NULL DROP TABLE Orders;
IF OBJECT_ID('Products', 'U') IS NOT NULL DROP TABLE Products;
IF OBJECT_ID('Customers', 'U') IS NOT NULL DROP TABLE Customers;
GO

CREATE TABLE Customers  (  
    Id INT IDENTITY PRIMARY KEY,  
    FirstName NVARCHAR(30) NOT NULL,  
    LastName NVARCHAR(30) NOT NULL  
);  

CREATE TABLE Products(
    Id INT IDENTITY PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Price MONEY NOT NULL
);

CREATE TABLE Orders  (  
    Id INT IDENTITY PRIMARY KEY,  
    CustomerId INT NOT NULL REFERENCES Customers(Id),  
    OrderDate DATE NOT NULL,  
    TotalAmount MONEY NOT NULL  
);  

CREATE TABLE OrderDetails(
    OrderId INT FOREIGN KEY REFERENCES Orders(Id),
    ProductId INT FOREIGN KEY REFERENCES Products(Id),
    Quantity INT NOT NULL,
    PRIMARY KEY (OrderId, ProductId)
);
GO

INSERT INTO Customers (FirstName, LastName) VALUES (N'Ігор', N'Шевченко'), (N'Анна', N'Козак'), (N'Олег', N'Петренко'), (N'Марія', N'Коваль'), (N'Дмитро', N'Гончар'), (N'Олена', N'Бойко');
INSERT INTO Products (ProductName, Price) VALUES (N'Ноутбук', 25000), (N'Смартфон', 12000), (N'Навушники', 1500), (N'Монітор', 6000), (N'Клавіатура', 1200), (N'Мишка', 800);
INSERT INTO Orders (CustomerId, OrderDate, TotalAmount) VALUES (1, '2026-01-10', 26500), (1, '2026-01-15', 1500),  (2, '2026-01-11', 12000), (2, '2026-02-01', 7500),  (3, '2026-01-12', 38500), (4, '2026-03-20', 2000);                            
INSERT INTO OrderDetails (OrderId, ProductId, Quantity) VALUES (1, 1, 1), (1, 3, 1), (2, 3, 1), (3, 2, 1), (4, 3, 1), (4, 4, 1); 
GO

-- Выполнение запросов ShopManyDB
SELECT c.FirstName, c.LastName, COUNT(o.Id) FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId GROUP BY c.FirstName, c.LastName, c.Id HAVING COUNT(o.Id) > 1;
SELECT TOP 5 p.ProductName, SUM(od.Quantity * p.Price) AS TS FROM Products p INNER JOIN OrderDetails od ON p.Id = od.ProductId GROUP BY p.ProductName ORDER BY TS DESC;
SELECT c.FirstName, c.LastName, ISNULL(SUM(od.Quantity), 0) FROM Customers c LEFT JOIN Orders o ON c.Id = o.CustomerId LEFT JOIN OrderDetails od ON o.Id = od.OrderId GROUP BY c.FirstName, c.LastName, c.Id;
SELECT TOP 3 c.FirstName, c.LastName, AVG(p.Price) AS AP FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN OrderDetails od ON o.Id = od.OrderId INNER JOIN Products p ON od.ProductId = p.Id GROUP BY c.FirstName, c.LastName, c.Id ORDER BY AP DESC;
SELECT c.FirstName, c.LastName FROM Customers c LEFT JOIN Orders o ON c.Id = o.CustomerId WHERE o.Id IS NULL;
SELECT c.FirstName, c.LastName, COUNT(o.Id) FROM Customers c LEFT JOIN Orders o ON c.Id = o.CustomerId AND MONTH(o.OrderDate) = 1 AND YEAR(o.OrderDate) = 2026 GROUP BY c.FirstName, c.LastName, c.Id;
SELECT p.ProductName, MAX(od.Quantity) FROM Products p INNER JOIN OrderDetails od ON p.Id = od.ProductId GROUP BY p.ProductName HAVING MAX(od.Quantity) = (SELECT MAX(Quantity) FROM OrderDetails);
SELECT DISTINCT c.FirstName, c.LastName FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN OrderDetails od ON o.Id = od.OrderId WHERE od.ProductId NOT IN (SELECT Id FROM Products);
SELECT TOP 3 c.FirstName, c.LastName, COUNT(DISTINCT od.ProductId) AS UP FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN OrderDetails od ON o.Id = od.OrderId GROUP BY c.FirstName, c.LastName, c.Id ORDER BY UP DESC;
SELECT p.ProductName FROM Products p LEFT JOIN OrderDetails od ON p.Id = od.ProductId WHERE od.ProductId IS NULL;
SELECT c.FirstName, c.LastName FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN OrderDetails od ON o.Id = od.OrderId GROUP BY c.FirstName, c.LastName, c.Id HAVING COUNT(DISTINCT od.ProductId) = (SELECT COUNT(*) FROM Products);
GO


-- ШАГ 3: БАЗА ДАННЫХ HospitalDB

USE HospitalDB;
GO

IF OBJECT_ID('Examinations', 'U') IS NOT NULL DROP TABLE Examinations;
IF OBJECT_ID('Donations', 'U') IS NOT NULL DROP TABLE Donations;
IF OBJECT_ID('Doctors', 'U') IS NOT NULL DROP TABLE Doctors;
IF OBJECT_ID('Wards', 'U') IS NOT NULL DROP TABLE Wards;
IF OBJECT_ID('Departments', 'U') IS NOT NULL DROP TABLE Departments;
GO

CREATE TABLE Departments (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Building INT NOT NULL,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Wards (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Capacity INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    DepartmentId INT FOREIGN KEY REFERENCES Departments(Id)
);

CREATE TABLE Doctors (
    Id INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Salary MONEY NOT NULL,
    Premium MONEY NOT NULL,
    DepartmentId INT FOREIGN KEY REFERENCES Departments(Id)
);

CREATE TABLE Donations (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Amount MONEY NOT NULL,
    SponsorName NVARCHAR(100) NOT NULL,
    DepartmentId INT FOREIGN KEY REFERENCES Departments(Id)
);

CREATE TABLE Examinations (
    Id INT PRIMARY KEY IDENTITY(1,1),
    DoctorId INT FOREIGN KEY REFERENCES Doctors(Id),
    WardId INT FOREIGN KEY REFERENCES Wards(Id),
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL
);
GO

INSERT INTO Departments (Building, Name) VALUES (1, N'Cardiology'), (1, N'Neurology'), (2, N'Gastroenterology'), (2, N'General Surgery'), (3, N'Microbiology'), (1, N'Oncology');
INSERT INTO Wards (Name, Capacity, DepartmentId) VALUES (N'Палата C1', 4, 1), (N'Палата M1', 2, 5), (N'Палата M2', 3, 5), (N'Палата N1', 5, 2);
INSERT INTO Doctors (FirstName, LastName, Salary, Premium, DepartmentId) VALUES (N'Thomas', N'Gerada', 2000, 300, 1), (N'Anthony', N'Davis', 1800, 200, 2), (N'Joshua', N'Bell', 2500, 500, 3), (N'Олексій', N'Зубов', 2200, 400, 1);
INSERT INTO Donations (Amount, SponsorName, DepartmentId) VALUES (50000, N'Umbrella Corp', 1), (10000, N'Stark Ind', 2), (5000, N'Wayne Ent', 3);
GO

-- Выполнение запросов HospitalDB
SELECT Name FROM Departments WHERE Building = (SELECT Building FROM Departments WHERE Name = N'Cardiology') AND Name <> N'Cardiology';
SELECT Name FROM Departments WHERE Building = (SELECT Building FROM Departments WHERE Name = N'Gastroenterology') AND Name NOT IN (N'Gastroenterology', N'General Surgery');
SELECT TOP 1 d.Name FROM Departments d LEFT JOIN Donations dn ON d.Id = dn.DepartmentId GROUP BY d.Name ORDER BY ISNULL(SUM(dn.Amount), 0) ASC;
SELECT LastName FROM Doctors WHERE Salary > (SELECT Salary FROM Doctors WHERE FirstName = N'Thomas' AND LastName = N'Gerada');
SELECT Name FROM Wards WHERE Capacity > (SELECT AVG(Capacity) FROM Wards WHERE DepartmentId = (SELECT Id FROM Departments WHERE Name = N'Microbiology'));
SELECT FirstName + ' ' + LastName FROM Doctors WHERE (Salary + Premium) > ((SELECT Salary + Premium FROM Doctors WHERE FirstName = N'Anthony' AND LastName = N'Davis') + 100);
SELECT DISTINCT dep.Name FROM Examinations e INNER JOIN Doctors d ON e.DoctorId = d.Id INNER JOIN Departments dep ON d.DepartmentId = dep.Id WHERE d.FirstName = N'Joshua' AND d.LastName = N'Bell';
SELECT DISTINCT SponsorName FROM Donations WHERE SponsorName NOT IN (SELECT SponsorName FROM Donations WHERE DepartmentId IN (SELECT Id FROM Departments WHERE Name IN (N'Neurology', N'Oncology')));
SELECT DISTINCT d.LastName FROM Examinations e INNER JOIN Doctors d ON e.DoctorId = d.Id WHERE e.StartTime >= '12:00:00' AND e.EndTime <= '15:00:00';
GO


-- ШАГ 4: БАЗА ДАННЫХ FurnitureShopDB

USE FurnitureShopDB;
GO

IF OBJECT_ID('Deliveries', 'U') IS NOT NULL DROP TABLE Deliveries;
IF OBJECT_ID('Orders', 'U') IS NOT NULL DROP TABLE Orders;
IF OBJECT_ID('Products', 'U') IS NOT NULL DROP TABLE Products;
IF OBJECT_ID('Customers', 'U') IS NOT NULL DROP TABLE Customers;
GO

CREATE TABLE Products (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(100) NOT NULL,
    Price MONEY NOT NULL
);

CREATE TABLE Customers (
    Id INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(100) NOT NULL,
    Address NVARCHAR(200),
    Email VARCHAR(100)
);

CREATE TABLE Orders (
    Id INT PRIMARY KEY IDENTITY(1,1),
    CustomerId INT FOREIGN KEY REFERENCES Customers(Id),
    ProductId INT FOREIGN KEY REFERENCES Products(Id),
    OrderDate DATE NOT NULL
);

CREATE TABLE Deliveries (
    Id INT PRIMARY KEY IDENTITY(1,1),
    OrderId INT FOREIGN KEY REFERENCES Orders(Id),
    DeliveryType NVARCHAR(50) NOT NULL, 
    DeliveryCost MONEY NOT NULL
);
GO

INSERT INTO Products (Title, Price) VALUES (N'Стілець', 1500), (N'Стіл', 4500), (N'Диван', 15000), (N'Шафа', 8500), (N'Пуф', 1500);
INSERT INTO Customers (FullName, Address, Email) VALUES (N'Петро Іванов', N'Київ', 'petro@email.com'), (N'Олена Лисенко', N'Львів', 'olena@email.com'), (N'Василь Рудь', N'Одеса', 'vas@email.com');
INSERT INTO Orders (CustomerId, ProductId, OrderDate) VALUES (1, 3, '2026-05-10'), (2, 1, '2026-05-11'), (3, 2, '2026-05-12'), (1, 5, '2026-05-13');
INSERT INTO Deliveries (OrderId, DeliveryType, DeliveryCost) VALUES (1, N'КУР''ЄР', 500), (2, N'САМОВИВЕЗЕННЯ', 0), (3, N'КУР''ЄР', 300), (4, N'САМОВИВЕЗЕННЯ', 0);
GO

-- Выполнение запросов FurnitureShopDB
SELECT MIN(Price) FROM Products;
SELECT MAX(Price) FROM Products;
SELECT Price, COUNT(*) FROM Products GROUP BY Price HAVING COUNT(*) > 1;
SELECT TOP 2 c.FullName, SUM(p.Price + d.DeliveryCost) AS TS FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN Products p ON o.ProductId = p.Id INNER JOIN Deliveries d ON o.Id = d.OrderId GROUP BY c.FullName, c.Id ORDER BY TS DESC;
SELECT TOP 2 c.FullName, SUM(p.Price + d.DeliveryCost) AS TS FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN Products p ON o.ProductId = p.Id INNER JOIN Deliveries d ON o.Id = d.OrderId GROUP BY c.FullName, c.Id ORDER BY TS ASC;
SELECT DISTINCT c.FullName FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN Deliveries d ON o.Id = d.OrderId WHERE d.DeliveryType = N'САМОВИВЕЗЕННЯ';
SELECT SUM(p.Price + d.DeliveryCost) FROM Products p INNER JOIN Orders o ON p.Id = o.ProductId INNER JOIN Deliveries d ON o.Id = d.OrderId;
SELECT SUM(p.Price + d.DeliveryCost) FROM Products p INNER JOIN Orders o ON p.Id = o.ProductId INNER JOIN Deliveries d ON o.Id = d.OrderId WHERE o.CustomerId = 1;
SELECT c.FullName, c.Address, c.Email, p.Title FROM Customers c INNER JOIN Orders o ON c.Id = o.CustomerId INNER JOIN Products p ON o.ProductId = p.Id;
SELECT COUNT(*) AS TotalCount, SUM(Price) AS TotalSum FROM Products;
GO
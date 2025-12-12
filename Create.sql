CREATE DATABASE LogisticCompany;
GO

USE LogisticCompany;
GO

CREATE TABLE ClientTypes (
    ClientTypeID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE DriverStatuses (
    DriverStatusID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE VehicleStatuses (
    VehicleStatusID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE WarehouseTypes (
    WarehouseTypeID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE OrderStatuses (
    OrderStatusID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE CargoCategories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE HistoryEventTypes (
    EventTypeID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE TransactionTypes (
    TransactionTypeID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE PaymentMethods (
    PaymentMethodID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE EmployeePositions (
    PositionID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE VehicleTypes (
    VehicleTypeID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE TransactionCategories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL UNIQUE,
    TransactionTypeID INT NOT NULL,
    FOREIGN KEY (TransactionTypeID) REFERENCES TransactionTypes(TransactionTypeID)
);
GO

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY IDENTITY(1,1),
    LastName NVARCHAR(100) NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    MiddleName NVARCHAR(100),
    PositionID INT NOT NULL,
    Phone NVARCHAR(20) NOT NULL UNIQUE,
    Email NVARCHAR(100),
    Qualification NVARCHAR(500),
    DriverStatusID INT,
    Salary DECIMAL(12,2),
    FOREIGN KEY (PositionID) REFERENCES EmployeePositions(PositionID),
    FOREIGN KEY (DriverStatusID) REFERENCES DriverStatuses(DriverStatusID)
);
GO

CREATE TABLE Clients (
    ClientID INT PRIMARY KEY IDENTITY(1,1),
    ClientName NVARCHAR(255) NOT NULL,
    ClientTypeID INT NOT NULL,
    Address NVARCHAR(500) NOT NULL,
    Phone NVARCHAR(20) NOT NULL UNIQUE,
    Email NVARCHAR(100),
    FOREIGN KEY (ClientTypeID) REFERENCES ClientTypes(ClientTypeID)
);
GO

CREATE TABLE Transport (
    TransportID INT PRIMARY KEY IDENTITY(1,1),
    VehicleTypeID INT NOT NULL,
    WeightCapacity DECIMAL(10, 2) NOT NULL,
    RegistrationNumber NVARCHAR(20) NOT NULL UNIQUE,
    VehicleStatusID INT NOT NULL,
    Mileage BIGINT,
    CurrentLocation NVARCHAR(255),
    FOREIGN KEY (VehicleTypeID) REFERENCES VehicleTypes(VehicleTypeID),
    FOREIGN KEY (VehicleStatusID) REFERENCES VehicleStatuses(VehicleStatusID)
);
GO

CREATE TABLE Warehouses (
    WarehouseID INT PRIMARY KEY IDENTITY(1,1),
    Address NVARCHAR(500) NOT NULL,
    VolumeCapacity DECIMAL(12, 2),
    CapacityUsed DECIMAL(12,2),
    WarehouseTypeID INT NOT NULL,
    ResponsibleEmployeeID INT,
    FOREIGN KEY (ResponsibleEmployeeID) REFERENCES Employees(EmployeeID) ON DELETE SET NULL,
    FOREIGN KEY (WarehouseTypeID) REFERENCES WarehouseTypes(WarehouseTypeID)
);
GO

CREATE TABLE Locations (
    LocationID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(255),    
    Address NVARCHAR(500) NOT NULL,
    WarehouseID INT NULL,
    FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID) ON DELETE SET NULL
);
GO

CREATE TABLE Routes (
    RouteID INT PRIMARY KEY IDENTITY(1,1),
    DepartureLocationID INT NOT NULL,
    DestinationLocationID INT NOT NULL,
    TotalDistance DECIMAL(10, 2),
    EstimatedTime INT,
    FOREIGN KEY (DepartureLocationID) REFERENCES Locations(LocationID),
    FOREIGN KEY (DestinationLocationID) REFERENCES Locations(LocationID)
);
GO

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    OrderDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    OrderStatusID INT NOT NULL,
    Cost DECIMAL(12,2) NOT NULL,
    ClientID INT NOT NULL,
    RouteID INT NOT NULL,
    EmployeeID INT NOT NULL,
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    FOREIGN KEY (RouteID) REFERENCES Routes(RouteID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    FOREIGN KEY (OrderStatusID) REFERENCES OrderStatuses(OrderStatusID)
);
GO

CREATE TABLE Cargo (
    CargoID INT PRIMARY KEY IDENTITY(1,1),
    Description NVARCHAR(1000),
    TotalWeight DECIMAL(10, 2) NOT NULL,
    TotalVolume DECIMAL(10, 2) NOT NULL,
    DeclaredValue DECIMAL(12,2) NOT NULL,
    OrderID INT UNIQUE,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID) ON DELETE CASCADE
);
GO

CREATE TABLE Goods (
    GoodID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(1000),
    UnitWeight DECIMAL(10, 2) NOT NULL,
    UnitVolume DECIMAL(10, 2) NOT NULL,
    Quantity INT NOT NULL DEFAULT 1,
    CategoryID INT NOT NULL,
    CargoID INT NOT NULL,
    FOREIGN KEY (CargoID) REFERENCES Cargo(CargoID) ON DELETE CASCADE,
    FOREIGN KEY (CategoryID) REFERENCES CargoCategories(CategoryID)
);
GO

CREATE TABLE RouteSegments (
    RouteSegmentID INT PRIMARY KEY IDENTITY(1,1),
    RouteID INT NOT NULL,
    SegmentOrder INT NOT NULL,
    DepartureLocationID INT NOT NULL,
    DestinationLocationID INT NOT NULL,
    Distance DECIMAL(10, 2),
    EstimatedTime INT,
    TransportID INT,
    DriverID INT,
    FOREIGN KEY (RouteID) REFERENCES Routes(RouteID) ,
    FOREIGN KEY (DepartureLocationID) REFERENCES Locations(LocationID),
    FOREIGN KEY (DestinationLocationID) REFERENCES Locations(LocationID),
    FOREIGN KEY (TransportID) REFERENCES Transport(TransportID) ON DELETE SET NULL,
    FOREIGN KEY (DriverID) REFERENCES Employees(EmployeeID) ON DELETE SET NULL
);

GO

CREATE TABLE Transactions (
    TransactionID INT PRIMARY KEY IDENTITY(1,1),
    Amount DECIMAL(12, 2) NOT NULL,
    TransactionDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    Description NVARCHAR(500),
    CategoryID INT NOT NULL,
    PaymentMethodID INT,
    OrderID INT,
    TransportID INT,
    EmployeeID INT,
    WarehouseID INT,
    FOREIGN KEY (CategoryID) REFERENCES TransactionCategories(CategoryID),
    FOREIGN KEY (PaymentMethodID) REFERENCES PaymentMethods(PaymentMethodID),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (TransportID) REFERENCES Transport(TransportID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID)
);
GO

CREATE TABLE CargoHistory (
    HistoryID BIGINT PRIMARY KEY IDENTITY(1,1),
    CargoID INT NOT NULL,
    SegmentID INT,
    EventDateTime DATETIME2 NOT NULL DEFAULT GETDATE(),
    EventTypeID INT NOT NULL,
    LocationDescription NVARCHAR(500),
    EmployeeID INT,
    FOREIGN KEY (CargoID) REFERENCES Cargo(CargoID) ON DELETE CASCADE,
    FOREIGN KEY (SegmentID) REFERENCES RouteSegments(RouteSegmentID) ON DELETE SET NULL,
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID) ON DELETE SET NULL,
    FOREIGN KEY (EventTypeID) REFERENCES HistoryEventTypes(EventTypeID)
);
GO

CREATE TABLE OrderStatusHistory (
    HistoryID BIGINT PRIMARY KEY IDENTITY(1,1),
    OrderID INT NOT NULL,
    ChangeDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    StatusID INT NOT NULL,
    ChangedByEmployeeID INT,
    Notes NVARCHAR(500),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID) ON DELETE CASCADE,
    FOREIGN KEY (StatusID) REFERENCES OrderStatuses(OrderStatusID),
    FOREIGN KEY (ChangedByEmployeeID) REFERENCES Employees(EmployeeID) ON DELETE SET NULL
);
GO

CREATE TABLE VehicleStatusHistory (
    HistoryID BIGINT PRIMARY KEY IDENTITY(1,1),
    TransportID INT NOT NULL,
    ChangeDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    StatusID INT NOT NULL,
    ChangedByEmployeeID INT,
    Notes NVARCHAR(500),
    FOREIGN KEY (TransportID) REFERENCES Transport(TransportID) ON DELETE CASCADE,
    FOREIGN KEY (StatusID) REFERENCES VehicleStatuses(VehicleStatusID),
    FOREIGN KEY (ChangedByEmployeeID) REFERENCES Employees(EmployeeID) ON DELETE SET NULL
);
GO

CREATE TABLE DriverStatusHistory (
    HistoryID BIGINT PRIMARY KEY IDENTITY(1,1),
    EmployeeID INT NOT NULL,
    ChangeDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    StatusID INT NOT NULL,
    ChangedByEmployeeID INT,
    Notes NVARCHAR(500),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID) ON DELETE NO ACTION,
    FOREIGN KEY (StatusID) REFERENCES DriverStatuses(DriverStatusID),
    FOREIGN KEY (ChangedByEmployeeID) REFERENCES Employees(EmployeeID) ON DELETE SET NULL
);
GO

INSERT INTO ClientTypes (Name) VALUES (N'фізична особа'), (N'юридична особа');
GO
INSERT INTO DriverStatuses (Name) VALUES (N'доступний'), (N'у рейсі'), (N'відпустка');
GO
INSERT INTO VehicleStatuses (Name) VALUES (N'доступний'), (N'у дорозі'), (N'потребує ремонту'), (N'в ремонті');
GO
INSERT INTO WarehouseTypes (Name) VALUES (N'центральний'), (N'проміжний');
GO
INSERT INTO OrderStatuses (Name) VALUES (N'прийнято'), (N'у виконанні'), (N'виконано'), (N'скасовано');
GO
INSERT INTO CargoCategories (Name) VALUES (N'стандартний'), (N'крихкий'), (N'небезпечний'), (N'швидкопсувний');
GO
INSERT INTO HistoryEventTypes (Name) VALUES (N'прийнято'), (N'завантажено'), (N'у дорозі'), (N'на складі'), (N'доставлено'), (N'пошкоджено'), (N'скасовано');
GO
INSERT INTO TransactionTypes (Name) VALUES (N'Дохід'), (N'Витрата');
GO
INSERT INTO PaymentMethods (Name) VALUES (N'готівка'), (N'картка'), (N'банківський переказ');
GO
INSERT INTO EmployeePositions (Name) VALUES (N'Водій'), (N'Менеджер'), (N'Логіст'), (N'Комірник'), (N'Директор');
GO
INSERT INTO VehicleTypes (Name) VALUES (N'Тентований'), (N'Рефрижератор'), (N'Ізотермічний'), (N'Малотоннажний');
GO
INSERT INTO TransactionCategories (Name, TransactionTypeID) VALUES 
    (N'Оплата від клієнта', 1),
    (N'Пальне', 2),
    (N'Ремонт транспорту', 2),
    (N'Зарплата', 2),
    (N'Оренда складу', 2),
    (N'Інші витрати', 2);
GO
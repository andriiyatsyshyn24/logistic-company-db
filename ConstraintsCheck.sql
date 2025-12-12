USE LogisticCompany;
GO

INSERT INTO Employees (LastName, FirstName, MiddleName, PositionID, Phone, Salary)
VALUES ('Ivanov1', 'Ivan', 'Petrovich', 1, '+380501234567', 5000.00);

INSERT INTO Employees (LastName, FirstName, MiddleName, PositionID, Phone, Salary)
VALUES ('Ivanov', 'Ivan2', 'Petrovich', 1, '+380501234567', 5000.00);

INSERT INTO Employees (LastName, FirstName, MiddleName, PositionID, Phone, Salary)
VALUES ('Ivanov', 'Ivan', 'Petrovich3', 1, '+380501234567', 5000.00);

INSERT INTO Employees (LastName, FirstName, MiddleName, PositionID, Phone, Salary)
VALUES ('Ivanov', 'Ivan', 'Petrovich', 1, '+38050ABC4567', 5000.00);

INSERT INTO Employees (LastName, FirstName, MiddleName, PositionID, Phone, Email, Salary)
VALUES ('Ivanov', 'Ivan', 'Petrovich', 1, '+380501234567', 'ivanov.mail.com', 5000.00);

INSERT INTO Employees (LastName, FirstName, MiddleName, PositionID, Phone, Salary)
VALUES ('Ivanov', 'Ivan', 'Petrovich', 1, '+380501234567', -100.00);

INSERT INTO Clients (ClientName, ClientTypeID, Address, Phone)
VALUES ('Client1', 1, 'Some Address', '+38050ABC1234');

INSERT INTO Clients (ClientName, ClientTypeID, Address, Phone, Email)
VALUES ('Client2', 1, 'Some Address', '+380501234567', 'client2.mail.com');

INSERT INTO Goods (Name, UnitWeight, UnitVolume, Quantity, CategoryID, CargoID)
VALUES ('Good1', 0, 10, 5, 1, 1);

INSERT INTO Goods (Name, UnitWeight, UnitVolume, Quantity, CategoryID, CargoID)
VALUES ('Good2', 5, 0, 5, 1, 1);

INSERT INTO Goods (Name, UnitWeight, UnitVolume, Quantity, CategoryID, CargoID)
VALUES ('Good3', 5, 10, 0, 1, 1);

INSERT INTO Cargo (TotalWeight, TotalVolume, DeclaredValue, OrderID)
VALUES (0, 10, 1000, 1);

INSERT INTO Cargo (TotalWeight, TotalVolume, DeclaredValue, OrderID)
VALUES (10, 0, 1000, 1);

INSERT INTO Cargo (TotalWeight, TotalVolume, DeclaredValue, OrderID)
VALUES (10, 10, -100, 1);

INSERT INTO Warehouses (Address, VolumeCapacity, CapacityUsed, WarehouseTypeID)
VALUES ('Address1', 1000, 1200, 1);

INSERT INTO Orders (OrderStatusID, Cost, ClientID, RouteID, EmployeeID, OrderDate)
VALUES (1, 1000.00, 1, 1, 1, '2050-01-01');

GO

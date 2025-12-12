USE LogisticCompany;
GO


UPDATE dbo.Employees
SET Salary = 27500.00 
WHERE LastName = N'Сидорова';

UPDATE dbo.Employees
SET DriverStatusID = 2
WHERE LastName = N'Мельник';
GO


UPDATE dbo.Transport
SET
    VehicleStatusID = 1,
    CurrentLocation = N'Склад №1',
    Mileage = Mileage + 540
WHERE RegistrationNumber = N'AA1001BB';


UPDATE dbo.Transport
SET
    VehicleStatusID = 1,
    CurrentLocation = N'Склад №1'
WHERE RegistrationNumber = N'CE3003HH';
GO

UPDATE dbo.Orders
SET OrderStatusID = 3  
WHERE OrderID = 2;

UPDATE dbo.Orders
SET OrderStatusID = 2  
WHERE OrderID = 3;
GO

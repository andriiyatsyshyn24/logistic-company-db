USE LogisticCompany;
GO

SELECT *,
    ValidFrom,
    ValidTo
FROM
    dbo.Employees FOR SYSTEM_TIME ALL
ORDER BY
    EmployeeID, ValidFrom DESC;

SELECT
    RegistrationNumber,
    VehicleStatusID,
    CurrentLocation,
    Mileage,
    ValidFrom,
    ValidTo
FROM
    dbo.Transport FOR SYSTEM_TIME ALL
WHERE
    RegistrationNumber IN (N'AA1001BB', N'CE3003HH')
ORDER BY
    RegistrationNumber, ValidFrom DESC;
GO

SELECT
    OrderID,
    OrderStatusID,
    Cost,
    ValidFrom,
    ValidTo
FROM
    dbo.Orders FOR SYSTEM_TIME ALL
WHERE
    OrderID IN (2, 3)
ORDER BY
    OrderID, ValidFrom DESC;
GO

DECLARE @TimeYesterday DATETIME2 = DATEADD(day, -1, GETDATE());

SELECT
    OrderID,
    OrderStatusID,
    Cost
FROM
    dbo.Orders FOR SYSTEM_TIME AS OF @TimeYesterday
WHERE
    OrderID = 2;
GO

DECLARE @SpecificTime DATETIME2 = '2025-11-10 10:00:00';

SELECT
    LastName,
    Salary,
    ValidFrom,
    ValidTo
FROM
    dbo.Employees FOR SYSTEM_TIME AS OF @SpecificTime
WHERE
    LastName IN (N'Сидорова', N'Мельник');
GO

DECLARE @StartRange DATETIME2 = DATEADD(day, -8, GETDATE());
DECLARE @EndRange DATETIME2 = DATEADD(day, -1, GETDATE());

SELECT
    RegistrationNumber,
    VehicleStatusID,
    CurrentLocation,
    ValidFrom,
    ValidTo
FROM
    dbo.Transport FOR SYSTEM_TIME BETWEEN @StartRange AND @EndRange
ORDER BY
    RegistrationNumber, ValidFrom;
GO

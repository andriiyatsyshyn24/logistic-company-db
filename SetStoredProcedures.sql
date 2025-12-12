CREATE OR ALTER PROCEDURE dbo.sp_SetEmployee
    @EmployeeID INT = NULL OUTPUT,
    @LastName NVARCHAR(100) = NULL,
    @FirstName NVARCHAR(100) = NULL,
    @MiddleName NVARCHAR(100) = NULL,
    @PositionID INT = NULL,
    @Phone NVARCHAR(20) = NULL,
    @Email NVARCHAR(100) = NULL,
    @Qualification NVARCHAR(500) = NULL,
    @DriverStatusID INT = NULL,
    @Salary DECIMAL(12,2) = NULL
AS
BEGIN
    BEGIN TRY
        IF @PositionID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.EmployeePositions WHERE PositionID = @PositionID)
            BEGIN
                RAISERROR('Помилка: Вказаного типу посаду (ID=%d) не існує.', 16, 1, @PositionID);
                RETURN;
            END
        IF @DriverStatusID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.DriverStatuses WHERE DriverStatusID = @DriverStatusID)
        BEGIN
            RAISERROR('Помилка: Вказаного статусу водія (ID=%d) не існує.', 16, 1, @DriverStatusID);
            RETURN;
        END
        IF @EmployeeID IS NULL
        BEGIN
            IF @LastName IS NULL OR @FirstName IS NULL OR @Phone IS NULL OR @PositionID IS NULL
            BEGIN
                 RAISERROR('Прізвище, Ім''я, Телефон та посада є обов''язковими полями', 16, 1);
                 RETURN;
            END
            INSERT INTO dbo.Employees(LastName, FirstName, MiddleName, PositionID, Phone, Email, Qualification, DriverStatusID, Salary)
            VALUES(@LastName, @FirstName, @MiddleName, @PositionID, @Phone, @Email, @Qualification, @DriverStatusID, @Salary)

            SET @EmployeeID = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeID = @EmployeeID)
            BEGIN
                RAISERROR('Помилка: Працівника з ID %d не знайдено.', 16, 1, @EmployeeID);
                RETURN;
            END
            UPDATE TOP(1) dbo.Employees
            SET LastName = ISNULL(@LastName, LastName),
                FirstName = ISNULL(@FirstName, FirstName),
                MiddleName = ISNULL(@MiddleName, MiddleName),
                PositionID = ISNULL(@PositionID, PositionID),
                Phone = ISNULL(@Phone, Phone),
                Email = ISNULL(@Email, Email),
                Qualification = ISNULL(@Qualification, Qualification),
                DriverStatusID = ISNULL(@DriverStatusID, DriverStatusID),
                Salary = ISNULL(@Salary, Salary)
            WHERE EmployeeID = @EmployeeID
        END
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE()
    END CATCH
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_SetClient
    @ClientID INT = NULL OUTPUT,
    @ClientName NVARCHAR(255) = NULL,
    @ClientTypeID INT = NULL,
    @Address NVARCHAR(500) = NULL,
    @Phone NVARCHAR(20) = NULL,
    @Email NVARCHAR(100) = NULL
AS
BEGIN
    BEGIN TRY
        IF @ClientTypeID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.ClientTypes WHERE ClientTypeID = @ClientTypeID)
        BEGIN
            RAISERROR('Помилка: Вказаного типу клієнта (ID=%d) не існує.', 16, 1, @ClientTypeID);
            RETURN;
        END

        IF @ClientID IS NULL
        BEGIN
            IF @ClientName IS NULL OR @ClientTypeID IS NULL OR @Address IS NULL OR @Phone IS NULL
            BEGIN
                 RAISERROR('Назва, Тип, Адреса та Телефон є обов''язковими полями.', 16, 1);
                 RETURN;
            END

            INSERT INTO dbo.Clients(ClientName, ClientTypeID, Address, Phone, Email)
            VALUES(@ClientName, @ClientTypeID, @Address, @Phone, @Email)

            SET @ClientID = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Clients WHERE ClientID = @ClientID)
            BEGIN
                RAISERROR('Помилка: Клієнта з ID %d не знайдено.', 16, 1, @ClientID);
                RETURN;
            END

            UPDATE TOP(1) dbo.Clients
            SET ClientName   = ISNULL(@ClientName, ClientName),
                ClientTypeID = ISNULL(@ClientTypeID, ClientTypeID),
                Address      = ISNULL(@Address, Address),
                Phone        = ISNULL(@Phone, Phone),
                Email        = ISNULL(@Email, Email)
            WHERE ClientID = @ClientID
        END
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE()
    END CATCH
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_SetOrder
    @OrderID INT = NULL OUTPUT,
    @OrderDate DATETIME2 = NULL,
    @OrderStatusID INT = NULL,
    @Cost DECIMAL(12,2) = NULL,
    @ClientID INT = NULL,
    @RouteID INT = NULL,
    @EmployeeID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @OrderStatusID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.OrderStatuses WHERE OrderStatusID = @OrderStatusID)
        BEGIN
            RAISERROR('Помилка: Статусу замовлення (ID=%d) не існує.', 16, 1, @OrderStatusID);
            RETURN;
        END

        IF @ClientID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Clients WHERE ClientID = @ClientID)
        BEGIN
            RAISERROR('Помилка: Клієнта (ID=%d) не існує.', 16, 1, @ClientID);
            RETURN;
        END

        IF @RouteID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Routes WHERE RouteID = @RouteID)
        BEGIN
            RAISERROR('Помилка: Маршруту (ID=%d) не існує.', 16, 1, @RouteID);
            RETURN;
        END

        IF @EmployeeID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeID = @EmployeeID)
        BEGIN
            RAISERROR('Помилка: Працівника (ID=%d) не існує.', 16, 1, @EmployeeID);
            RETURN;
        END

        IF @OrderID IS NULL
        BEGIN
            IF @Cost IS NULL OR @ClientID IS NULL OR @RouteID IS NULL OR @EmployeeID IS NULL
            BEGIN
                 RAISERROR('Вартість, Клієнт, Маршрут та Працівник є обов''язковими полями.', 16, 1);
                 RETURN;
            END

            INSERT INTO dbo.Orders(OrderDate, OrderStatusID, Cost, ClientID, RouteID, EmployeeID)
            VALUES(ISNULL(@OrderDate, GETDATE()), ISNULL(@OrderStatusID, 1), @Cost, @ClientID, @RouteID, @EmployeeID)

            SET @OrderID = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Orders WHERE OrderID = @OrderID)
            BEGIN
                RAISERROR('Помилка: Замовлення з ID %d не знайдено.', 16, 1, @OrderID);
                RETURN;
            END

            UPDATE TOP(1) dbo.Orders
            SET OrderDate     = ISNULL(@OrderDate, OrderDate),
                OrderStatusID = ISNULL(@OrderStatusID, OrderStatusID),
                Cost          = ISNULL(@Cost, Cost),
                ClientID      = ISNULL(@ClientID, ClientID),
                RouteID       = ISNULL(@RouteID, RouteID),
                EmployeeID    = ISNULL(@EmployeeID, EmployeeID)
            WHERE OrderID = @OrderID
        END
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE()
    END CATCH
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_SetTransport
    @TransportID INT = NULL OUTPUT,
    @VehicleTypeID INT = NULL,
    @WeightCapacity DECIMAL(10, 2) = NULL,
    @RegistrationNumber NVARCHAR(20) = NULL,
    @VehicleStatusID INT = NULL,
    @Mileage BIGINT = NULL,
    @CurrentLocation NVARCHAR(255) = NULL
AS
BEGIN
    BEGIN TRY
        IF @VehicleTypeID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.VehicleTypes WHERE VehicleTypeID = @VehicleTypeID)
        BEGIN
            RAISERROR('Помилка: Типу транспорту (ID=%d) не існує.', 16, 1, @VehicleTypeID);
            RETURN;
        END

        IF @VehicleStatusID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.VehicleStatuses WHERE VehicleStatusID = @VehicleStatusID)
        BEGIN
            RAISERROR('Помилка: Статусу транспорту (ID=%d) не існує.', 16, 1, @VehicleStatusID);
            RETURN;
        END

        IF @TransportID IS NULL
        BEGIN
            IF @VehicleTypeID IS NULL OR @WeightCapacity IS NULL OR @RegistrationNumber IS NULL OR @VehicleStatusID IS NULL
            BEGIN
                 RAISERROR('Тип, Вантажопідйомність, Номер та Статус є обов''язковими полями.', 16, 1);
                 RETURN;
            END

            INSERT INTO dbo.Transport(VehicleTypeID, WeightCapacity, RegistrationNumber, VehicleStatusID, Mileage, CurrentLocation)
            VALUES(@VehicleTypeID, @WeightCapacity, @RegistrationNumber, @VehicleStatusID, @Mileage, @CurrentLocation)

            SET @TransportID = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Transport WHERE TransportID = @TransportID)
            BEGIN
                RAISERROR('Помилка: Транспорт з ID %d не знайдено.', 16, 1, @TransportID);
                RETURN;
            END

            UPDATE TOP(1) dbo.Transport
            SET VehicleTypeID      = ISNULL(@VehicleTypeID, VehicleTypeID),
                WeightCapacity     = ISNULL(@WeightCapacity, WeightCapacity),
                RegistrationNumber = ISNULL(@RegistrationNumber, RegistrationNumber),
                VehicleStatusID    = ISNULL(@VehicleStatusID, VehicleStatusID),
                Mileage            = ISNULL(@Mileage, Mileage),
                CurrentLocation    = ISNULL(@CurrentLocation, CurrentLocation)
            WHERE TransportID = @TransportID
        END
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE()
    END CATCH
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_SetWarehouse
    @WarehouseID INT = NULL OUTPUT,
    @Address NVARCHAR(500) = NULL,
    @VolumeCapacity DECIMAL(12, 2) = NULL,
    @CapacityUsed DECIMAL(12, 2) = NULL,
    @WarehouseTypeID INT = NULL,
    @ResponsibleEmployeeID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @WarehouseTypeID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.WarehouseTypes WHERE WarehouseTypeID = @WarehouseTypeID)
        BEGIN
            RAISERROR('Помилка: Типу складу (ID=%d) не існує.', 16, 1, @WarehouseTypeID);
            RETURN;
        END

        IF @ResponsibleEmployeeID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeID = @ResponsibleEmployeeID)
        BEGIN
            RAISERROR('Помилка: Відповідального працівника (ID=%d) не існує.', 16, 1, @ResponsibleEmployeeID);
            RETURN;
        END

        IF @WarehouseID IS NULL
        BEGIN
            IF @Address IS NULL OR @WarehouseTypeID IS NULL
            BEGIN
                 RAISERROR('Адреса та Тип складу є обов''язковими полями.', 16, 1);
                 RETURN;
            END

            INSERT INTO dbo.Warehouses(Address, VolumeCapacity, CapacityUsed, WarehouseTypeID, ResponsibleEmployeeID)
            VALUES(@Address, @VolumeCapacity, @CapacityUsed, @WarehouseTypeID, @ResponsibleEmployeeID)

            SET @WarehouseID = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Warehouses WHERE WarehouseID = @WarehouseID)
            BEGIN
                RAISERROR('Помилка: Склад з ID %d не знайдено.', 16, 1, @WarehouseID);
                RETURN;
            END

            UPDATE TOP(1) dbo.Warehouses
            SET Address               = ISNULL(@Address, Address),
                VolumeCapacity        = ISNULL(@VolumeCapacity, VolumeCapacity),
                CapacityUsed          = ISNULL(@CapacityUsed, CapacityUsed),
                WarehouseTypeID       = ISNULL(@WarehouseTypeID, WarehouseTypeID),
                ResponsibleEmployeeID = ISNULL(@ResponsibleEmployeeID, ResponsibleEmployeeID)
            WHERE WarehouseID = @WarehouseID
        END
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE()
    END CATCH
END
GO




DECLARE @ClientID_Out INT;
EXEC dbo.sp_SetClient
     @ClientID = @ClientID_Out OUTPUT
    --,@ClientName = N'ТОВ "Глобал Трейд"'      
    --,@ClientTypeID = 1                        
    --,@Address = N'м. Київ, вул. Садова 5' 
    --,@Phone = N'+380441234568'         
    --,@Email = N'contact@globaltrade.ua';

PRINT 'Client ID: ' + ISNULL(CAST(@ClientID_Out AS NVARCHAR(20)), 'NULL');
GO



DECLARE @EmployeeID_Out INT;
EXEC dbo.sp_SetEmployee
     @EmployeeID = @EmployeeID_Out OUTPUT
    --,@LastName = N'Бондаренко'      
    --,@FirstName = N'Петро'                
    --,@Phone = N'+380671112233'     
    --,@PositionID = 1                  
    --,@MiddleName = N'Олексійович'
    --,@Email = N'petro.b@logistics.com'
    --,@Qualification = N'Категорія C, E'
    --,@DriverStatusID = 1                     
    --,@Salary = 25000.00;

PRINT 'Employee ID: ' + ISNULL(CAST(@EmployeeID_Out AS NVARCHAR(20)), 'NULL');
GO


DECLARE @TransportID_Out INT;

EXEC dbo.sp_SetTransport
     @TransportID = @TransportID_Out OUTPUT
    --,@VehicleTypeID = 1              
    --,@WeightCapacity = 5000.00            
    --,@RegistrationNumber = N'AA1234BH'       
    --,@VehicleStatusID = 1                   
    --,@Mileage = 120500
    --,@CurrentLocation = N'Автобаза №1';

PRINT 'Transport ID: ' + ISNULL(CAST(@TransportID_Out AS NVARCHAR(20)), 'NULL');
GO


DECLARE @WarehouseID_Out INT;
EXEC dbo.sp_SetWarehouse
     @WarehouseID = @WarehouseID_Out OUTPUT
    --,@Address = N'м. Львів, вул. Городоцька 100' 
    --,@WarehouseTypeID = 1                               
    --,@VolumeCapacity = 10000.00
    --,@CapacityUsed = 2500.00
    --,@ResponsibleEmployeeID = 1;      

PRINT 'Warehouse ID: ' + ISNULL(CAST(@WarehouseID_Out AS NVARCHAR(20)), 'NULL');
GO


DECLARE @OrderID_Out INT;
EXEC dbo.sp_SetOrder
     @OrderID = @OrderID_Out OUTPUT
    --,@Cost = 15000.00
    --,@ClientID = 1          
    --,@RouteID = 1          
    --,@EmployeeID = 1           
    --,@OrderDate = '2023-10-25 14:30:00'
    --,@OrderStatusID = 1;                 

PRINT 'Order ID: ' + ISNULL(CAST(@OrderID_Out AS NVARCHAR(20)), 'NULL');
GO
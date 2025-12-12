USE LogisticCompany;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GetOrders
    @OrderID INT = NULL,
    @ClientName NVARCHAR(255) = NULL,
    @StatusName NVARCHAR(50) = NULL,
    @PageSize INT = 10,
    @PageNumber INT = 1,
    @SortColumn VARCHAR(128) = 'OrderID', 
    @SortDirection BIT = 0              
AS
BEGIN
    SET NOCOUNT ON;

    IF @OrderID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Orders WHERE OrderID = @OrderID)
    BEGIN
        PRINT 'Incorrect value of @OrderID';
        RETURN;
    END

    IF @OrderID IS NOT NULL
    BEGIN
        SELECT
            CH.EventDateTime AS EventDateTime,
            HET.Name AS EventDescription,
            CH.LocationDescription AS CurrentLocation,
        
            CA.CargoID AS CargoID,
            CA.Description AS CargoDescription,
            RS.RouteSegmentID AS SegmentID,
            DepLoc.Name AS DepartureLocationName,
            DestLoc.Name AS DestinationLocationName, 
        
            E.LastName AS EmployeeLastName,
            NULL AS Notes
        FROM
            CargoHistory CH
        JOIN
            HistoryEventTypes HET ON CH.EventTypeID = HET.EventTypeID
        JOIN
            Cargo CA ON CH.CargoID = CA.CargoID
        LEFT JOIN
            Employees E ON CH.EmployeeID = E.EmployeeID
        LEFT JOIN
            RouteSegments RS ON CH.SegmentID = RS.RouteSegmentID
        LEFT JOIN
            Locations DepLoc ON RS.DepartureLocationID = DepLoc.LocationID
        LEFT JOIN
            Locations DestLoc ON RS.DestinationLocationID = DestLoc.LocationID
        WHERE
            CA.OrderID = @OrderID
        ORDER BY
            CH.EventDateTime;

        RETURN;
    END

    SELECT
        O.OrderID,
        O.OrderDate,
        O.Cost,
        C.ClientName,
        OS.Name AS StatusName,
        R.TotalDistance,
        E.LastName AS EmployeeLastName
    FROM
        Orders O
    JOIN Clients C ON O.ClientID = C.ClientID
    JOIN OrderStatuses OS ON O.OrderStatusID = OS.OrderStatusID
    JOIN Routes R ON O.RouteID = R.RouteID
    JOIN Employees E ON O.EmployeeID = E.EmployeeID
    WHERE
        (O.OrderID = @OrderID OR @OrderID IS NULL)
        AND (C.ClientName LIKE @ClientName + '%' OR @ClientName IS NULL)
        AND (OS.Name = @StatusName OR @StatusName IS NULL)
    ORDER BY
        CASE WHEN @SortDirection = 0 THEN
            CASE @SortColumn
                WHEN 'OrderID'      THEN RIGHT('          ' + CAST(O.OrderID AS NVARCHAR(50)), 10)
                WHEN 'Cost'         THEN RIGHT('          ' + CAST(O.Cost AS NVARCHAR(50)), 10)
                WHEN 'OrderDate'    THEN CAST(O.OrderDate AS NVARCHAR(50))
                WHEN 'ClientName'   THEN C.ClientName
            END
        END ASC,
        CASE WHEN @SortDirection = 1 THEN
            CASE @SortColumn
                WHEN 'OrderID'      THEN RIGHT('          ' + CAST(O.OrderID AS NVARCHAR(50)), 10)
                WHEN 'Cost'         THEN RIGHT('          ' + CAST(O.Cost AS NVARCHAR(50)), 10)
                WHEN 'OrderDate'    THEN CAST(O.OrderDate AS NVARCHAR(50))
                WHEN 'ClientName'   THEN C.ClientName
            END
        END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_GetEmployees
    @EmployeeID INT = NULL,
    @EmployeeName NVARCHAR(100) = NULL,
    @PositionName NVARCHAR(50) = NULL,
    @PageSize INT = 10,
    @PageNumber INT = 1,
    @SortColumn VARCHAR(128) = 'EmployeeID', 
    @SortDirection BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @EmployeeID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Employees WHERE EmployeeID = @EmployeeID)
    BEGIN
        PRINT 'Incorrect value of @EmployeeID';
        RETURN;
    END

    SELECT
        E.EmployeeID,
        E.LastName,
        E.FirstName,
        EP.Name AS PositionName,
        E.Salary,
        DS.Name AS DriverStatus
    FROM
        Employees E
    INNER JOIN EmployeePositions EP ON E.PositionID = EP.PositionID
    LEFT JOIN DriverStatuses DS ON E.DriverStatusID = DS.DriverStatusID
    WHERE
        (E.EmployeeID = @EmployeeID OR @EmployeeID IS NULL)
        AND (E.LastName LIKE @EmployeeName + '%' OR E.FirstName LIKE @EmployeeName + '%' OR @EmployeeName IS NULL)
        AND (EP.Name = @PositionName OR @PositionName IS NULL)
    ORDER BY
        CASE WHEN @SortDirection = 0 THEN
            CASE @SortColumn
                WHEN 'EmployeeID'   THEN RIGHT('          ' + CAST(E.EmployeeID AS NVARCHAR(50)), 10)
                WHEN 'LastName'     THEN E.LastName
                WHEN 'Salary'       THEN RIGHT('          ' + CAST(E.Salary AS NVARCHAR(50)), 10)
                WHEN 'PositionName' THEN EP.Name
            END
        END ASC,
        CASE WHEN @SortDirection = 1 THEN
            CASE @SortColumn
                WHEN 'EmployeeID'   THEN RIGHT('          ' + CAST(E.EmployeeID AS NVARCHAR(50)), 10)
                WHEN 'LastName'     THEN E.LastName
                WHEN 'Salary'       THEN RIGHT('          ' + CAST(E.Salary AS NVARCHAR(50)), 10)
                WHEN 'PositionName' THEN EP.Name
            END
        END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO



CREATE OR ALTER PROCEDURE dbo.sp_GetTransportStatus
    @RegistrationNumber NVARCHAR(15) = NULL,
    @VehicleTypeName NVARCHAR(50) = NULL,
    @StatusName NVARCHAR(50) = NULL,
    @PageSize INT = 10,
    @PageNumber INT = 1,
    @SortColumn VARCHAR(128) = 'RegistrationNumber', 
    @SortDirection BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @RegistrationNumber IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Transport WHERE RegistrationNumber = @RegistrationNumber)
    BEGIN
        PRINT 'Incorrect value of @RegistrationNumber';
        RETURN;
    END

    SELECT
        T.RegistrationNumber,
        VT.Name AS VehicleType,
        T.WeightCapacity,
        T.Mileage,
        VS.Name AS CurrentStatus,
        T.CurrentLocation
    FROM
        Transport T
    INNER JOIN VehicleTypes VT ON T.VehicleTypeID = VT.VehicleTypeID
    INNER JOIN VehicleStatuses VS ON T.VehicleStatusID = VS.VehicleStatusID 
    WHERE
        (T.RegistrationNumber = @RegistrationNumber OR @RegistrationNumber IS NULL)
        AND (VT.Name = @VehicleTypeName OR @VehicleTypeName IS NULL)
        AND (VS.Name = @StatusName OR @StatusName IS NULL)
    ORDER BY
        CASE WHEN @SortDirection = 0 THEN
            CASE @SortColumn
                WHEN 'RegistrationNumber'   THEN T.RegistrationNumber
                WHEN 'Mileage'              THEN RIGHT('          ' + CAST(T.Mileage AS NVARCHAR(50)), 10)
                WHEN 'WeightCapacity'       THEN RIGHT('          ' + CAST(T.WeightCapacity AS NVARCHAR(50)), 10)
            END
        END ASC,
        CASE WHEN @SortDirection = 1 THEN
            CASE @SortColumn
                WHEN 'RegistrationNumber'   THEN T.RegistrationNumber
                WHEN 'Mileage'              THEN RIGHT('          ' + CAST(T.Mileage AS NVARCHAR(50)), 10)
                WHEN 'WeightCapacity'       THEN RIGHT('          ' + CAST(T.WeightCapacity AS NVARCHAR(50)), 10)
            END
        END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO




EXEC dbo.sp_GetOrders
     @OrderID = 1,                              
     @ClientName = NULL,                            
     --@StatusName = N'виконано',                     -- Фільтр за назвою статусу (наприклад, 'прийнято', 'у виконанні', 'виконано')
     @PageSize = 5,                               
     @PageNumber = 1,                               
     @SortColumn = 'Cost',                          -- Колонка для сортування: 'OrderID', 'Cost', 'OrderDate', 'ClientName'
     @SortDirection = 0                               

EXEC dbo.sp_GetEmployees
     @EmployeeID = NULL,                             
     @EmployeeName = NULL,                           
     @PositionName = N'Водій',                        -- Фільтр за назвою посади (наприклад, 'Водій', 'Менеджер', 'Логіст')
     @PageSize = 10,                                 
     @PageNumber = 1,                            
     @SortColumn = 'EmployeeID',                        -- Колонка для сортування: 'EmployeeID', 'LastName', 'Salary', 'PositionName'
     @SortDirection = 0                         

EXEC dbo.sp_GetTransportStatus
     @RegistrationNumber = NULL,                  
     @VehicleTypeName = NULL,                            -- Фільтр за типом транспортного засобу (наприклад, 'Тентований', 'Рефрижератор')
     @StatusName = N'Доступний',                        -- Фільтр за статусом транспорту (наприклад, 'доступний', 'у дорозі', 'потребує ремонту')
     @PageSize = 10,                                    
     @PageNumber = 1,                                
     @SortColumn = 'RegistrationNumber',                 -- Колонка для сортування: 'RegistrationNumber', 'Mileage', 'WeightCapacity'
     @SortDirection = 0                               


USE LogisticCompany;
GO

SELECT
    E.EmployeeID,
    E.LastName,
    E.FirstName,
    E.MiddleName,
    EP.Name AS Position,
    E.Phone,
    E.Email,
    E.Qualification,
    DS.Name AS DriverStatus,
    E.Salary
FROM Employees E
JOIN EmployeePositions EP ON E.PositionID = EP.PositionID
LEFT JOIN DriverStatuses DS ON E.DriverStatusID = DS.DriverStatusID;
GO

SELECT
    C.ClientID,
    C.ClientName,
    CT.Name AS ClientType,
    C.Address,
    C.Phone,
    C.Email
FROM Clients C
JOIN ClientTypes CT ON C.ClientTypeID = CT.ClientTypeID;
GO

SELECT
    T.TransportID,
    VT.Name AS VehicleType,
    T.WeightCapacity,
    T.RegistrationNumber,
    VS.Name AS VehicleStatus,
    T.Mileage,
    T.CurrentLocation
FROM Transport T
JOIN VehicleTypes VT ON T.VehicleTypeID = VT.VehicleTypeID
JOIN VehicleStatuses VS ON T.VehicleStatusID = VS.VehicleStatusID;
GO

SELECT
    W.WarehouseID,
    W.Address,
    W.VolumeCapacity,
    W.CapacityUsed,
    WT.Name AS WarehouseType,
    ISNULL(E.LastName + N' ' + E.FirstName, N'Не призначено') AS ResponsibleEmployee
FROM Warehouses W
JOIN WarehouseTypes WT ON W.WarehouseTypeID = WT.WarehouseTypeID
LEFT JOIN Employees E ON W.ResponsibleEmployeeID = E.EmployeeID;
GO

SELECT
    L.LocationID,
    L.Name AS LocationName,
    L.Address,
    W.WarehouseID,
    WT.Name AS WarehouseType
FROM Locations L
LEFT JOIN Warehouses W ON L.WarehouseID = W.WarehouseID
LEFT JOIN WarehouseTypes WT ON W.WarehouseTypeID = WT.WarehouseTypeID;
GO

SELECT
    R.RouteID,
    L1.Name AS DepartureLocation,
    L1.Address AS DepartureAddress,
    L2.Name AS DestinationLocation,
    L2.Address AS DestinationAddress,
    R.TotalDistance,
    R.EstimatedTime AS EstimatedTime_Hours
FROM Routes R
JOIN Locations L1 ON R.DepartureLocationID = L1.LocationID
JOIN Locations L2 ON R.DestinationLocationID = L2.LocationID;
GO

SELECT
    O.OrderID,
    O.OrderDate,
    OS.Name AS OrderStatus,
    O.Cost,
    C.ClientName,
    R.RouteID,
    L1.Name AS RouteStartName,
    L1.Address AS RouteStartAddress,
    L2.Name AS RouteEndName,
    L2.Address AS RouteEndAddress,
    E.LastName + N' ' + E.FirstName AS ManagerName
FROM Orders O
JOIN OrderStatuses OS ON O.OrderStatusID = OS.OrderStatusID
JOIN Clients C ON O.ClientID = C.ClientID
JOIN Routes R ON O.RouteID = R.RouteID
JOIN Locations L1 ON R.DepartureLocationID = L1.LocationID
JOIN Locations L2 ON R.DestinationLocationID = L2.LocationID
JOIN Employees E ON O.EmployeeID = E.EmployeeID;
GO

GO

SELECT
    C.CargoID,
    C.OrderID,
    C.Description AS CargoDescription,
    C.TotalWeight,
    C.TotalVolume,
    C.DeclaredValue,
    OS.Name AS CurrentOrderStatus
FROM Cargo C
JOIN Orders O ON C.OrderID = O.OrderID
JOIN OrderStatuses OS ON O.OrderStatusID = OS.OrderStatusID;
GO

SELECT
    G.GoodID,
    G.Name AS GoodName,
    G.Description AS GoodDescription,
    G.UnitWeight,
    G.UnitVolume,
    G.Quantity,
    CC.Name AS CargoCategory,
    G.CargoID
FROM Goods G
JOIN Cargo C ON G.CargoID = C.CargoID
JOIN CargoCategories CC ON G.CategoryID = CC.CategoryID;
GO

SELECT
    RS.RouteSegmentID,
    RS.RouteID,
    RS.SegmentOrder,
    L1.Name AS SegmentStart,
    L1.Address AS StartAddress,
    L2.Name AS SegmentEnd,
    L2.Address AS EndAddress,
    RS.Distance,
    RS.EstimatedTime AS EstimatedTime_Hours,
    ISNULL(T.RegistrationNumber, N'Не призначено') AS TransportRegNumber,
    ISNULL(E.LastName + N' ' + E.FirstName, N'Не призначено') AS DriverName
FROM RouteSegments RS
JOIN Locations L1 ON RS.DepartureLocationID = L1.LocationID
JOIN Locations L2 ON RS.DestinationLocationID = L2.LocationID
LEFT JOIN Transport T ON RS.TransportID = T.TransportID
LEFT JOIN Employees E ON RS.DriverID = E.EmployeeID;
GO


SELECT
    T.TransactionID,
    T.TransactionDate,
    T.Amount,
    TT.Name AS TransactionType,
    TC.Name AS Category,
    PM.Name AS PaymentMethod,
    T.Description AS TransactionDescription,
    T.OrderID,
    TR.RegistrationNumber AS TransportReg,
    E.LastName AS EmployeeLastName,
    W.Address AS WarehouseAddress
FROM Transactions T
JOIN TransactionCategories TC ON T.CategoryID = TC.CategoryID
JOIN TransactionTypes TT ON TC.TransactionTypeID = TT.TransactionTypeID
LEFT JOIN PaymentMethods PM ON T.PaymentMethodID = PM.PaymentMethodID
LEFT JOIN Transport TR ON T.TransportID = TR.TransportID
LEFT JOIN Employees E ON T.EmployeeID = E.EmployeeID
LEFT JOIN Warehouses W ON T.WarehouseID = W.WarehouseID;
GO

SELECT
    CH.HistoryID,
    CH.CargoID,
    CH.EventDateTime,
    HET.Name AS EventType,
    CH.LocationDescription,
    E.LastName + N' ' + E.FirstName AS RecordedBy,
    CH.SegmentID
FROM CargoHistory CH
JOIN HistoryEventTypes HET ON CH.EventTypeID = HET.EventTypeID
LEFT JOIN Employees E ON CH.EmployeeID = E.EmployeeID;
GO

SELECT
    OSH.HistoryID,
    OSH.OrderID,
    OSH.ChangeDate,
    OS.Name AS NewStatus,
    OSH.Notes,
    E.LastName + N' ' + E.FirstName AS ChangedBy
FROM OrderStatusHistory OSH
JOIN OrderStatuses OS ON OSH.StatusID = OS.OrderStatusID
LEFT JOIN Employees E ON OSH.ChangedByEmployeeID = E.EmployeeID;
GO

SELECT
    VSH.HistoryID,
    VSH.TransportID,
    T.RegistrationNumber,
    VSH.ChangeDate,
    VS.Name AS NewStatus,
    VSH.Notes,
    E.LastName + N' ' + E.FirstName AS ChangedBy
FROM VehicleStatusHistory VSH
JOIN Transport T ON VSH.TransportID = T.TransportID
JOIN VehicleStatuses VS ON VSH.StatusID = VS.VehicleStatusID
LEFT JOIN Employees E ON VSH.ChangedByEmployeeID = E.EmployeeID;
GO

SELECT
    DSH.HistoryID,
    DSH.EmployeeID,
    E_Driver.LastName + N' ' + E_Driver.FirstName AS DriverName,
    DSH.ChangeDate,
    DS.Name AS NewStatus,
    DSH.Notes,
    E_Changer.LastName + N' ' + E_Changer.FirstName AS ChangedBy
FROM DriverStatusHistory DSH
JOIN Employees E_Driver ON DSH.EmployeeID = E_Driver.EmployeeID
JOIN DriverStatuses DS ON DSH.StatusID = DS.DriverStatusID
LEFT JOIN Employees E_Changer ON DSH.ChangedByEmployeeID = E_Changer.EmployeeID;
GO

SELECT * FROM ClientTypes;
SELECT * FROM DriverStatuses;
SELECT * FROM VehicleStatuses;
SELECT * FROM WarehouseTypes;
SELECT * FROM OrderStatuses;
SELECT * FROM CargoCategories;
SELECT * FROM HistoryEventTypes;
SELECT * FROM TransactionTypes;
SELECT * FROM PaymentMethods;
SELECT * FROM EmployeePositions;
SELECT * FROM VehicleTypes;
SELECT * FROM TransactionCategories TC JOIN TransactionTypes TT ON TC.TransactionTypeID = TT.TransactionTypeID;
GO
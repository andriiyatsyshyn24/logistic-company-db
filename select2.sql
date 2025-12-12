USE LogisticCompany;
GO

SELECT e.EmployeeID, e.LastName, e.FirstName, e.Phone
FROM Employees AS e
JOIN EmployeePositions AS ep ON e.PositionID = ep.PositionID
WHERE ep.Name = N'Менеджер';

SELECT 
    ClientID, 
    ClientName, 
    Address, 
    Phone
FROM Clients
WHERE Address LIKE N'%Київ%';

SELECT 
    CargoID, 
    Description, 
    TotalWeight, 
    DeclaredValue
FROM Cargo
WHERE DeclaredValue > 50000;

SELECT 
    o.OrderID,
    o.OrderDate,
    os.Name AS OrderStatus,
    c.ClientName,
    e.LastName + ' ' + e.FirstName AS ResponsibleEmployee,
    r.TotalDistance,
    r.EstimatedTime
FROM Orders AS o
JOIN Clients AS c ON o.ClientID = c.ClientID
JOIN Employees AS e ON o.EmployeeID = e.EmployeeID
JOIN Routes AS r ON o.RouteID = r.RouteID
JOIN OrderStatuses AS os ON o.OrderStatusID = os.OrderStatusID
WHERE os.Name IN (N'прийнято', N'у виконанні');

SELECT
    t.TransportID,
    t.RegistrationNumber,
    vt.Name AS VehicleType,
    vs.Name AS VehicleStatus
FROM Transport AS t
JOIN VehicleTypes AS vt ON t.VehicleTypeID = vt.VehicleTypeID
JOIN VehicleStatuses AS vs ON t.VehicleStatusID = vs.VehicleStatusID
WHERE vs.Name = N'в ремонті';

SELECT 
    w.WarehouseID,
    wt.Name AS WarehouseType,
    w.Address,
    w.VolumeCapacity,
    w.CapacityUsed,
    (w.CapacityUsed * 100 / w.VolumeCapacity) AS UsedPercent,
    e.LastName + ' ' + e.FirstName AS Responsible
FROM Warehouses AS w
JOIN WarehouseTypes AS wt ON w.WarehouseTypeID = wt.WarehouseTypeID
LEFT JOIN Employees AS e ON w.ResponsibleEmployeeID = e.EmployeeID;

SELECT 
    ch.HistoryID,
    c.Description AS CargoDescription,
    het.Name AS EventType,
    ch.EventDateTime,
    ch.LocationDescription,
    e.LastName + ' ' + e.FirstName AS Employee
FROM CargoHistory AS ch
JOIN Cargo AS c ON ch.CargoID = c.CargoID
JOIN HistoryEventTypes AS het ON ch.EventTypeID = het.EventTypeID
LEFT JOIN Employees AS e ON ch.EmployeeID = e.EmployeeID
WHERE c.CargoID = 1
ORDER BY ch.EventDateTime;

SELECT 
    t.TransactionID,
    tt.Name AS TransactionType,
    tc.Name AS TransactionCategory,
    t.Amount,
    pm.Name AS PaymentMethod,
    o.OrderID,
    w.Address AS Warehouse,
    tr.RegistrationNumber AS Transport,
    e.LastName + ' ' + e.FirstName AS Employee,
    t.TransactionDate
FROM Transactions AS t
JOIN TransactionCategories AS tc ON t.CategoryID = tc.CategoryID
JOIN TransactionTypes AS tt ON tc.TransactionTypeID = tt.TransactionTypeID
LEFT JOIN PaymentMethods AS pm ON t.PaymentMethodID = pm.PaymentMethodID
LEFT JOIN Orders AS o ON t.OrderID = o.OrderID
LEFT JOIN Warehouses AS w ON t.WarehouseID = w.WarehouseID
LEFT JOIN Transport AS tr ON t.TransportID = tr.TransportID
LEFT JOIN Employees AS e ON t.EmployeeID = e.EmployeeID;

SELECT
    e.EmployeeID,
    e.LastName,
    e.FirstName,
    ds.Name AS DriverStatus
FROM Employees AS e
JOIN DriverStatuses AS ds ON e.DriverStatusID = ds.DriverStatusID
WHERE ds.Name = N'доступний'
ORDER BY e.LastName;
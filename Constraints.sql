USE LogisticCompany;
GO

ALTER TABLE Employees
WITH NOCHECK
ADD CONSTRAINT CK_Employees_LastName_NoDigits CHECK (LastName NOT LIKE '%[0-9]%'),
    CONSTRAINT CK_Employees_FirstName_NoDigits CHECK (FirstName NOT LIKE '%[0-9]%'),
    CONSTRAINT CK_Employees_MiddleName_NoDigits CHECK (MiddleName IS NULL OR MiddleName NOT LIKE '%[0-9]%'),
    CONSTRAINT CK_Employees_Phone_Format CHECK (Phone NOT LIKE '%[^0-9()+\- ]%'),
    CONSTRAINT CK_Employees_Email_Format CHECK (Email IS NULL OR Email LIKE '_%@_%._%'),
    CONSTRAINT CK_Employees_Salary_Positive CHECK (Salary >= 0);
GO

ALTER TABLE Clients
WITH NOCHECK
ADD CONSTRAINT CK_Clients_Phone_Format CHECK (Phone NOT LIKE '%[^0-9()+\- ]%'),
    CONSTRAINT CK_Clients_Email_Format CHECK (Email IS NULL OR Email LIKE '_%@_%._%');
GO

ALTER TABLE Goods
WITH NOCHECK
ADD CONSTRAINT CK_Goods_Weight_Positive CHECK (UnitWeight > 0),
    CONSTRAINT CK_Goods_Volume_Positive CHECK (UnitVolume > 0),
    CONSTRAINT CK_Goods_Quantity_Positive CHECK (Quantity > 0);
GO

ALTER TABLE Cargo
WITH NOCHECK
ADD CONSTRAINT CK_Cargo_Weight_Positive CHECK (TotalWeight > 0),
    CONSTRAINT CK_Cargo_Volume_Positive CHECK (TotalVolume > 0),
    CONSTRAINT CK_Cargo_Value_Positive CHECK (DeclaredValue >= 0);
GO

ALTER TABLE Warehouses
WITH NOCHECK
ADD CONSTRAINT CK_Warehouses_Capacity_WithinLimits CHECK (CapacityUsed <= VolumeCapacity);
GO

ALTER TABLE Orders
WITH NOCHECK
ADD CONSTRAINT CK_Orders_OrderDate_NotFuture
CHECK (OrderDate <= GETDATE());
GO
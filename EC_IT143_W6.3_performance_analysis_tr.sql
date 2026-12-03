USE AdventureWorks2022;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

/*==================================================================================================================
  SECTION 0: Clean start (so the script can be re-run for the video)
==================================================================================================================*/
DROP INDEX IF EXISTS IX_Address_City_W63 ON Person.Address;
DROP INDEX IF EXISTS IX_SalesOrderDetail_CarrierTrackingNumber_W63 ON Sales.SalesOrderDetail;
GO
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

/*==================================================================================================================
  SECTION 1: QUERY 1 - Person.Address filtered on City (a character column that is not the lead key of any index)
==================================================================================================================*/

-- 1a. BEFORE the index (Actual Execution Plan on)
--     Expect: Clustered Index Scan, green Missing Index recommendation, note the Estimated Subtree Cost
--     on the SELECT operator (hover or open Properties with F4).
SELECT  pa.AddressID
      , pa.AddressLine1
      , pa.AddressLine2
      , pa.City
      , pa.StateProvinceID
      , pa.PostalCode
FROM    Person.Address AS pa
WHERE   pa.City = 'Bothell';
GO

-- 1b. Create the index from the missing index recommendation (named by me)
CREATE NONCLUSTERED INDEX IX_Address_City_W63
    ON Person.Address (City)
    INCLUDE (AddressLine1, AddressLine2, StateProvinceID, PostalCode);
GO

-- 1c. AFTER the index
--     Expect: Index Seek, no missing index message, lower Estimated Subtree Cost and fewer logical reads.
SELECT  pa.AddressID
      , pa.AddressLine1
      , pa.AddressLine2
      , pa.City
      , pa.StateProvinceID
      , pa.PostalCode
FROM    Person.Address AS pa
WHERE   pa.City = 'Bothell';
GO

/*==================================================================================================================
  SECTION 2: QUERY 2 - Sales.SalesOrderDetail filtered on CarrierTrackingNumber (not indexed)
==================================================================================================================*/
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

-- 2a. BEFORE the index
SELECT  sod.SalesOrderID
      , sod.SalesOrderDetailID
      , sod.CarrierTrackingNumber
      , sod.OrderQty
      , sod.ProductID
      , sod.UnitPrice
FROM    Sales.SalesOrderDetail AS sod
WHERE   sod.CarrierTrackingNumber = '4911-403C-98';
GO

-- 2b. Create the index from the missing index recommendation
CREATE NONCLUSTERED INDEX IX_SalesOrderDetail_CarrierTrackingNumber_W63
    ON Sales.SalesOrderDetail (CarrierTrackingNumber)
    INCLUDE (OrderQty, ProductID, UnitPrice);
GO

-- 2c. AFTER the index
SELECT  sod.SalesOrderID
      , sod.SalesOrderDetailID
      , sod.CarrierTrackingNumber
      , sod.OrderQty
      , sod.ProductID
      , sod.UnitPrice
FROM    Sales.SalesOrderDetail AS sod
WHERE   sod.CarrierTrackingNumber = '4911-403C-98';
GO

/*==================================================================================================================
  SECTION 3: Optional - see missing index suggestions SQL Server has collected (resets on service restart)
==================================================================================================================*/
SELECT TOP (10)
        OBJECT_SCHEMA_NAME(mid.object_id, mid.database_id) AS schema_name
      , OBJECT_NAME(mid.object_id, mid.database_id)        AS table_name
      , mid.equality_columns
      , mid.inequality_columns
      , mid.included_columns
      , migs.user_seeks
      , migs.avg_total_user_cost
      , migs.avg_user_impact
FROM    sys.dm_db_missing_index_details     AS mid
        INNER JOIN sys.dm_db_missing_index_groups      AS mig  ON mig.index_handle = mid.index_handle
        INNER JOIN sys.dm_db_missing_index_group_stats AS migs ON migs.group_handle = mig.index_group_handle
WHERE   mid.database_id = DB_ID()
ORDER BY migs.avg_total_user_cost * migs.avg_user_impact * (migs.user_seeks + migs.user_scans) DESC;
GO

/*==================================================================================================================
  SECTION 4: Cleanup (run only after recording and screenshots, if you do not want to keep the indexes)
==================================================================================================================*/
-- DROP INDEX IX_Address_City_W63 ON Person.Address;
-- DROP INDEX IX_SalesOrderDetail_CarrierTrackingNumber_W63 ON Sales.SalesOrderDetail;
-- GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

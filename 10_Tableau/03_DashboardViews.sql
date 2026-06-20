/* ============================================================================
   TASK 5 support  -  SQL Server VIEWS feeding the Tableau dashboard.
   Run after schema + data. Tableau can connect live to these views, OR you can
   export each to CSV (already provided in this folder) and connect to the CSVs.
   ============================================================================ */
USE HealthClub;
GO

IF OBJECT_ID('dbo.vw_RevenueByClass','V')   IS NOT NULL DROP VIEW dbo.vw_RevenueByClass;
IF OBJECT_ID('dbo.vw_SessionFill','V')      IS NOT NULL DROP VIEW dbo.vw_SessionFill;
IF OBJECT_ID('dbo.vw_EquipmentUsage','V')   IS NOT NULL DROP VIEW dbo.vw_EquipmentUsage;
IF OBJECT_ID('dbo.vw_MemberActivity','V')   IS NOT NULL DROP VIEW dbo.vw_MemberActivity;
IF OBJECT_ID('dbo.vw_PaymentsDaily','V')    IS NOT NULL DROP VIEW dbo.vw_PaymentsDaily;
GO

CREATE VIEW dbo.vw_RevenueByClass AS
SELECT  c.ClassName,
        COUNT(DISTINCT cs.ScheduleID) AS Sessions,
        COUNT(b.BookingID)            AS Bookings,
        CAST(COUNT(b.BookingID) * c.ClassPrice AS DECIMAL(12,2)) AS Revenue
FROM        dbo.Class c
LEFT JOIN   dbo.ClassSchedule cs ON cs.ClassID = c.ClassID
LEFT JOIN   dbo.Booking b ON b.ScheduleID = cs.ScheduleID AND b.Status='booked'
GROUP BY    c.ClassName, c.ClassPrice;
GO

CREATE VIEW dbo.vw_SessionFill AS
SELECT  cs.ScheduleID, c.ClassName, cs.SessionDate, cs.MaxCapacity AS Capacity,
        COUNT(b.BookingID) AS Booked,
        CAST(COUNT(b.BookingID)*100.0/cs.MaxCapacity AS DECIMAL(5,1)) AS PctFull
FROM        dbo.ClassSchedule cs
JOIN        dbo.Class c ON c.ClassID = cs.ClassID
LEFT JOIN   dbo.Booking b ON b.ScheduleID = cs.ScheduleID AND b.Status='booked'
GROUP BY    cs.ScheduleID, c.ClassName, cs.SessionDate, cs.MaxCapacity;
GO

CREATE VIEW dbo.vw_EquipmentUsage AS
SELECT  e.EquipmentName, e.EquipmentType,
        SUM(u.DurationMins) AS TotalMinutes,
        SUM(u.Charge)       AS TotalCharge,
        COUNT(*)            AS UsageCount
FROM        dbo.EquipmentUsage u
JOIN        dbo.Equipment e ON e.EquipmentID = u.EquipmentID
GROUP BY    e.EquipmentName, e.EquipmentType;
GO

CREATE VIEW dbo.vw_MemberActivity AS
SELECT  m.MemberID, p.FirstName, p.LastName, COUNT(b.BookingID) AS Bookings
FROM        dbo.Member m
JOIN        dbo.Person p ON p.PersonID = m.MemberID
LEFT JOIN   dbo.Booking b ON b.MemberID = m.MemberID AND b.Status='booked'
GROUP BY    m.MemberID, p.FirstName, p.LastName;
GO

CREATE VIEW dbo.vw_PaymentsDaily AS
SELECT  CAST(PaymentDateTime AS DATE) AS PaymentDate,
        PaymentMethod,
        SUM(Amount) AS TotalAmount
FROM        dbo.Payment
GROUP BY    CAST(PaymentDateTime AS DATE), PaymentMethod;
GO

PRINT '5 dashboard views created.';
GO

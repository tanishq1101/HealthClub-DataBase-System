/* ============================================================================
   TASK 4e  -  Dynamic stored procedure: revenue report for a given class type
               over a chosen date range.
   ----------------------------------------------------------------------------
   Inputs : @ClassID, @StartDate, @EndDate
   Output : ClassName, NumberOfSessions, TotalBookings, TotalRevenue
            where TotalRevenue = TotalBookings * ClassPrice  (per the brief).
   ----------------------------------------------------------------------------
   Notes:
     * "Sessions in the period" = ClassSchedule rows for that ClassID with
       SessionDate between @StartDate and @EndDate (inclusive).
     * "Bookings" counts 'booked' bookings against those sessions only.
     * Input validation: checks the ClassID exists and the date range is valid,
       returning a clear message instead of silent empty output.
     * Uses COALESCE so a class with zero sessions/bookings still returns a row
       with zeros rather than NULLs.
   ============================================================================ */
USE HealthClub;
GO

IF OBJECT_ID('dbo.usp_ClassRevenueReport','P') IS NOT NULL
    DROP PROCEDURE dbo.usp_ClassRevenueReport;
GO

CREATE PROCEDURE dbo.usp_ClassRevenueReport
    @ClassID   INT,
    @StartDate DATE,
    @EndDate   DATE
AS
BEGIN
    SET NOCOUNT ON;

    /* ---- input validation ---- */
    IF @StartDate > @EndDate
    BEGIN
        RAISERROR('Invalid date range: @StartDate must be on or before @EndDate.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Class WHERE ClassID = @ClassID)
    BEGIN
        RAISERROR('No class found with the supplied @ClassID = %d.', 16, 1, @ClassID);
        RETURN;
    END

    /* ---- report ---- */
    SELECT
        c.ClassName,
        COUNT(DISTINCT cs.ScheduleID)                         AS NumberOfSessions,
        COUNT(b.BookingID)                                    AS TotalBookings,
        CAST(COUNT(b.BookingID) * c.ClassPrice AS DECIMAL(12,2)) AS TotalRevenue
    FROM        dbo.Class          c
    LEFT JOIN   dbo.ClassSchedule  cs
            ON  cs.ClassID = c.ClassID
           AND  cs.SessionDate BETWEEN @StartDate AND @EndDate
    LEFT JOIN   dbo.Booking        b
            ON  b.ScheduleID = cs.ScheduleID
           AND  b.Status = 'booked'
    WHERE   c.ClassID = @ClassID
    GROUP BY c.ClassName, c.ClassPrice;
END
GO

PRINT 'Stored procedure usp_ClassRevenueReport created.';
GO

/* ============================================================================
   TEST SCRIPT (run these to capture output screenshots)
   ============================================================================ */

-- (A) Yoga (ClassID 1) across the whole July 2026 window
EXEC dbo.usp_ClassRevenueReport @ClassID = 1,
                                @StartDate = '2026-07-01',
                                @EndDate   = '2026-07-31';
GO

-- (B) Spin (ClassID 2), same window
EXEC dbo.usp_ClassRevenueReport @ClassID = 2,
                                @StartDate = '2026-07-01',
                                @EndDate   = '2026-07-31';
GO

-- (C) Validation demo: invalid date range -> clear error, no silent empty grid
EXEC dbo.usp_ClassRevenueReport @ClassID = 1,
                                @StartDate = '2026-07-31',
                                @EndDate   = '2026-07-01';
GO

-- (D) Validation demo: non-existent class
EXEC dbo.usp_ClassRevenueReport @ClassID = 999,
                                @StartDate = '2026-07-01',
                                @EndDate   = '2026-07-31';
GO

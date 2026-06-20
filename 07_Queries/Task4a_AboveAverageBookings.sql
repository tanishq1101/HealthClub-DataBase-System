/* ============================================================================
   TASK 4a  -  Members whose total class bookings in the reporting month are
               above the average monthly bookings across all members.
   ----------------------------------------------------------------------------
   Approach:
     1. Count each member's 'booked' bookings within the reporting month.
        A LEFT JOIN keeps members with zero bookings (their count = 0), so the
        average is taken over ALL members, not just active ones.
     2. Compare each member's count to the average of those counts.

   Reporting month: the test data's class sessions and their bookings fall in
   July 2026, so we report on that month. @ReportMonth is declared once at the
   top; to report on the live current month instead, set it to GETDATE().
   Using an explicit month makes the result reproducible whatever today's date
   is (important for the recorded demo).
   ============================================================================ */
USE HealthClub;
GO

DECLARE @ReportMonth DATE = '2026-07-01';   -- set to GETDATE() for the live month

WITH MemberMonthly AS (
    SELECT  m.MemberID,
            COUNT(b.BookingID) AS BookingCount
    FROM        dbo.Member  m
    LEFT JOIN   dbo.Booking b
            ON  b.MemberID = m.MemberID
           AND  b.Status   = 'booked'
           AND  YEAR(b.BookingDateTime)  = YEAR(@ReportMonth)
           AND  MONTH(b.BookingDateTime) = MONTH(@ReportMonth)
    GROUP BY m.MemberID
)
SELECT  mm.MemberID,
        p.FirstName,
        p.LastName,
        mm.BookingCount
FROM        MemberMonthly mm
JOIN        dbo.Person    p ON p.PersonID = mm.MemberID
WHERE   mm.BookingCount >
        (SELECT AVG(CAST(BookingCount AS DECIMAL(10,4))) FROM MemberMonthly)
ORDER BY mm.BookingCount DESC, mm.MemberID;
GO

/* Expected: ~12 members above the average, led by member 8000330. Counts are in
   the 9-15 range (not 1), because July 2026 is where the bookings live. If you
   see everyone at 1 booking, you are reporting on the wrong month - confirm
   @ReportMonth is '2026-07-01'. */

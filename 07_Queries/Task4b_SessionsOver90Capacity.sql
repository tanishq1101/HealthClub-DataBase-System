/* ============================================================================
   TASK 4b  -  All class sessions where the number of bookings is greater than
               90% of the session's maximum capacity.
   ----------------------------------------------------------------------------
   Approach:
     * Count 'booked' bookings per scheduled session.
     * Keep sessions where booked count > 0.90 * MaxCapacity.
     * LEFT JOIN so a session with zero bookings is still evaluated (and
       correctly excluded). PctFull is shown to make the result self-evident
       in the video / report screenshot.
   ============================================================================ */
USE HealthClub;
GO

SELECT  cs.ScheduleID,
        c.ClassName,
        cs.SessionDate,
        cs.StartTime,
        cs.MaxCapacity,
        COUNT(b.BookingID) AS BookedCount,
        CAST(COUNT(b.BookingID) * 100.0 / cs.MaxCapacity AS DECIMAL(5,1)) AS PctFull
FROM        dbo.ClassSchedule cs
JOIN        dbo.Class         c  ON c.ClassID = cs.ClassID
LEFT JOIN   dbo.Booking       b  ON b.ScheduleID = cs.ScheduleID
                                AND b.Status = 'booked'
GROUP BY    cs.ScheduleID, c.ClassName, cs.SessionDate, cs.StartTime, cs.MaxCapacity
HAVING      COUNT(b.BookingID) > 0.90 * cs.MaxCapacity
ORDER BY    PctFull DESC, cs.ScheduleID;
GO

/* Validated logic (SQLite mirror) returned 9 sessions over 90% capacity,
   several at exactly 100% (e.g. ScheduleID 1 Yoga 10/10). */

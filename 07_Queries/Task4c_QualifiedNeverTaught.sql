/* ============================================================================
   TASK 4c  -  Instructors who are QUALIFIED to teach a class type but have
               NEVER actually taught any scheduled session of that class.
   ----------------------------------------------------------------------------
   Key design point (why this is answerable at all):
     The schema separates  "can teach"  from  "was scheduled to teach":
        * ClassQualification(InstructorID, ClassID)  = qualified to teach
        * ClassSchedule.InstructorID + ClassID       = actually scheduled
     This query finds qualification rows with NO matching scheduled session.

   Approach: NOT EXISTS anti-join from ClassQualification to ClassSchedule on
   the (InstructorID, ClassID) pair. Returns instructor name + class for clarity.
   ============================================================================ */
USE HealthClub;
GO

SELECT  q.InstructorID,
        p.FirstName,
        p.LastName,
        q.ClassID,
        c.ClassName
FROM        dbo.ClassQualification q
JOIN        dbo.Class       c ON c.ClassID  = q.ClassID
JOIN        dbo.Person      p ON p.PersonID = q.InstructorID
WHERE   NOT EXISTS (
            SELECT 1
            FROM   dbo.ClassSchedule cs
            WHERE  cs.InstructorID = q.InstructorID
              AND  cs.ClassID      = q.ClassID
        )
ORDER BY q.InstructorID, q.ClassID;
GO

/* Validated logic (SQLite mirror) returned 10 qualified-but-never-taught
   instructor/class pairs (instructors 9000250+ were intentionally qualified
   for classes they are never scheduled to teach, to demonstrate the result). */

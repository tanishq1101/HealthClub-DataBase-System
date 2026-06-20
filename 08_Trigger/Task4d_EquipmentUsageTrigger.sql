/* ============================================================================
   TASK 4d  -  Trigger: prevent inserting an equipment-usage record if the
               member's wristband has NOT been scanned into the building within
               the last day (24 hours).
   ----------------------------------------------------------------------------
   Logic:
     * EquipmentUsage references a WristbandID.
     * A valid "scanned in today" event is a BuildingAccess row for that
       wristband with Direction='in' and ScanTime within the last 24 hours.
     * The trigger is an AFTER INSERT trigger that ROLLS BACK if ANY inserted
       row belongs to a wristband lacking a recent 'in' scan.
     * Written set-based (handles multi-row inserts), using the 'inserted'
       pseudo-table — not row-by-row — which is correct T-SQL practice.

   Why AFTER + ROLLBACK rather than INSTEAD OF: keeps the normal insert path
   intact for valid rows and gives a clear, demonstrable error for invalid ones.
   ============================================================================ */
USE HealthClub;
GO

IF OBJECT_ID('dbo.trg_EquipmentUsage_RequireRecentScan','TR') IS NOT NULL
    DROP TRIGGER dbo.trg_EquipmentUsage_RequireRecentScan;
GO

CREATE TRIGGER dbo.trg_EquipmentUsage_RequireRecentScan
ON dbo.EquipmentUsage
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    /* Find any inserted usage whose wristband has NO building 'in' scan
       within the last 24 hours (measured from the usage StartTime). */
    IF EXISTS (
        SELECT 1
        FROM   inserted i
        WHERE  NOT EXISTS (
                   SELECT 1
                   FROM   dbo.BuildingAccess ba
                   WHERE  ba.WristbandID = i.WristbandID
                     AND  ba.Direction   = 'in'
                     AND  ba.ScanTime  >  DATEADD(DAY, -1, i.StartTime)
                     AND  ba.ScanTime  <= i.StartTime
               )
    )
    BEGIN
        RAISERROR (
          'Equipment usage rejected: the member''s wristband has not been scanned into the building within the last 24 hours.',
          16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

PRINT 'Trigger trg_EquipmentUsage_RequireRecentScan created.';
GO

/* ============================================================================
   TEST SCRIPT  (run these to capture the success + failure screenshots)
   ----------------------------------------------------------------------------
   In the test data:
     * MOST members have an 'in' scan dated 2026-07-01 (recent).
     * Members 8000220 and 8000260 have ONLY an old scan (8 days prior),
       so their wristbands should be BLOCKED.
   Wristband IDs: member 8000210 -> 7000, 8000220 -> 7001, ... (index order).
   ============================================================================ */

-- (A) SUCCESS: wristband 7000 (member 8000210) HAS a recent scan -> insert allowed
INSERT INTO dbo.EquipmentUsage (UsageID, WristbandID, EquipmentID, StartTime, DurationMins, Charge)
VALUES (9001, 7000, 1, '2026-07-01 09:00:00', 20, 3.00);
-- Expect: 1 row affected. Verify:
SELECT * FROM dbo.EquipmentUsage WHERE UsageID = 9001;
GO

-- (B) FAILURE: wristband 7001 (member 8000220) has NO recent scan -> blocked
--     This should raise the error and roll back (0 rows inserted).
BEGIN TRY
    INSERT INTO dbo.EquipmentUsage (UsageID, WristbandID, EquipmentID, StartTime, DurationMins, Charge)
    VALUES (9002, 7001, 1, '2026-07-01 09:30:00', 25, 3.75);
END TRY
BEGIN CATCH
    PRINT 'Blocked as expected: ' + ERROR_MESSAGE();
END CATCH
-- Verify nothing was inserted:
SELECT * FROM dbo.EquipmentUsage WHERE UsageID = 9002;   -- expect 0 rows
GO

# LSBU Health Club — Database Prototype

A relational database prototype for a health club, built on **Microsoft SQL Server**
(T-SQL). It models members, accounts, classes, scheduling, bookings, instructors and
their qualifications, equipment-usage tracking, personal-training contracts, member
health data, and payments — and includes five SQL deliverables: three analytical
queries, a trigger, and a stored procedure.

This README explains how to **rebuild and run the database on your own machine** from
the scripts in this repository.

> **Important — how a database repo works:** GitHub stores the SQL *scripts*, not a
> live running database. To use it, you install SQL Server locally and run these
> scripts; that recreates the full database with sample data on your machine. There
> is no remote server to connect to. This is the standard way databases are shared.

---

## What's in this repository

| Folder | Contents |
|--------|----------|
| `03_ERD/` | Entity-Relationship Diagram (`ERD.png`, plus editable `.mmd` / `.dot` sources) |
| `04_Normalization/` | Functional dependencies + 3NF/BCNF justification |
| `05_SQL_Server/` | **`01_CreateTables.sql`** — schema (17 tables, all constraints) + Mac setup guide |
| `06_TestData/` | **`02_InsertData.sql`** — ~20 sample rows per table |
| `07_Queries/` | Tasks 4a–4c: analytical SQL queries |
| `08_Trigger/` | Task 4d: equipment-usage trigger + test script |
| `09_StoredProcedure/` | Task 4e: dynamic revenue stored procedure + test script |
| `10_Tableau/` | Dashboard data (CSV exports), SQL views, design spec (backup material) |
| `11_Report/` | Coursework report draft (backup material) |
| `12_Evidence/` | Expected query outputs for verification |
| `13_Video/` | Demo video script (backup material) |

The **core deliverable is the database**: folders `05` → `09`. The rest is supporting
and backup material.

---

## Requirements

- **Microsoft SQL Server 2022** (any edition — Express/Developer are free).
- A query tool: **SSMS** (Windows), **Azure Data Studio** (any OS), or the
  **SQL Server (mssql) extension for VS Code** (any OS).

Pick the setup section for your OS below.

---

## Setup — Windows

1. Install **SQL Server 2022 Express** (free) and **SQL Server Management Studio (SSMS)**.
2. Open SSMS, connect to your local instance (e.g. server `localhost\SQLEXPRESS`,
   Windows Authentication).
3. Continue to **"Run the scripts"** below.

## Setup — macOS / Linux (Docker)

SQL Server doesn't run natively on macOS, so it runs in a Docker container. This is
the exact route used to build the project.

1. Install **Docker Desktop** and start it.
2. Start SQL Server in a container (choose your own strong password):

   ```bash
   docker run -e "ACCEPT_EULA=Y" \
     -e "MSSQL_SA_PASSWORD=HealthClub#2026" \
     -p 1433:1433 \
     --name healthclub-sql \
     --platform linux/amd64 \
     -d mcr.microsoft.com/mssql/server:2022-latest
   ```

   Check it's running: `docker ps` should show `healthclub-sql` as `Up`.
   (After a reboot, restart it with `docker start healthclub-sql` — don't re-run the
   full command.)

3. Install a query tool — **Azure Data Studio**, or **VS Code + the "SQL Server
   (mssql)" extension**. Connect with:
   - **Server:** `localhost,1433`  (comma, not colon)
   - **Authentication:** SQL Login
   - **User:** `sa`
   - **Password:** the one from step 2
   - **Trust server certificate:** Yes / True

---

## Run the scripts (all platforms)

Run these files **in order** in your query tool. Each starts with `USE HealthClub;`
so it targets the right database automatically (except the database creation step).

1. **Create the database** (run this first, on its own):

   ```sql
   CREATE DATABASE HealthClub;
   GO
   ```

2. `05_SQL_Server/01_CreateTables.sql` — creates 17 tables with PK/FK/CHECK/UNIQUE/DEFAULT constraints.
3. `06_TestData/02_InsertData.sql` — inserts ~20 sample rows per table.
4. `07_Queries/Task4a_AboveAverageBookings.sql`
5. `07_Queries/Task4b_SessionsOver90Capacity.sql`
6. `07_Queries/Task4c_QualifiedNeverTaught.sql`
7. `08_Trigger/Task4d_EquipmentUsageTrigger.sql`
8. `09_StoredProcedure/Task4e_RevenueReportProc.sql`
9. *(optional)* `10_Tableau/03_DashboardViews.sql` — views for BI tools.

### Verify it worked

After step 3, run:

```sql
USE HealthClub;
SELECT MemberID, MonthlyFee, PaymentType FROM Member ORDER BY MemberID;
```

You should get **20 members**, first ID `8000210`, incrementing by 10.

Compare each query's output to `12_Evidence/EXPECTED_OUTPUTS.txt`:

| Task | Expected result |
|------|-----------------|
| 4a | 12 members above the monthly average (top: 8000330, 15 bookings) |
| 4b | 9 sessions over 90% capacity |
| 4c | 10 instructor/class "qualified but never taught" pairs |
| 4d | 1 insert allowed (wristband 7000), 1 blocked by trigger (wristband 7001) |
| 4e | Yoga: 3 sessions, 34 bookings, £1,190 revenue |

---

## What the five SQL tasks demonstrate

- **4a** — `JOIN` + CTE + aggregate subquery: members booking above the monthly average.
- **4b** — `GROUP BY` + `HAVING`: sessions exceeding 90% of capacity.
- **4c** — `NOT EXISTS` anti-join: instructors qualified for a class but never scheduled for it.
- **4d** — `AFTER INSERT` trigger: blocks equipment usage when the member's wristband
  has no building scan in the last 24 hours.
- **4e** — parameterised stored procedure (`@ClassID, @StartDate, @EndDate`):
  revenue report with input validation.

---

## Notes

- **Sample member IDs** start at `8000210` and increment by 10. This was a coursework
  convention (first ID = student ID). Change the first INSERT block in
  `02_InsertData.sql` if a different starting ID is needed.
- **Task 4a** uses a fixed reporting month (`2026-07-01`) because the sample bookings
  fall in July 2026. Set the `@ReportMonth` variable to `GETDATE()` for the live month.
- The schema is normalised to **BCNF** (see `04_Normalization/`).
- Scripts are **re-runnable** for setup (tables drop-and-recreate), but the trigger
  and procedure *test inserts* use fixed IDs — if you re-run a test script, first
  delete its test rows (e.g. `DELETE FROM dbo.EquipmentUsage WHERE UsageID IN (9001,9002);`).

---

## License / attribution

Prototype database coursework deliverable. Reuse and adapt as needed.

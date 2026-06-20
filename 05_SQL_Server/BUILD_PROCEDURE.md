# Build Procedure — How This Database Was Created

A step-by-step record of the procedure used to design, build, and verify the
database, in the order it was actually done. Useful for understanding the work and
for reproducing or defending it.

## 1. Requirements analysis
Read the case study and identified the entities, attributes, relationships, and the
specific data the query tasks would need. Two requirements drove key design choices:
common attributes for members and instructors must live in a shared structure, and
the analytical queries needed certain relationships to exist.

## 2. Conceptual design — ERD
Designed an Entity-Relationship Diagram with:
- A **PERSON supertype** and **MEMBER / INSTRUCTOR subtypes** (shared PK), so common
  attributes are stored once and subtype-specific attributes are separate.
- A **MEMBER_ACCOUNT bridge** resolving the many-to-many between members and accounts.
- **CLASS_QUALIFICATION** (who *can* teach) kept separate from **CLASS_SCHEDULE**
  (who *was scheduled*) — required for the "qualified but never taught" query.
- 17 tables total, every relationship with explicit PK/FK.

Output: `03_ERD/ERD.png` (+ editable `.mmd` / `.dot`).

## 3. Logical design — normalization
Wrote functional dependencies for every table and verified each is in **BCNF**
(every determinant is a candidate key). Documented one controlled denormalization
(stored `Charge` on EquipmentUsage) as a billing trade-off.

Output: `04_Normalization/FunctionalDependencies.md`.

## 4. Physical implementation — schema
Translated the design into SQL Server DDL:
- `CREATE TABLE` for all 17 tables.
- Primary keys, foreign keys, and **CHECK / UNIQUE / DEFAULT** constraints for data
  integrity (e.g. PaymentType ∈ {monthly, payg}, DiscountPercent 0–100, a member can
  book a given session only once).
- Drop-and-recreate guards so the script is re-runnable.

Output: `05_SQL_Server/01_CreateTables.sql`.

## 5. Test data
Generated ~20 rows per table with referential integrity maintained, deliberately
shaped so every query returns meaningful results (some sessions at 100% capacity;
some instructors qualified but never scheduled; some members with/without recent
building scans for the trigger). Member IDs start at a base ID and increment by 10.

Output: `06_TestData/02_InsertData.sql`.

## 6. Query / programmability tasks
Wrote and tested five SQL deliverables (4a–4e). Each query's logic was validated
against the sample data before finalising; the trigger and stored procedure include
test scripts demonstrating both success and failure / validation paths.

Outputs: `07_Queries/`, `08_Trigger/`, `09_StoredProcedure/`.

## 7. Environment used
- **SQL Server 2022** running in a **Docker** container on macOS
  (`--platform linux/amd64` for Apple Silicon).
- Queried via **VS Code + the SQL Server (mssql) extension**.
- Database name: `HealthClub`.

## 8. Verification
Ran every script in order on the live SQL Server instance and confirmed outputs
against `12_Evidence/EXPECTED_OUTPUTS.txt`:
- Schema created: 17 tables.
- 20 members loaded, first ID `8000210`, +10 each.
- 4a → 12 rows · 4b → 9 rows · 4c → 10 rows · 4d → allow + block · 4e → Yoga £1,190.

All tasks executed successfully.

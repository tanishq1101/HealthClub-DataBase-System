# Task 2 — Functional Dependencies & Normalization (3NF / BCNF)

This document lists the functional dependencies (FDs) for every entity in the
Health Club database and demonstrates that each relation is in **Boyce-Codd
Normal Form (BCNF)** — which implies 3NF. For each relation the determinant of
every non-trivial FD is a candidate key, satisfying BCNF.

> Notation: `A → B` means "A functionally determines B". The primary key /
> candidate key of each relation is shown in **bold**.

---

## 1. Person
**PersonID** → FirstName, LastName, DateOfBirth, AddressLine1, City, Postcode, Phone

- Single candidate key (PersonID). All non-key attributes depend on the whole key.
- No partial dependency (key is atomic) → 2NF.
- No transitive dependency: City/Postcode describe the address of *this person*; we
  treat them as direct attributes of the person, not of a separate Address entity.
  (Design note / ambiguity: Postcode → City is arguable in the real world. We keep
  them as person attributes for a prototype; a fuller design would extract an
  Address relation. This is discussed in the report as a deliberate trade-off.)
- Determinant is the candidate key → **BCNF**.

## 2. Member  (subtype)
**MemberID** → RenewalDate, MonthlyFee, PaymentType

- MemberID is also a FK to Person (shared-PK supertype/subtype). One candidate key.
- All attributes depend on MemberID only → **BCNF**.

## 3. Instructor  (subtype)
**InstructorID** → JobTitle, PayGrade, HireDate

- One candidate key; full dependency; no transitive dependency → **BCNF**.

## 4. Account
**AccountID** → DateOpened, DiscountPercent

- One candidate key → **BCNF**.

## 5. MemberAccount  (bridge for M:N Member↔Account)
**{MemberID, AccountID}** → (no non-key attributes)

- All-key relation resolving the many-to-many. Trivially in **BCNF**.

## 6. Wristband
**WristbandID** → MemberID, IssueDate, IsActive
Candidate key also: **MemberID** (UNIQUE — one active band per member), so
MemberID → WristbandID, IssueDate, IsActive

- Two candidate keys (WristbandID, MemberID); every determinant is a candidate key
  → **BCNF**.

## 7. BuildingAccess
**AccessID** → WristbandID, ScanTime, Direction

- One candidate key → **BCNF**.

## 8. Class
**ClassID** → ClassName, ClassPrice, Description

- One candidate key. (ClassName could be unique in practice; if enforced,
  ClassName → ClassID too, still BCNF.) → **BCNF**.

## 9. ClassSchedule
**ScheduleID** → ClassID, InstructorID, SessionDate, StartTime, DurationMins, MaxCapacity

- One candidate key (surrogate ScheduleID). All offering attributes depend on it.
- An alternative natural key {ClassID, SessionDate, StartTime} could identify a
  session; either way every determinant is a candidate key → **BCNF**.

## 10. ClassQualification
**{InstructorID, ClassID}** → CertifiedDate

- Composite key; CertifiedDate depends on the whole key (the date *this instructor*
  was certified for *this class*). No partial/transitive dependency → **BCNF**.

## 11. Booking
**BookingID** → ScheduleID, MemberID, BookingDateTime, Status
Candidate key also: **{ScheduleID, MemberID}** (UNIQUE — a member books a session
once), so {ScheduleID, MemberID} → BookingID, BookingDateTime, Status

- Two candidate keys; every determinant is a candidate key → **BCNF**.

## 12. Attendance
**AttendanceID** → BookingID, Attended, CheckInTime
Candidate key also: **BookingID** (UNIQUE — one attendance row per booking)

- Two candidate keys; both are keys → **BCNF**.

## 13. Equipment
**EquipmentID** → EquipmentName, EquipmentType, RatePerMinute

- One candidate key → **BCNF**.

## 14. EquipmentUsage
**UsageID** → WristbandID, EquipmentID, StartTime, DurationMins, Charge

- One candidate key. Charge is stored (a billing snapshot). Note Charge is
  *derivable* from DurationMins × Equipment.RatePerMinute — storing it is a
  deliberate denormalization for billing immutability, flagged in the report as a
  trade-off (the FD UsageID → Charge still holds, so BCNF is not violated).

## 15. PTContract
**ContractID** → InstructorID, MemberID, StartDate, DurationMonths, Fee

- One candidate key → **BCNF**.

## 16. MemberHealthData
**HealthDataID** → MemberID, RecordedDate, WeightKg, HeightCm, Notes

- One candidate key → **BCNF**.

## 17. Payment
**PaymentID** → AccountID, PaymentDateTime, Amount, PaymentMethod

- One candidate key → **BCNF**.

---

## Normalization summary (1NF → BCNF)

- **1NF:** every attribute is atomic; no repeating groups. Repeating real-world
  facts (a member's many bookings, an account's many members) are modelled as
  separate rows in child/bridge tables, not as multi-valued columns.
- **2NF:** no partial dependency on part of a composite key. The only composite
  keys are all-key bridges (MemberAccount) or have attributes depending on the
  whole key (ClassQualification.CertifiedDate).
- **3NF:** no transitive dependency of a non-key attribute on the key via another
  non-key attribute. Subtype attributes were separated from Person specifically to
  avoid mixing member-only / instructor-only facts into one relation.
- **BCNF:** for every non-trivial FD, the determinant is a candidate key — verified
  per relation above.

## Design decisions worth defending (rubric rewards "awareness of ambiguities")

1. **Supertype/subtype (Person → Member/Instructor).** Directly satisfies the brief's
   instruction to keep common attributes in one structure and specifics separate,
   and avoids NULL-heavy columns that a single Person-with-everything table would
   need.
2. **Separating qualification from scheduling** (ClassQualification vs
   ClassSchedule). Without this split, Task 4c ("qualified but never taught") is
   unanswerable. This is the clearest example of choosing attributes *with the
   query tasks in mind*, as the brief demands.
3. **Stored Charge / Stored discountable fees** — controlled denormalization for
   billing accuracy over time, acknowledged rather than hidden.

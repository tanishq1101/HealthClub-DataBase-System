# Task 6 — Video Demonstration Script (10 minutes max)

**Worth 30% of the whole mark (weighted ×3). The prior attempt scored ZERO here
for having no video link. Record it, and TEST the link works for the tutor before
submitting.**

## Setup before recording
- SQL Server container running (`docker start healthclub-sql`); database loaded.
- Azure Data Studio open with all five Task 4 scripts in tabs.
- Tableau dashboard open.
- Screen recording in MS Teams: **share full screen**, **face visible in a corner**.
- Have the EXPECTED_OUTPUTS.txt open on a second monitor/phone so you can confirm
  results match as you go.

## Golden rule
The brief says demo **Task 4 (live SQL execution)** and **Task 5 (dashboard)**.
Spend your time there. Don't over-explain the ERD — a quick orientation is enough.

---

## Timeline (narrate continuously; keep moving)

**0:00–1:00 — Introduction**
> "Hello, this is my CSI_5_BDD resit demonstration of the LSBU Health Club database.
> It runs on Microsoft SQL Server, here in Azure Data Studio. I'll show the schema
> briefly, then run all five Task 4 queries live, then the Tableau dashboard."
- Show the database and the table list in the object explorer.

**1:00–2:00 — Schema & data orientation**
- Run `SELECT * FROM Member;` — point out the first MemberID is your student ID and
  IDs increment by 10. Show one constraint (e.g. the PaymentType CHECK).

**2:00–3:00 — Task 4a (above-average bookings)**
- Run the query. Read the result: "12 members above the monthly average, top is
  member 8000330 with 15 bookings." Show the code briefly, then the grid.

**3:00–4:00 — Task 4b (>90% capacity)**
- Run it. "Nine sessions over 90% full, several at 100% — Yoga, Boxing, HIIT."
  Point at the PctFull column.

**4:00–4:45 — Task 4c (qualified but never taught)**
- Run it. "Ten instructor/class pairs where the instructor is certified but was
  never scheduled — this works because I modelled qualification separately from
  scheduling."

**4:45–6:15 — Task 4d (trigger) — the centrepiece**
- Show the trigger code (10 seconds). Then run the **success** insert (wristband
  7000, recent scan) → "allowed, one row." Then run the **failure** insert
  (wristband 7001, no recent scan) → "blocked, here's the error message, and a
  SELECT confirms zero rows were inserted." This success+failure pair is exactly
  what earns the marks.

**6:15–8:00 — Task 4e (stored procedure)**
- Show the procedure. `EXEC` it for Yoga → "3 sessions, 34 bookings, £1,190
  revenue." `EXEC` for Spin. Then run the invalid-date-range call → "it validates
  input and returns a clear error instead of an empty grid."

**8:00–9:30 — Task 5 (Tableau dashboard)**
- Switch to Tableau. Walk the six visuals in story order: revenue by class →
  capacity utilisation → the tension between them. Apply the ClassName filter to
  show interactivity. Deliver the recommendation: "add Yoga/Spin sessions, re-time
  the half-empty ones."

**9:30–10:00 — Close**
> "That demonstrates all five Task 4 components executing live and the Task 5
> dashboard. The full report, ERD, normalization and source SQL are in the
> submission. Thank you."

---

## After recording — do NOT skip
- Upload (Teams/OneDrive/Stream). Set sharing so **anyone with the link**, or at
  least the tutor, can open it.
- **Open the link in a private/incognito window to confirm it plays.**
- Paste the link into the report (Section 7) where the placeholder is.
- An inaccessible link scores zero — this is the single most common way marks are
  lost on this coursework.

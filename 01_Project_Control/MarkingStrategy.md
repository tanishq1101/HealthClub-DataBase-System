# Marking Strategy — CSI_5_BDD Health Club Resit

Derived from the coursework brief **and** the marked feedback sheet from the prior
failed attempt (27%). This is the single most useful document in the project: it
says exactly where marks are won and lost. Re-read it before you record the video
and before you submit.

---

## Mark weighting (where the marks actually live)

| Task | What | Raw | Weight | **Marks** |
|------|------|-----|--------|-----------|
| 1 | ERD (all PK/FK) | 10 | 1 | **10** |
| 2 | Functional Dependencies → 3NF/BCNF | 10 | 1 | **10** |
| 3 | DB creation + test data (student ID start) | 10 | 0.5 | **5** |
| 4a | Above-average bookings query | 10 | 0.5 | **5** |
| 4b | Sessions > 90% capacity query | 10 | 0.5 | **5** |
| 4c | Qualified-but-never-taught query | 10 | 0.5 | **5** |
| 4d | Wristband trigger | 10 | 1 | **5**\* |
| 4e | Dynamic revenue stored procedure | 10 | 1 | **10** |
| 5 | Tableau dashboard (4–6 visuals) | 10 | 1 | **10** |
| 6 | **Video demo of Tasks 4 & 5** | 10 | **3** | **30** |

\* Brief's totals column lists 4d as 5; 4e as 10. Either way, **the video is 30% —
the biggest single component, and it scored ZERO last time.**

---

## What scored ZERO in the prior attempt (avoid at all costs)

The previous student had **good design** (ERD 8/10, FDs 8/10, DB 8/10 logic) but
still failed at 27% because of these zeros:

- **Task 4b** — "Task not available in the report" → **0**
- **Task 4d** — "Task not available in the report" → **0**
- **Task 4e** — "Task not available in the report" → **0**
- **Dashboard** — "Task not available in the report" → **0**
- **Video** — "No video link" → **0** (and it's weighted ×3 = 30 marks)

> **Lesson: incomplete = zero.** Five separate zeros, four of them for simply not
> finishing or not including the work. The hardest part of this coursework is not
> the SQL — it is *finishing every task and putting evidence of it in the report.*

## What lost HALF the marks (the silent killer)

- **Task 4a** — "Correct query, required logic, **but no output shown in the report**" → 7/10 logic but halved.
- **Task 4c** — "Trigger with correct logic... **but no output**" → halved.

> **Lesson: correct code with no output screenshot = half marks.** Every single SQL
> task needs THREE screenshots: (1) the SQL code, (2) the execution, (3) the result
> grid / output. Code alone is worth half.

## What GAINED marks (keep doing)

- ERD: "Well constructed, all required entities and attributes, all relations." → 8/10
- FDs: "All FDs clearly stated and attempted normalization." → 8/10
- DB: "Create and insert scripts shown, used CHECK and data-integrity constraints." → keep CHECK constraints, they were explicitly praised.

---

## The distinction checklist (how to push 70%+)

**Design (Tasks 1–2):** The prior attempt already hit 8/10 here. To go higher:
discuss *ambiguities and design alternatives* in the narrative (the rubric's top
band rewards "awareness of ambiguities and limitations"). E.g. note the
supertype/subtype choice for Person and why; note the many-to-many Account↔Member.

**Implementation (Tasks 3–4):** Every task fully built, run, and **screenshotted in
three parts**. This alone moves the prior 27% to a pass. Use the student ID as the
first member ID (see Risk Register).

**Dashboard (Task 5):** 4–6 visuals that tell ONE business story, not 6 random
charts. Narrate the insight, not just the chart type.

**Video (Task 6):** Record it. Screen share full-screen, face in corner. Demo live
execution of Tasks 4 and 5. **Test the share link works for the tutor before
submitting** — an inaccessible link scores zero even if the video is perfect.

---

## Risk Register

| # | Risk | Impact | Mitigation |
|---|------|--------|------------|
| R1 | Student-ID placeholder (8000210) never swapped for real ID | Lose Task 3 marks | Single variable in one file; final-audit checklist flags it; **get real ID early** |
| R2 | SQL written but output not screenshotted | Half marks per task | 3-screenshot rule enforced in Evidence phase |
| R3 | A task left unfinished | Straight zero | Final audit scores every task present/absent before submit |
| R4 | Video link not accessible to tutor | Zero on 30% | Test link in incognito before submit; use a sharing setting tutor can open |
| R5 | AI use not declared | Academic misconduct | Declare AI use at point of use, as brief requires |
| R6 | Report has student NAME on it / wrong font | Presentation marks / rule breach | Student NUMBER front, NO name, Arial 11, 1+ line spacing |
| R7 | Docker/SQL Server not running at record time | Can't demo live | Verify container `Up` before recording |

---

## Submission checklist (final gate)

- [ ] Report is .docx, Arial 11, student **number** at front, **name absent**
- [ ] ≤ 2500 words; screenshots + narrative per task
- [ ] Student ID swapped into test data (R1)
- [ ] All 5 SQL tasks present with 3 screenshots each (R2, R3)
- [ ] Dashboard present, 4–6 visuals, with narrative
- [ ] Video recorded, link tested for external access (R4)
- [ ] AI use declared at points of use (R5)
- [ ] Everything exported to a single PDF for submission
- [ ] Harvard references / bibliography for any quoted material

---

## AI declaration (brief requires it — draft to adapt)

> *"AI assistance (Claude / Anthropic) was used during this coursework. Specific
> points of use: drafting and reviewing SQL syntax for Tasks 3–4; structuring the
> normalization narrative; and drafting the report prose, which I then edited and
> verified against my own tested implementation. All SQL was executed and validated
> by me on my own SQL Server instance, and all outputs shown are from my runs."*

Adapt this to be truthful to what you actually did. The brief mandates declaration
"at the point(s) of use" — so also add a short inline note in each task where AI
materially helped.

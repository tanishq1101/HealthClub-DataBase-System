# Task 5 — Tableau Dashboard Design

**One business story:** *"Where does the Health Club make its money, and where is
capacity being wasted?"* All six visuals support that single narrative — revenue
concentration, demand vs. capacity, equipment ROI, and member engagement. The
rubric rewards a coherent story, not six unrelated charts.

## Data sources
Two options, both provided in `10_Tableau/`:
- **CSV** (simplest for the video): connect Tableau to the five `dash_*.csv` files.
- **Live SQL** (more impressive): connect Tableau to SQL Server and use the five
  `vw_*` views in `03_DashboardViews.sql`.

For the demo, state which you used and why. CSV is fine and reliable; mention the
views exist so the marker sees the data is database-sourced either way.

---

## The six visuals

| # | Title | Chart type | Source | Business insight it tells |
|---|-------|-----------|--------|---------------------------|
| 1 | Revenue by Class | Horizontal bar, sorted desc | dash_revenue_by_class | Yoga & Spin are the top earners (~£1.2k each); shows where revenue concentrates. |
| 2 | Capacity Utilisation by Session | Bar or heat map, colour by PctFull | dash_session_fill | Several sessions hit 100% (lost demand) while others sit ~50% (wasted capacity) — the core tension of the story. |
| 3 | Top Members by Bookings | Bar (top 10) | dash_member_activity | Identifies most-engaged members; supports retention/PT upsell. |
| 4 | Equipment Usage by Type | Treemap or bar | dash_equipment_usage | Which equipment categories drive pay-as-you-go charges (ROI on machines). |
| 5 | Daily Payment Revenue | Line / area over time | dash_payments_daily | Revenue trend across the month; smooths the per-class view. |
| 6 | KPI summary tiles | Big-number tiles | all | Total revenue, total bookings, avg fill %, active members — the at-a-glance header. |

## Build order in Tableau (keep it simple for the video)
1. Connect data source(s).
2. Build each sheet above (drag dimension to Rows, measure to Columns, sort, colour).
3. New Dashboard → drag the 6 sheets in. Add a title: *"Health Club — Revenue &
   Capacity Overview"*.
4. Add one filter (e.g. ClassName) and set it to apply across sheets → shows
   interactivity, which marks well.
5. Export an image/PDF of the dashboard into `12_Evidence/`.

## Narrative to say on the video (the "story")
> "Revenue is concentrated in Yoga and Spin, but the capacity chart shows those
> same classes are running at 100% — we're turning members away. Meanwhile Pilates
> and some off-peak sessions sit near half-full. The recommendation the data
> supports is to add Yoga/Spin sessions and re-time or promote the under-filled
> ones. Equipment usage shows treadmills and spin bikes generate most PAYG
> charges, justifying their maintenance spend."

That recommendation-from-data is exactly what the "tell an effective story" and the
top rubric band ("contributes to subject debate") reward.

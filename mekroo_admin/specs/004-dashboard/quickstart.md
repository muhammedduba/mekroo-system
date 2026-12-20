# Quickstart: Dashboard

## Run the checks

```powershell
flutter pub get
flutter analyze
flutter test
flutter build web --release
```

To run it in a browser: `flutter run -d chrome --web-port 8080`, then open `/`.

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Stats unit tests | `NetworkStatsModel` matches the formulas of [data-model.md](data-model.md) for the demo network (2 / 2 / 11 / 0, 0%) and for prepared networks: no routes, no cities, fewer than 2 points, 8 routes, ties, decimal averages, half-percent rounding. |
| 2 | Controller tests | Stats are recomputed when the workspace data object changes, and only then. `routesPressed` selects the routes tab. |
| 3 | Layout tests at 650 / 1000 / 1200 / 1550 | Every row of [contracts/dashboard-ui.md](contracts/dashboard-ui.md): columns, gaps, paddings, caption visibility, equal row heights, donut sizes, legend widths, bar fractions. No overflow, also at 360 px and with 100-character names and 200 cities. |
| 4 | Semantics tests | The three chart images carry the exact `aria-label` texts with final values. Mid-animation numbers expose their final text. |
| 5 | Motion tests | At mid-entrance the values are between 0 and final. At the end they are exact. Reduced motion is exact on the first frame. A data change animates old → new and does not replay the entrance. |
| 6 | Navigation test | "استعراض المسارات" (mouse or keyboard) opens `/routes`, with "المسارات" highlighted. Back returns to `/`. |
| 7 | Browser check (release build) | Screenshots at 650 / 1000 / 1200 / 1550 after the entrance match the original layout. No console errors and no external requests. The entrance frame times stay under 16.7 ms. |

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `network_stats_model_test` (15): demo 2 / 2 / 11 / 0, 0%, bars [2, 0], average "5.5"; no routes ("0", "0.0", floors of 1); no cities; under 2 points; 8 routes → 6; ties in data order; 7/3 → "2.3"; 1 of 8 → 13%. |
| 2 | `dashboard_controller_test` (6): starts from the workspace data; an unsaved point edit recomputes (12 points); a toast, tab or search change creates no new state; `routesPressed` selects routes; no updates after close; a single worker. |
| 3 | `dashboard_layout_test` (14), at 650 / 1000 / 1200 / 1550:<br>• Cards: 4 in a row (2 × 2 at 650); gaps 16 / 10; icon at 1 + 20 / 14 + 21.5 from the edge; 21 px icon; label 10 / 9; number 25 / 23; captions only above 1200.<br>• Panels: 13 : 10 split on the right (stacked at ≤1000); 20 gaps; equal row heights; ≥ 310 tall; title at 1 + 24 / 20.<br>• Donut and bars: 170 / 145; gap to the legend 35 / 15 / 45; legend ≥ 110 / 90; bars [1, 0] and the duration fractions; list ≥ 160 / 130; columns 80 + 15 and 15 + 28.<br>• Overflow: 360 px; 100-character names that wrap (D2); a 6-digit duration that overflows to the left; 200 cities capped at 400 px; 8 routes → 6.<br>• No-routes network: both empty messages, the caption 71 px below the message, 0%, "0.0 كم", "0 نقطة", "0 مسار". |
| 4 | `dashboard_semantics_test` (3): the three images carry the exact aria strings, with their parts excluded. Cards, legend, caption and note are read in order. The button is read once. Panel titles are headers. Mid-count, the semantics read the final values ("11", "13.2 كم", "5.5 نقطة") while the screen still shows other numbers. |
| 5 | `dashboard_motion_test` (4), on 16 ms frames: mid-entrance values lie between 0 and final; the first card is ahead of the last; after 1 s the values are exact (8, 1.0, 0.5, "50%"). Reduced motion is exact on the first frame. An unsaved far-point edit animates the km old → new while the cards stay at opacity 1. Leaving mid-entrance throws nothing. Plus `app_count_up_text_test` (5) and `app_equal_height_row_layout_test` (3). |
| 6 | `dashboard_navigation_test` (3): a tap on "استعراض المسارات" opens `/routes` with "المسارات" current and one new history entry, and back returns to `/`. Tab reaches the button after the heading actions and Enter opens `/routes`. The cursor is a pointer. |
| 7 | Release build in headless Chrome:<br>• Screens: `/` at 650 / 1000 / 1200 / 1550 match the original layout; 0 external requests; no console errors; view ready in 581–599 ms.<br>• Frame probe (3 runs, `/cities` → الرئيسية): average 16.77–16.91 ms per frame.<br>• The first frame after the click builds the dashboard (33 ms, once 50 ms) while the previous screen fades out. Every entrance frame after it stays at 16.7 ms. A change to an empty screen shows no such frame.<br>• The button click lands on `/routes`. |
| — | Totals: `flutter analyze` clean; `flutter test` 340 passed. |

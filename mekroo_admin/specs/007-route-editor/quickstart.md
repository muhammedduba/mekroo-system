# Quickstart: Route Editor

## Run the checks

```powershell
flutter analyze
flutter test
flutter build web --release
```

To run it in a browser: `flutter run -d chrome --web-port 8080`, then open `/routes` and press
"تعديل المسار" (or open `/routes/edit`).

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Controller tests | The state follows the workspace. Each event reaches its workspace event. The picker request opens the browser picker at the rectangle and each colour recolours the current route. The camera is shared with the routes screen. |
| 2 | Layout unit tests | Colour field geometry and keyboard; disclosure open / close, marker and semantics; animated list enter, exit, move without flash, kept state, no slide on resize. |
| 3 | Layout tests at 650 / 1000 / 1200 / 1550 and 360 | The matrix of [contracts/editor-ui.md](contracts/editor-ui.md): columns, map minimums, the 850 cap and scroll, toolbar, form rows, card geometry and spacing, one column at ≤1000. No overflow. |
| 4 | Form tests | Name, code (LTR), colour, status with the activation guard and toast, speed clamps, delete with confirm and cancel, back. |
| 5 | Points tests | Order bottom-up, badges, roles, disabled arrows, reorder up / down, rename, delete with draft demotion, coordinates and stop clamps, add mode toggle and hint, map click adds "نقطة n", pin drag. |
| 6 | Semantics tests | Field names, the colour field, disabled arrows, the disclosure state. |
| 7 | Browser check | Screenshots at the 4 widths match the original. Reorder animates; the disclosure opens. The picker input sits over the swatch and its `input` events recolour the route. No console errors. Only map tiles are fetched from outside. |

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `route_edit_controller_test` (13): the demo state (حلب, a1, 7 points, adding off); the state follows add mode, unsaved points and a city without routes; back opens routes with adding off and keeps the edits; name / code / speed (500 → 120); the activation guard and toast, then activation with 2 points; delete cancelled then confirmed (no selection, still on the editor); the picker opens with the route colour at the field and each colour recolours and marks dirty; no picker without a route; map clicks add "نقطة 8" with 0.5 and a drag moves it; point name and clamps (85, −180, 60); reorder +1 / −1; draft demotion; the camera shared with the routes screen. |
| 2 | `app_color_field_layout_test` (4): the 35 px box, the 9 / 7 px swatch insets, the `#777777` border; a click and Enter / Space give the box rectangle; a button named by its label. `app_disclosure_layout_test` (6): closed with the RTL marker; opens with motion and turns; keyboard and Tab order; expanded semantics; hover; reduced motion. `app_animated_list_layout_test` (7): stagger, enter, exit, the slide from the old place without a jump, kept text and focus, no slide on resize, hits where drawn, reduced motion. |
| 3 | `route_edit_layout_test` (14): at 1550 / 1200: details 360 / 300 next to the map (≥ 350 / 280), both 850 tall with the details scrolling; at 1000 / 650 the details under the map, full width, no cap; the map ≥ 650 (450 at 650) and the 520 px area at 650; the frame minimum; the back button (full width and the 9 px indicator at 650); the form rows (14 px under the name, 10 px between rows, equal columns); 7 cards in one column, 16 px apart, 23 px under the hint, 25 px above the note; 20 points at 850; no overflow at 360. |
| 4 | `route_edit_form_test` (8): name (bottom bar, save state), code LTR, colour through the browser picker (map and swatch recoloured), the guard toast with one point, activation with 7, speed 500 → 120 / empty → 1 / 45, delete cancel and confirm (empty state, no bar, city map, still `/routes/edit`), back to `/routes` with adding off. |
| 5 | `route_edit_points_test` (11): bottom-up order, badges, roles, the disabled ends; one and two points; up / down swap with the slide; open disclosure and focus kept on a move; rename; draft demotion (2 points) and kept status (3); clamps and the 0.5 stop step; the toggle, hint and map mode; three map clicks add "نقطة 1–3" (newest on top); a pin drag; the preview of the edited route. |
| 6 | `route_edit_semantics_test` (3): the route fields named by their labels, the select with its value, the colour button; 7 named point fields, delete buttons, arrows with one disabled at each end, 7 closed disclosures; the empty state. |
| 7 | Browser (release build, exact viewports):<br>• Screens: `/routes/edit` at 1550 / 1200 / 1000 / 650, plus `/` and `/routes` at a true 1550, match the original; no console errors; only OSM tiles fetched from outside.<br>• Sizes against a reference render of the original markup: inputs 33, colour 35, status select 35, toggle 31, point name 21, city select 40, toolbar 42 (see [research.md](research.md) R10).<br>• Motion: the disclosure holds 16.7 ms frames (max 16.8). A reorder slides at 16.7 ms; the click frame itself takes 33 ms on "up" clicks (67 ms on the first one, while warming up), and none on "down" clicks.<br>• Picker: the hidden colour input sits exactly over the field (156.5 × 35, opacity 0, `tabIndex −1`, `aria-hidden`), Chrome's own picker opens, and an `input` event recolours the swatch, line, pins, bus and badges. |
| — | Totals: `flutter analyze` clean; `flutter test` 526 passed. |

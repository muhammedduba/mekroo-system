# Quickstart: Routes Screen

## Run the checks

```powershell
flutter analyze
flutter test
flutter build web --release
```

To run it in a browser: `flutter run -d chrome --web-port 8080`, then open `/routes`.

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Controller tests | The state follows the workspace. Each event reaches its workspace event. The camera memory keeps the camera across routes ↔ edit and forgets it elsewhere. |
| 2 | Layout tests at 650 / 1000 / 1200 / 1550 and 360 | The matrix of [contracts/routes-ui.md](contracts/routes-ui.md): columns, frame minimum, equal pane heights, summary cap and scroll, card variants, strip, toolbar, bottom bar. No overflow. |
| 3 | Flow tests | City, search, select, edit, create (with required fields, max length, Enter, then the editor with add mode on), and the preview (open, close by backdrop, X and Esc). |
| 4 | Summary tests | Reversed order, numbers, roles, one point, no points, no route. |
| 5 | Semantics tests | The select label, the card texts and selected state, the dialogs. |
| 6 | Browser check | Screenshots at the 4 widths match the original. The modal and preview open. No console errors. Only map tiles are fetched from outside. |

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `routes_controller_test` (9): the demo state (حلب, a1 / a6, a1 selected); a card selects and leaves add mode; another city selects its first route (none), leaves add mode and keeps the search; the search filters `"{name} {code}"` case-sensitively and keeps a hidden selection; creation trims, selects, clears the search, turns on adding, opens the editor and marks dirty; a blank name creates nothing; edit opens with adding off; the camera is kept per city; unsaved edits show at once. `app_map_camera_service_test` (3) and the layout helper tests: equal-height row tracks (6), fill column (3). |
| 2 | `routes_layout_test` (11):<br>• Panes at 1550 / 1200 / 1000 / 650: list 220 / 180 / 170 / strip; summary 286 / 250 / below / below; equal pane heights ≥ 718 / 668; summary within 800 / 750; map ≥ 450 (440 + bar ≥ 500 at 650).<br>• Cards: the code in the bottom corner at ≤1200, the strip of two at 650; the bottom bar hides time and km at ≤1200.<br>• Toolbar: the top margin collapses to 2 px; search 260 px, or 65% at 650; stacked at 650.<br>• No overflow at 360 px. |
| 3 | `routes_flow_test` (7): a card selects the route everywhere (card, map with 4 points, summary, bottom bar); دمشق gives the empty list and summary, the map on دمشق and a count of 0; the search "A/6" leaves one card with a count of 1 and keeps the selection; "تعديل المسار" opens `/routes/edit` with adding off; the 7 points read from destination to origin with 1 / 5 / 1 roles and the formula minutes and km; one point is the origin; no points shows its message; 20 points cap the summary at 750 with scroll. |
| 4 | `routes_dialogs_test` (12):<br>• Modal: 440 px with 30 / 22 px padding and the name focused; an empty field focuses itself and shows "يُرجى ملء هذا الحقل." (name, then code); a name of spaces keeps it open; max lengths 100 / 20, the code LTR; Enter creates, then selects, clears the search, turns on adding, marks dirty and opens `/routes/edit`; the backdrop doesn't close it, while Esc and X do.<br>• Preview: 380 × 800 (85% of 700 at 650); the preview map is 330 px; the sheet runs from destination to origin with its tags, a one-point route shows both tags; a click inside keeps it open, while outside, X and Esc close it. |
| 5 | `routes_semantics_test` (3): the select is named "اختر المدينة"; cards are buttons that read their texts, with selected true / false; the modal is a named route with a header. |
| 6 | Browser (release build):<br>• Screens: `/routes` at 1550 / 1200 / 1000 / 650 matches the original (the panes, the ≤1000 summary below, the ≤650 strip).<br>• Dialogs: a click on "مسار جديد" opens the modal over the blurred backdrop, Esc closes it, and "معاينة" opens the phone with the map, sheet, tags and 9:41.<br>• Console and network: no console errors; the only external requests were OSM tiles. |
| — | Totals: `flutter analyze` clean; `flutter test` 460 passed. |

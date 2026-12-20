# Quickstart: Cities and Settings

## Run the checks

```powershell
flutter analyze
flutter test
flutter build web --release
```

To run it in a browser: `flutter run -d chrome --web-port 8080`, then open `/cities` or
`/settings` (or use the sidebar).

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Pure tests | The column algorithm gives the 6 measured rows of [research.md](research.md) R2; the number parser accepts and refuses Chrome's cases and writes its messages. |
| 2 | Controller tests | Both states follow the workspace; each event reaches its workspace event; the delete guards in order; create makes the city current; the transfer is not clamped; export downloads. |
| 3 | Layout unit tests | Auto table widths, row heights, borders, middle alignment, scroll width, row presence; inline flow on one line, wrapped and with baselines; the modal frame. |
| 4 | Layout tests at 650 / 1000 / 1200 / 1550 and 360 | The geometry of [contracts/cities-settings-ui.md](contracts/cities-settings-ui.md) within 1 px; the 360 panel scrolls sideways; no overflow. |
| 5 | Flow tests | Rename, clamps, view routes (address `/routes`), every delete case, the modal (valid, each message, Enter, X, Esc), transfer typing and arrows, export, the unsaved state. |
| 6 | Semantics tests | Column headers, field names, buttons, the modal. |
| 7 | Browser check | Screenshots at the 4 widths match the original; the export file equals the original's; the leave-page warning shows with unsaved edits; no console errors. |

## Validation log (2026-10-23)

| # | Result |
|---|---|
| 1 | `app_auto_table_util_test` (5): the 3 cases and the 6 measured widths within 0.1 px. `app_html_number_util_test` (9): Chrome's accepted / refused texts, the check order, Arabic-Indic limits, digit conversion, typed characters. |
| 2 | `cities_controller_test` (11): demo cities and counts; counts follow new routes; rename as typed (empty too); clamps; view routes (current city, first route or none, routes tab); the routes guard, the last-city guard and their order; confirm cancel / accept; create (trimmed, current, stays on cities) and spaces-only. `settings_controller_test` (3): demo 3; unclamped 10 / 70; export with unsaved edits. |
| 3 | `app_inline_flow_layout_test` (12): field beside / under its label, icon on the button baseline or under it, intrinsic widths, LTR, text baselines, the `1fr` grid with content minimums. `app_auto_table_layout_test` (9): the cities table at 1550 / 1200 / 360 (widths, 248 / 289 / 317 heights, positions), intrinsic widths, stagger, grow in / shrink out, reduced motion, kept state, table / row / column-header / cell semantics. `app_modal_layout_test` (3). `app_fields_test` (+6): `clampsTyping`, `fontSize`, and field heights 40 / 38 / 33 on Android and Windows. |
| 4 | `cities_layout_test` (6) at 1550 / 1200 / 1000 / 650: columns from the measured contents at our width, header centring, the field beside or under its text, the delete beside or under the button, row centring, Chrome's row heights (102 / 116), 360 with the narrowest columns, the padding scrolling with the table, colours and sizes. `settings_layout_test` (6): every CSS gap at the 4 widths, 280 px field, panel 503 / 501, no overflow at 360. |
| 5 | `cities_flow_test` (7), `new_city_dialog_test` (8), `settings_flow_test` (4): rename to the routes toolbar, clamps and arrows, view routes at `/routes`, both toasts, confirm with the leaving row; the modal at 1550 / 650, every message in order, bad numbers, typed characters and Arabic digits, spaces-only, Enter creates (row grows in, city current, stays on `/cities`), X / Esc / backdrop; transfer typing, 70 kept, empty 0, arrows within 0..60, export equal to the header's. |
| 6 | `cities_semantics_test` (5): one table of 3 rows, 4 column headers, 8 cells; named fields and buttons; Tab row by row, right to left; the named modal; the settings field, export and headings. |
| 7 | Browser (release build, exact viewports, pixel scans of 1:1 screenshots):<br>• Cities table against the reference render: 1550 table 248 tall, rows 102, name field 40 at 74.5; ≤1200 289 / 116 / 94.5; 360 317 / 130 and the panel scrolls sideways; buttons within 1 px.<br>• Settings panel 503 tall, field 38 at 132.5, info box 141.5 at 198.5 (Chrome 503.16 / 132.56 / 141.59 / 198.56).<br>• The modal shows "يجب أن تكون القيمة أقل من أو تساوي ٨٥." for 90 and creates the city once fixed.<br>• Row delete: 63 frames at 16.3 ms (max 16.8, none over 20).<br>• Leave-page warning: `beforeunload` fires with unsaved edits (deferred from phase 003).<br>• Export: `mekroo-network.json` is byte-for-byte the original `exportData()` output of the same demo (2397 bytes).<br>• No console errors; no outside requests on these screens.<br>• Fields on every screen now match Chrome by pixels (see research R10); `/routes` toolbar still 42 px. |
| — | Totals: `flutter analyze` clean; `flutter test` 619 passed. |

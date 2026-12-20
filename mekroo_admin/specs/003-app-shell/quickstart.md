# Quickstart: App Shell

## Run the checks

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build web --release
```

To run it in a browser: `flutter run -d chrome --web-port 8080`.

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Widget tests of the shell at 650 / 1000 / 1200 / 1550 | Sidebar width 0 / 74 / 185 / 224. Header 60 / 76 / 76 / 76. Icons only at ≤1000. No overflow. |
| 2 | Navigation tests | Each row of [contracts/navigation.md](contracts/navigation.md) N1–N7 passes. |
| 3 | Shell controller tests | Router↔workspace sync with no loop. Leave warning follows dirty. Export and save are forwarded. |
| 4 | Save-state tests | initial → unsaved → saved, with the pill text and dot color of [data-model.md](data-model.md). |
| 5 | Banner tests | Error with the sign-in link only when not loaded. Sample only at revision 0. Both animate. |
| 6 | Browser walk (release build) | `/` → المدن → الإعدادات → back → back → forward gives the right addresses and screens. `/abc` ends at `/` with no extra entry. `/routes/edit` highlights المسارات with no dot. |
| 7 | Browser leave warning | After an edit (e.g. a test hook, or later screens), reload asks for confirmation. After a save it does not. |
| 8 | Browser export | Clicking "تصدير البيانات" downloads `mekroo-network.json`, byte-identical to the 002 fixture. |
| 9 | Headless Chrome check | No console errors and no external requests at startup. |

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `shell_layout_test`: at 650/1000/1200/1550 the sidebar is 0×900 / 74×900 / 185×900 / 224×900, the header 60/76/76/76, and the title 22/27/27/27. Full sidebar content only above 1000. Actions are stacked at 1000 only. The banner and the screen take the full content width. The footer tagline is hidden at 650. Also covered: a 500 px-high window with no overflow, the animated resize, and the Tab order (brand → 4 nav items → side-tip link → export → save). |
| 2 | `shell_navigation_test`: N1 on the 5 addresses; N2 `/abc` → `/`; N3 sidebar to the address; N4 back/forward through the platform message (screen only); N5 same item; N6 the outgoing heading is gone after 300 ms; N7 edits kept. |
| 3 | `shell_controller_test` (9): two-way sync with no loop, nothing sent before the tabs start, the leave warning follows dirty (written only on change), export and save forwarded, links, and brand scroll to top. |
| 4 | `workspace_save_state_test` and `shell_feedback_test`: initial → unsaved (amber) → saving ("جارٍ الحفظ…", disabled) → saved, with the toast at the bottom center gone after 4 s. A conflict keeps the edits unsaved. |
| 5 | Banners: a 401 shows the error, the sign-in link (→ `openInWindow('/signin-with-chatgpt?return_to=/')`) and the sample banner. A 409 shows no link. The first save collapses the sample banner. Reduced motion: a fade only, no scale. |
| 6 | Release build in headless Chrome at 1550×900: sidebar `/` → المدن → الإعدادات (one entry each) → same item (no entry) → back `/cities` → back `/` → forward `/cities`. Opening `/settings`, `/abc`, `/x/y` and `/cities/` adds exactly one entry each, with unknown addresses at `/` (R13). |
| 7 | Leave warning: covered by `shell_controller_test` with the fake browser (true after an edit, false after a save). In-browser check deferred: the shell has no editable field yet. The first editing screens arrive in phases 006–008, which will reload with unsaved edits and confirm the native dialog. |
| 8 | Browser export: clicking "تصدير البيانات" downloaded `mekroo-network.json`, 2279 bytes, byte-identical to `test/fixtures/demo_export.json`. This closes the deferred 002 check. |
| 9 | Headless Chrome at `/`, `/cities`, `/routes/edit` and `/abc`: 0 external requests, no console errors, view ready in 563–599 ms. Screenshots at 650/1000/1200/1550 match the original frame. |
| — | Totals: `flutter analyze` clean; `flutter test` 287 passed. |

# Quickstart: Foundation

## Prerequisites

- Flutter 3.47.x stable with Dart 3.13 (`flutter --version`).
- Chrome, for `flutter run -d chrome`.
- The repository is checked out on branch `001-foundation`.

## Setup

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates lib/app/routes/app_pages.gr.dart
```

## Validate

| # | Command / action | Expected |
|---|---|---|
| 1 | `flutter analyze` | `No issues found!` |
| 2 | `flutter test` | All tests pass, including the color, text, breakpoint, number-clamp, control, toast, dialog, scope, ApiProvider and boot tests. |
| 3 | `flutter run -d chrome` | The tab title is "مكروو \| إدارة المسارات". The page background is #f7f9fa, with no white flash. `document.dir` is `rtl` and `lang` is `ar`. |
| 4 | DevTools → Network, filter "fonts.g" | No request to Google Fonts; Alexandria and Arimo load from `assets/`. |
| 5 | Open `http://localhost:<port>/does-not-exist` | The placeholder home is shown and the URL becomes `/`. |
| 6 | Browser reload | The placeholder renders again with no console errors. |
| 7 | OS setting "reduce motion" on, then reload | The app runs. The widget tests cover the instant transitions. |
| 8 | `flutter build web --release` | The build succeeds and `build/web/index.html` keeps the `ar` / `rtl` / title / background. |

## Notes

- **Path URLs**: with path URLs, a static host must rewrite unknown paths to
  `index.html`. The `flutter run` dev server already does.
- **Catalogue tests**: the catalogue tests read `reference/web/app/*.{css,tsx}`, so run
  `flutter test` from the repository root.

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `flutter analyze` → No issues found. |
| 2 | `flutter test` → 117 tests, all passed. |
| 3 | Headless Chrome on the release build: title "مكروو \| إدارة المسارات", `lang=ar-SA`, `dir=rtl`, body background `rgb(247, 249, 250)`, no console errors. |
| 4 | 25 requests, 0 to an external host: fonts, CanvasKit and the fallback Roboto are all served from the app (research R18). |
| 5 | `/does-not-exist` → URL becomes `/` and the placeholder is shown. |
| 6 | Covered by row 5: that run was a fresh full-page load of a URL, which is what a reload is. No console errors. |
| 7 | Reduced motion is covered by widget tests (press scale duration 0, the toast and fade-slide only fade). |
| 8 | `flutter build web --release` succeeded; `build/web/index.html` keeps `ar` / `rtl` / title / background. |
| SC-001 | Flutter view ready 839 ms after navigation (localhost, release). |
| SC-008 | The placeholder has no interactive control yet, so a profile-mode frame capture is not possible in this phase. Widget tests show hover and press state changes within one pump. The real 60 fps capture is recorded in phase 003, where controls are on screen. |

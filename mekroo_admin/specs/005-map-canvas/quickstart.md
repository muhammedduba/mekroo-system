# Quickstart: Route Map

## Run the checks

```powershell
flutter analyze
flutter test
flutter build web --release
```

The browser check uses a temporary preview entry (removed before the commit).

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Press tracker unit tests | Every SC-002 sequence gives the original result. |
| 2 | Drawing tests | Pin centers match the original `project()` within 1 px. Line, pin, label and overlay values match [contracts/map-ui.md](contracts/map-ui.md). |
| 3 | Interaction tests | Pin drags, add clicks, pans and control presses give exactly the expected callbacks in each mode. The cursors are right. |
| 4 | Camera tests | Zoom clamps at 5 and 18. Glides end exactly on target. A city change re-centers at 14. A far target jumps. Reduced motion is instant. |
| 5 | Page tests | The wheel scrolls the parent page. A touch drag pans the map, not the page. |
| 6 | Feedback tests | A failing tile shows the banner. The attribution opens the copyright page in a new tab. The preview hides the label and hint. |
| 7 | Browser check | Real tiles with the filter. The screenshot matches the original map. Pan and pin drag stay at 60 fps. No console errors. The only external requests are OSM tiles. |

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `app_map_press_tracker_test` (19): in all 3 modes, clicks (≤ 4 px) add only in `adding`; drags of more than 4 px pan by the exact delta and stay drags; pin presses move from the first move in the editable modes and never pan or add; a pin click adds nothing. `app_color_filters_test` (3): the W3C matrix × 1.03, grays keep their tone, and the identity at saturation 1. |
| 2 | `app_map_drawing_test` (13):<br>• Pins: the 7 demo pin centers are within 1 px of the original `project()` at zoom 14; numbered 1–7; 24 × 24; the first and last labels sit 21 px above the pin center, centered.<br>• Line and pins: a one-point route has one pin and no line; no route has no line and no pins; the polylines are white 9 + route color 5, round join, butt cap.<br>• Overlays: label 18 / 17, tools 16 / 18 at 36 × 37 stacked, note 30 from the bottom and centered, attribution in the corner as LTR "© …".<br>• Variants: the preview hides the label and hint; heights 440 / 500 / 450 / 450 at 650 / 1000 / 1200 / 1550; the camera starts at the city at zoom 14. |
| 3 | `app_map_interaction_test` (17), with real mouse gestures:<br>• Pins: a drag in editable and adding reports every move at the pointer (< 0.01 px) without panning; a read-only pin drag moves nothing; of two pins at one place, the later one takes the press.<br>• Clicks and drags: a click adds at the click only in adding; a drag of more than 4 px pans and adds nothing; pin, tool and attribution presses add nothing; the label pans and the hint passes clicks through; secondary-button drags are ignored.<br>• Tooltips and cursors are set per mode. |
| 4 | `app_map_camera_test` (11):<br>• Pan: exactly 100 px in projected pixels.<br>• Zoom: zoom-in passes through the in-between values and lands exactly on 15; two quick clicks give 16; the clamps hold at 18 and 5.<br>• Re-centering: the center tool and a focus change glide back to the city at zoom 14; Damascus is reached in a jump.<br>• Control: reduced motion is instant; a press freezes a glide; a new route keeps the same `TileLayer` State.<br>• In a scrolling page: the wheel scrolls the page (offset 100) while the zoom stays 14; a touch drag pans the map while the page stays at 0. |
| 5 | `app_map_feedback_test` (7): a failing tile shows the banner (70 / 15 / 15), which stays; the hint follows each mode; the attribution opens `AppUrls.mapAttribution` in a new tab; Tab goes zoom in → zoom out → center → attribution (flutter_map's own focus node is kept out of the Tab order), and Enter on "تكبير" zooms to 15. |
| 6 | Browser (release build of a temporary preview entry with real tiles, 900 × 700, removed afterwards):<br>• Rendering: the screenshot shows the muted OSM tiles, the cased green line, pins 1–7 with "ساحة الجامعة" and "مشفى الرازي", and all overlays. It found the RTL attribution "contributors ©" bug, now fixed and tested.<br>• Frame probe (60-step mouse drags): pin drag average 16.77 ms with one 33 ms frame; pan average 16.65 ms with no long frame. The pin followed the pointer and the pan moved the view by the drag.<br>• Console and network: no console errors; the only external requests were `tile.openstreetmap.org`. |
| — | Totals: `flutter analyze` clean; `flutter test` 409 passed. |

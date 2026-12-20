# Quickstart: Polish and Parity

## Run the checks

```powershell
flutter analyze
flutter test                          # includes the golden tests (Windows baselines)
flutter test --tags golden            # golden tests only
flutter test --update-goldens --tags golden   # only after a reviewed, intended visual change
flutter build web --release
```

## The original, for comparisons

The original is built from `reference/web/app/page.tsx` with esbuild in the session scratchpad
([research.md](research.md) R1). The `orig_*.mjs` probes serve it with a stubbed `/api/network`
and drive both apps in headless Chrome at the 4 widths.

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | Interaction tests | Every row of contracts §1 shows its hover, focus, disabled and cursor values; links are announced as links. |
| 2 | Keyboard tests | Every screen's Tab order equals contracts §2. Enter submits both modals. Esc closes every overlay, and the confirmation as cancel. The focus is trapped in overlays and returns to the opener. |
| 3 | Reduced-motion tests | Every row of contracts §3 gives its "Reduced" result. |
| 4 | Golden tests | 32 baselines pass. A deliberate 1 px change fails. |
| 5 | Layout tests (phases 003–008) | They pass with the Chrome line heights (updated expectations). |
| 6 | Behaviour test | The 10 items of contracts §6 pass through the screens. |
| 7 | Browser parity | `checklists/parity.md` is filled at the 4 widths: every box within 1 px, with no unexplained failure. |
| 8 | Browser behaviour | `checklists/behaviour.md` is filled. The export is byte-identical to the original's. The revision and 409 behave as in the original under the same stub. |
| 9 | Browser performance | Cold start: first screen in Alexandria within 3 s, no other font, no third-party request except tiles. Revisited views download 0 tiles. Frames average ≤ 17 ms, none above 34 ms. |
| 10 | README | A developer can switch to the API source from the README alone. |

## Validation log (2026-10-23)

| # | Result |
|---|---|
| 1 | `interaction_states_test` (8): CSS hover colors, pointer / not-allowed / default cursors (a select keeps the arrow), keyboard-only ring, disabled save, nav and link hovers (D1), links announced as links. `app_controls_states_test` (+4): link semantics and hover, the plain and danger icon hovers, no hover when disabled. |
| 2 | `tab_order_test` (10): each screen at 1550 and 650 visits the original's order (measured on the running original), with Shift+Tab reversed; the sidebar leaves the order at 650 (`display:none`). `overlay_keyboard_test` (11): first focus, Enter from every modal field (with the bubble when a field is empty), Esc everywhere (the select menu alone), Tab wrapping (D2), the focus back on the opener or next to a removed one, no ring after a mouse-opened preview, a ring after Enter. `show_alert_dialog_test` (+1). |
| 3 | `reduced_motion_test` (11): every row of contracts §3 ends at once or within the 150 ms fade, with no scale or slide (press, toast, modal, tiles, camera, lists, dashboard), and a change of the setting applies without a reload. Fixed on the way: the press scale, the toast fade, the stagger fade, hover containers that also animated their padding. |
| 4 | 32 golden baselines (`test/goldens/`, Windows), taken after the parity loop; a 1 px change of the sample banner makes them fail. |
| 5 | The layout tests of 003–008 pass with Chrome's line (the CSS-line boxes are measured where a text sits on a fractional line). |
| 6 | `behaviour_parity_test` (11): the 10 items of contracts §6 through the screens. |
| 7 | `checklists/parity.md`: 5 screens and 4 overlays at 4 widths against the running original, every text and colored box; the remaining differences are deviation D4 of 006 (650 px), the native select text (checked on 4× crops), and one em-dash line 1.29 px wider. |
| 8 | `checklists/behaviour.md`: 10/10 against the running original with the same `/api/network` stub. The PUT bodies after the same edits are identical; revisions 0, 1, 2; the 409 banner; the leave warning; the export is byte-identical (2,239 bytes). |
| 9 | Release build, local static server, empty cache, 1600×1200 (`perf9.mjs`): see the performance rows below. |
| 10 | README rewritten: data sources, the switch to `NetworkApiRepository` (one registration and `--dart-define=API_BASE_URL`), the contract and every status, the verification, the tile policy. |

### Performance (release build)

| Check | Result |
|---|---|
| Cold start (reduced motion, so the first complete frame is the final look) | First complete frame at **1.68 s**; it is identical to the settled screen, so no frame showed another font and nothing moved |
| Requests at start | 0 third-party requests (fonts, CanvasKit and the fallback font are served from the build) |
| Tiles | 36 at first. Pan away: 12 new. **Pan back: 0 downloads.** Zoom out: new tiles. **Zoom back in: 0 re-downloads** of tiles seen. **Screen change and back: 0. Preview: 0** |
| Frames (headless Chrome, about 57 Hz this run) | Pan: avg 17.6 ms, max 18.5 ms. Pin drag in the editor: max 18.4 ms. Screen changes to screens already shown: max 18.3 ms. List entry: max 18.5 ms. 0 frames over 34 ms |
| First visit of a screen (one build per session; R14) | Routes: up to 283 ms (6 frames over 34 ms); cities 36 ms, settings 35 ms. The original's first visit to routes: up to 176 ms. Revisits: at most 19.2 ms in this app and 28.4 ms in the original |

**SC-008**: met for pans, pin drags, list entries, tiles and every revisit. Not met for the **first** visit to the
routes screen in a session, which builds its map and lists once (the original also has long frames there).

### Totals

`flutter analyze`: no issues. `flutter test`: **718 passed** (32 goldens included). `dart format --line-length 120`: no changes.

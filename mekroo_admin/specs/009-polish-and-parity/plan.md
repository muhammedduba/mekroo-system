# Implementation Plan: Polish and Parity

**Branch**: `009-polish-and-parity` | **Date**: 2026-10-23 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/009-polish-and-parity/spec.md`

## Summary

This last phase checks the whole app against the original and closes what earlier phases left open.

**Reference**: the original is built from its own `page.tsx` and run in headless Chrome with a
stubbed server ([research](research.md) R1). Its Tab orders, boxes, numbers and export bytes are the
references.

**Fixes in the shared layer**:
- link semantics and the missing hover states;
- the trapped dialog focus;
- Chrome's normal text line in the style catalogue;
- the shared tile provider, retry of failed tiles, and no tile fade with reduced motion.

**New tests**:
- interaction states;
- Tab orders;
- reduced motion;
- 32 golden images;
- one screen-level behaviour-parity test.

**Browser documents**: the parity and behaviour checklists, filled from browser probes.

**README**: rewritten for the API switch.

## Technical Context

**Language/Version**: Dart 3.13 / Flutter 3.47 (web only).

**Primary Dependencies**:
- GetX, auto_route, equatable, dartz, dio, flutter_animate;
- google_fonts (bundled), lucide_icons_flutter 4.0.1 (Lucide 1.60.0);
- flutter_map 8.3.2, latlong2, uuid, intl, package:web.

No new package.

**Storage**: N/A. The fake repository stays the default.

**Testing**:
- `flutter_test` widget and unit tests;
- `matchesGoldenFile` goldens tagged `golden`;
- headless Chrome probes, which are scratchpad Node scripts and not part of the repo.

**Target Platform**: Chrome (desktop and phone widths); release build on CanvasKit.

**Project Type**: single Flutter web app.

**Performance Goals**:
- first screen ≤ 3 s on a cold local start;
- 0 tile re-downloads on revisits;
- frames averaging ≤ 17 ms, none above 34 ms.

**Constraints**:
- `reference/` is read-only;
- no new screen or rule;
- every value comes from `globals.css`;
- deviations are recorded in the spec.

**Scale/Scope**: 5 screens, 6 overlays and states, 4 widths, about 20 kinds of interactive elements,
20 animations.

## Constitution Check (before design)

| Principle | Status |
|---|---|
| I. UI parity | ✅ The phase measures every screen against the running original and fixes the text-line and baseline gaps. The new hovers are recorded as D1. |
| II. Logic parity | ✅ The behaviour checklist takes its expected values from the original's code. There is no rule change. The confirmation keeps its phase 001 cancel-first focus (deviation D4, clarified). |
| III. Mekroo architecture | ✅ Only the shared layouts, theme and utils change. There is no new controller. New code follows the regions and doc comments. |
| IV. Motion | ✅ Every animation is inventoried and checked under reduced motion; the tile fade is fixed. |
| V. Web-native | ✅ Hover on every control, link semantics, the original's Tab order, Esc, focus trap and return, and the leave warning checked again. |
| VI. Arabic RTL | ✅ No new text except the accessible name "إغلاق" if it is missing. That name goes through `AppStrings`. |
| VII. Testing | ✅ New interaction, keyboard, motion, golden and behaviour tests. The layout tests keep 650 / 1000 / 1200 / 1550. `flutter analyze` must stay clean. |

**Result**: pass. There are no violations to justify.

## Project Structure

### Documentation (this feature)

```text
specs/009-polish-and-parity/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/polish-ui.md      # interaction inventory, Tab orders, motion, regions, goldens, behaviour
├── checklists/
│   ├── requirements.md
│   ├── parity.md               # filled from browser measurements (FR-015)
│   └── behaviour.md            # filled from tests and browser checks (FR-020)
└── tasks.md
```

### Source Code (repository root)

```text
lib/app/configs/
├── animations/app_fade_through_stack.dart  # screens kept alive across changes (R14)
├── layouts/app_css_line_layout.dart        # fractional CSS line heights (R13)
├── layouts/app_flex_shrink_row_layout.dart # CSS flex-shrink (R13)
├── layouts/app_link_layout.dart            # <a>: link semantics and hover (D1)
├── utils/app_document_order_traversal_policy.dart  # Tab in document order (R2)
├── layouts/app_select_layout.dart          # Chrome's select arrow, padding, cursor and ring (R13)
├── layouts/app_pressable_layout.dart       # isLink semantics, keyboard-only ring
├── layouts/app_icon_button_layout.dart     # plain hover colour (D1)
├── layouts/map/app_map_layout.dart         # shared provider, error eviction, reduced-motion tiles
├── theme/app_text_style.dart               # normalLine in the catalogue, sized()
├── utils/show_app_dialog.dart              # closedLoop focus scope
lib/app/core/services/app_bindings_services.dart   # one NetworkTileProvider
lib/app/features/shell/design/page/views/   # nav hover, brand / design / sign-in links
lib/app/features/routes/edit/design/page/views/route_points_view.dart  # bottom-up Tab order
README.md                                   # rewritten (FR-027)

test/
├── dart_test.yaml (repo root)              # declares the `golden` tag
├── helpers/golden_helpers.dart             # loadGoldenFonts, pumpGolden
├── manual/parity_main.dart                 # probe build for the browser checks (not run by flutter test)
├── goldens/                                # 5 screen files + overlays, *.png baselines, flutter_test_config.dart
├── app/polish/interaction_states_test.dart
├── app/polish/tab_order_test.dart
├── app/polish/overlay_keyboard_test.dart
├── app/polish/reduced_motion_test.dart
├── app/polish/screen_keep_alive_test.dart
└── app/behaviour_parity_test.dart
```

**Structure Decision**: the same single-app layout as phases 001–008. The cross-screen polish tests
go under `test/app/polish/` because they span features. The goldens sit in `test/goldens/` with
their own config.

## Phases of work

1. **Interaction and keyboard**:
   - `isLink`, hovers (D1), the trapped dialog scope;
   - the point-list Tab order;
   - tests against contracts §1–2.
2. **Reduced motion**: the inventory test (contracts §3) and the tile display fix.
3. **Text lines**:
   - `normalLine` in the catalogue and `sized()`;
   - updated expectations in the older layout tests;
   - browser parity measurement at the 4 widths against the original (contracts §4), and fixes until
     every box is within 1 px; `checklists/parity.md`.
4. **Goldens**: helpers, 32 baselines (contracts §5), and a check that a 1 px change fails.
5. **Behaviour**: `behaviour_parity_test.dart`, browser checks against the original's stub, and
   `checklists/behaviour.md`.
6. **Performance**:
   - shared tile provider and error eviction;
   - cold-start, tile and frame probes on the release build.
7. **README**, format, analyze, the full test run, then the validation log.

## Constitution Check (after design)

The design adds no package, controller or rule. Every visual value comes from `globals.css` or an
existing token. The four deviations are in the spec. The Tab order now follows the original
itself, which strengthens Principle I.

**Result**: pass.

## Complexity Tracking

No violations.

# Implementation Plan: Route Map

**Branch**: `005-map-canvas` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/005-map-canvas/spec.md`

## Summary

This phase ports `MapCanvas` as the shared `AppMapLayout` in `configs/layouts/map/`, Mekroo's own
map folder.

**flutter_map is only a renderer** (R2):
- OSM tiles under the CSS filter;
- the cased route polyline;
- the numbered pins with name labels.

**The pointer rules are ported exactly** (R3). The original handlers live in a pure
`AppMapPressTracker`: the 4 px drag threshold, pin drags in editable mode, and add on a click
in add mode. A `Listener` on the map surface feeds it, and the pins report presses first.

**Page interaction**: the wheel is left to the page, and touch drags stay on the map.

**Overlays** (label, tools, hint, error banner, attribution) follow the CSS values, with the
phone preview variant.

**Camera** (R4, deviation D1):
- moves from the tools and re-centering glide through one animation controller;
- far moves and reduced motion jump;
- screens can keep the camera between the routes screen and the editor (FR-022).

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: flutter_map 8.3.2, latlong2, lucide_icons_flutter, get (DI for the
browser service). No new package.

**Storage**: none.

**Testing**: flutter_test:
- **Unit**: tests for the press tracker and the color matrix.
- **Widgets**: a host of 800 × 600 with injected memory and failing tile providers.
- **Browser**: a temporary preview build with real tiles.

**Target Platform**: web (VM-compilable for tests).

**Project Type**: single Flutter web app.

**Performance Goals**:
- 60 fps pan and pin drag;
- glides of 300 ms or less;
- no tile rebuild on scene changes.

**Constraints**:
- CSS values;
- the exact handler semantics;
- the wheel stays with the page;
- no literals in widgets.

**Scale/Scope**:
- 6 files in `configs/layouts/map/`;
- 1 color filter;
- constants;
- 1 enum.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | Every map value comes from `.map`…`.map-error` ([contracts/map-ui.md](contracts/map-ui.md)). The texts are the existing keys, the icons the original Lucide ones, and the tile filter is the CSS matrix. | PASS |
| II. Logic Parity | The handlers are ported rule by rule (`AppMapPressTracker`): the threshold, pin capture, add on release, zoom 5–18 with a default of 14, and re-centering on the city or focus. The data rules stay in the workspace. | PASS |
| III. Mekroo Architecture & Style | Uses `configs/layouts/map/` like Mekroo, with a scene as data and the layout drawing it. Constants come from `AppConstants`/`AppDimensions`/`AppColors`, the enum is in `configs/enums`, and the comments follow the house style. | PASS |
| IV. Motion | Camera glides of 300 ms through `context.motion` (instant with reduced motion), plus the tile fade-in. | PASS |
| V. Web-Native Feel | Grab / crosshair / move cursors, pointer on the controls, tooltips, focusable tools with a focus ring, the wheel left to the page, the attribution in a new tab. | PASS |
| VI. Arabic RTL First | The overlays are RTL text at their physical CSS positions. All texts are keys. | PASS |
| VII. Testing | Unit tests for the press rules, and widget tests for drawing, modes, gestures, camera, page interaction and feedback. Widths are covered by the minimum-height rule tests at the 4 breakpoints. `flutter analyze` is clean. | PASS |

Deviations D1 (camera glides) and D2 (hover and focus on the tool buttons) are recorded in the
spec.

**Post-design re-check**: PASS.
- The map depends on no feature model.
- The screens build scenes in phases 006–007.

## Project Structure

### Documentation (this feature)

```text
specs/005-map-canvas/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/map-ui.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/app/configs/
├── constant/
│   ├── app_constants.dart              # + mapCameraDuration, mapDragThreshold, mapFarJumpViewports, mapPackageName
│   └── app_dimensions.dart             # + map overlay values (pin label offset 33, tools 36×37, …)
├── enums/app_map_mode_enum.dart        # NEW readOnly / editable / adding
├── theme/
│   ├── app_color_filters.dart          # NEW the .tiles matrix
│   └── app_shadows.dart                # + pin, pin label, map label, tools, note shadows
└── layouts/map/                        # NEW
    ├── app_map_scene.dart              # AppMapScene, AppMapPoint
    ├── app_map_press_tracker.dart      # the MapCanvas pointer rules
    ├── app_map_pin_layout.dart         # .pin + .pin span
    ├── app_map_overlays_layout.dart    # .map-label, .map-tools, .map-note, .map-error, .attribution
    └── app_map_layout.dart             # FlutterMap + surface + camera

test/app/configs/
├── layouts/map/
│   ├── app_map_press_tracker_test.dart
│   ├── app_map_drawing_test.dart
│   ├── app_map_interaction_test.dart
│   ├── app_map_camera_test.dart
│   └── app_map_feedback_test.dart
├── theme/app_color_filters_test.dart
└── helpers → test/helpers/map_tile_providers.dart  # memory + failing tile providers
```

**Structure Decision**: Mekroo puts its map under `configs/layouts/map`, so this port does the
same. No screen changes in this phase: phases 006–007 place the map.

## Complexity Tracking

No constitution violations. Nothing to justify.

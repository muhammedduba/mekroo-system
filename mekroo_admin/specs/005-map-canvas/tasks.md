---

description: "Task list for 005-map-canvas"
---

# Tasks: Route Map

**Input**: `specs/005-map-canvas/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested (Constitution VII, SC-001 to SC-006).

**Style contract**:
- mirror Mekroo (`configs/layouts/map/` like its own map);
- regions and short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets.

## Phase 1: Setup

- [X] T001 [P] Add the constants to `lib/app/configs/constant/app_constants.dart`:
  - `mapCameraDuration = duration300`;
  - `mapDragThreshold = 4`;
  - `mapFarJumpViewports = 2`;
  - `mapPackageName`;
  - `mapZoomStep = 1`.

  Add the map overlay values missing from [contracts/map-ui.md](contracts/map-ui.md) to `lib/app/configs/constant/app_dimensions.dart` (pin label bottom 33, tool 36 × 37, …). Add the pin, label, map-label, tools and note shadows to `lib/app/configs/theme/app_shadows.dart`.
- [X] T002 [P] Create `lib/app/configs/enums/app_map_mode_enum.dart` (`readOnly`, `editable`, `adding`), with `canMovePins`, `canAdd`, `noteKey` and `cursor`.
- [X] T003 [P] Create `lib/app/configs/theme/app_color_filters.dart` with `AppColorFilters.tiles`: the W3C saturate matrix at s = 0.35, times brightness 1.03. Test it in `test/app/configs/theme/app_color_filters_test.dart`, checking the matrix values and that white stays white × 1.03, clamped.

## Phase 2: Foundational

- [X] T004 Write `test/app/configs/layouts/map/app_map_press_tracker_test.dart` first, covering every SC-002 sequence: 3 modes × on or off a pin × moves of ≤4 and >4 (|dx| + |dy|) × up or cancel.
- [X] T005 Create `lib/app/configs/layouts/map/app_map_press_tracker.dart` (`AppMapPressTracker`) with `down`, `move` (→ `AppMapPressAction.none` / `movePin(id)` / `pan(delta)`), `up` (→ add or not) and `cancel`. T004 must pass.
- [X] T006 [P] Create `lib/app/configs/layouts/map/app_map_scene.dart`: `AppMapScene` (`cityId`, `cityName`, `cityCenter`, `color`, `points`) and `AppMapPoint` (`id`, `name`, `point`), both Equatable.
- [X] T007 [P] Create `test/helpers/map_tile_providers.dart`: a `MemoryTileProvider` (a 1 × 1 transparent PNG) and a `FailingTileProvider` (its image stream errors).

## Phase 3: User Story 1 - Drawing (P1) 🎯 MVP

- [X] T008 [US1] Create `lib/app/configs/layouts/map/app_map_pin_layout.dart` (`.pin`, `.pin span`, R6): the pin, the optional label, the tooltip and the move cursor. The label ignores the pointer.
- [X] T009 [US1] Create `lib/app/configs/layouts/map/app_map_overlays_layout.dart`: the map label, the hint, the error banner, the attribution and the tools (`_MapToolButton` built on `AppPressableLayout` with a tooltip), each at its CSS position.
- [X] T010 [US1] Create `lib/app/configs/layouts/map/app_map_layout.dart`. It contains:
  - `FlutterMap` with no interaction and no keyboard;
  - the `ColorFiltered` tile layer;
  - the polyline layer, with 2+ points only;
  - the marker layer;
  - the surface overlays;
  - the tools and attribution above the surface;
  - the minimum height per breakpoint, or from the screen.
- [X] T011 [US1] Create `test/app/configs/layouts/map/app_map_drawing_test.dart`. It checks:
  - the demo route pin centers against the original `project()`;
  - the polyline widths, colors, join and cap;
  - the pin numbers, sizes and colors;
  - labels on the first and last pins only, and one label for a one-point route;
  - no line under 2 points;
  - the overlay positions and styles;
  - the preview hiding the label and hint;
  - the minimum heights at 650 / 1000 / 1200 / 1550.

## Phase 4: User Story 2 - Moving around (P1)

- [X] T012 [US2] In `app_map_layout.dart`, add:
  - panning through the surface `Listener` + tracker;
  - the `EagerGestureRecognizer` for touch;
  - the camera glide (R4: duration, curve, far jump, reduced motion, interruption, stop on press);
  - the zoom tools from the target zoom, clamped 5–18;
  - re-centering on a `cityId` or `focus` change;
  - `initialCenter` / `initialZoom` / `onCameraChanged`.
- [X] T013 [US2] Create `test/app/configs/layouts/map/app_map_camera_test.dart`. It checks:
  - a pan of 100 px moves the center by exactly 100 px at the current zoom;
  - zoom clamps at 5 and 18;
  - glides end exactly on target within 300 ms;
  - double-clicking zoom-in gives +2;
  - a city change re-centers at 14 and jumps when far;
  - reduced motion is instant;
  - a press stops a glide;
  - `onCameraChanged` reports;
  - a scene change keeps the same tile layer state (FR-023).

  Page interaction:
  - the wheel over the map scrolls a parent `SingleChildScrollView` and keeps the zoom;
  - a touch drag pans the map while the page offset stays 0.

## Phase 5: User Story 3 - Editing points (P1)

- [X] T014 [US3] In `app_map_layout.dart`, add:
  - pin presses recorded before the surface press;
  - `onMove` on each move in editable and adding modes;
  - `onAdd` on release;
  - the cursors per mode.
- [X] T015 [US3] Create `test/app/configs/layouts/map/app_map_interaction_test.dart`, using real gestures in each mode:
  - pin drag → `onMove` positions under the pointer, with no pan;
  - click → `onAdd` at the position (adding only);
  - a drag of more than 4 px → pan with no add;
  - a click on a tool, the attribution or a pin → no add;
  - a read-only pin drag → nothing;
  - the topmost of two overlapping pins wins;
  - tooltips per mode;
  - cursors per mode.

## Phase 6: User Story 4 - Feedback (P2)

- [X] T016 [US4] In `app_map_layout.dart`, add:
  - `errorTileCallback` → the banner, kept while mounted;
  - the hint text per mode;
  - the attribution → `AppBrowserService.openInNewTab(AppUrls.mapAttribution)`.
- [X] T017 [US4] Create `test/app/configs/layouts/map/app_map_feedback_test.dart`, checking:
  - a failing provider shows the banner;
  - the hint per mode;
  - the attribution opens a new tab (fake browser);
  - the tools have accessible names and are reached with Tab and activated with Enter.

## Phase 7: Polish

- [X] T018 Run `flutter analyze` and `flutter test`, and fix everything.
- [X] T019 Browser check with a temporary preview entry, `test/manual/map_preview_main.dart` (built with `-t` into a separate output, removed afterwards). Capture:
  - a screenshot with real tiles;
  - a frame probe while panning and dragging a pin;
  - the console and network.

  Record the results in [quickstart.md](quickstart.md).

## Dependencies

- T001–T003, then T004–T007, then US1 (T008–T011), then US2 (T012–T013), then US3 (T014–T015), then US4 (T016–T017), then Polish.
- [P] markers: T001, T002 and T003 can run together, and T006 and T007 can run together.

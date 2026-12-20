---

description: "Task list for 007-route-editor"
---

# Tasks: Route Editor

**Input**: `specs/007-route-editor/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested (Constitution VII, SC-001 to SC-005).

**Style contract**:
- mirror Mekroo;
- regions and short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets.

## Phase 1: Setup

- [X] T001 [P] Add the missing editor values from [contracts/editor-ui.md](contracts/editor-ui.md): `colorSwatchBorder` (`#777777`) in `lib/app/configs/theme/app_colors.dart`; the swatch insets, the disclosure marker size and gap, and any missing sizes in `lib/app/configs/constant/app_dimensions.dart`; the list and disclosure durations and the coordinate / stop steps (`0.00001`, `0.5`) in `lib/app/configs/constant/app_constants.dart`.
- [X] T002 [P] Add `pickColor({color, rect, onChanged})` to `lib/app/core/services/browser/app_browser_service.dart`:
  - the web implementation keeps one hidden `<input type="color">` (fixed, opacity 0, no pointer events, `tabindex -1`, `aria-hidden`), moves it over `rect`, sets the value, forwards each `input` event, and calls `showPicker()` (falling back to `click()`);
  - the stub does nothing;
  - `test/helpers/fake_browser_service.dart` records the requests and exposes `emitColor`.
- [X] T003 [P] Extend `lib/app/configs/layouts/app_icon_button_layout.dart` with a `padding` (default 5) and the disabled look (40% opacity; `onPressed` null). Existing tests stay green.

## Phase 2: Foundational

- [X] T004 [P] Create `lib/app/configs/layouts/app_color_field_layout.dart` (label, 35 px box, swatch wrapper 4 × 2 px, swatch with the 1 px `#777777` border; pressable with no scale, named by the label; `onPick(Rect)` with its global rectangle) and `test/app/configs/layouts/app_color_field_layout_test.dart`.
- [X] T005 [P] Create `lib/app/configs/layouts/app_disclosure_layout.dart` (summary row with the turning triangle marker, `AppAnimatedSizeFade` body, closed by default, semantics button with expanded state) and `test/app/configs/layouts/app_disclosure_layout_test.dart`.
- [X] T006 [P] Create `lib/app/configs/animations/app_animated_list_layout.dart` (keyed children: stagger on first build, size-fade enter and exit, FLIP move on order change only, `KeyedSubtree` wrappers, reduced motion) and `test/app/configs/animations/app_animated_list_layout_test.dart` (enter, exit, move without flash, kept state, no slide on resize).
- [X] T007 Extract the shared routes pieces into `lib/app/features/routes/shared/design/views/`:
  - `route_toolbar_frame_view.dart` (the row / ≤650 column and the collapsed top margin);
  - `route_editor_frame_view.dart` (border, radius, clip, 670 / 720 minimum);
  - `route_details_pane_view.dart` (right border, 18 px padding, `min(row, cap)` with scroll above 1000; top border and no cap at ≤1000).

  Move `routes_page.dart`, `routes_toolbar_view.dart` and `route_summary_view.dart` onto them. The routes tests stay green unchanged.
- [X] T008 Extend `route_map_area_view.dart` with `mapMinHeight` and `mobileMinHeight` (defaults keep the routes screen).
- [X] T009 Create `lib/app/features/routes/edit/design/controller/{route_edit_event,route_edit_state,route_edit_controller}.dart` per [data-model.md](data-model.md), and register `RouteEditController` (lazyPut, fenix) in `app_bindings_services.dart`.
- [X] T010 Write `test/app/features/routes/edit/route_edit_controller_test.dart`: the state derivation (demo, no route, adding), each event reaching the workspace, the picker request and forwarded colours, nothing without a route, the camera memory.

## Phase 3: User Story 1 + 4 - Edit details at every width (P1) 🎯 MVP

- [X] T011 [US1] Replace `lib/app/features/routes/edit/design/page/route_edit_page.dart` with a `GetView` + `AutoRouteWrapper` scope: a column of the toolbar and the editor frame (above 1000: `fr(1, min 350 / 280)` | `fixed(360 / 300)`; ≤1000: map area then details). The map area: editable / adding, 650 (450 at ≤650) and 520, `onAdd` / `onMove`, the camera, the preview.
- [X] T012 [US1] Create `route_edit_toolbar_view.dart` (back button, full width at ≤650; the indicator 10 / 9 px).
- [X] T013 [US1] Create `route_details_form_view.dart`: the heading with delete, the name label (14 px below, + 10 px above at ≤650), the `.two-col` rows (code LTR, colour field, status select, speed 1–120) with the collapsed margins, and the empty state without a route.
- [X] T014 [US1] Create `test/app/features/routes/edit/route_edit_layout_test.dart` (the contract matrix at the 4 widths, the 850 cap and scroll, the map minimums and the 520 area, the toolbar, the form rows, plus 360 with no overflow).
- [X] T015 [US1] Create `test/app/features/routes/edit/route_edit_form_test.dart`: name, code, colour (press → picker at the swatch, emitted colours recolour), status with the guard and toast, speed clamps, delete with confirm and cancel, back to `/routes` with adding off.

## Phase 4: User Story 2 + 3 - Points and map (P1)

- [X] T016 [US2] Create `route_point_card_view.dart`: the top row (badge, bare name field named "اسم النقطة", delete X 14), the meta row (role, arrows with disabled ends), and the disclosure with lat / lng / stop fields (steps 0.00001 / 0.5, clamps).
- [X] T017 [US2] Create `route_points_view.dart`: the heading with count and the small toggle, the hint, the bottom-up `AppAnimatedListLayout` keyed by the route id (8 px card margins, no collapse), and the estimate note.
- [X] T018 [US2] Create `test/app/features/routes/edit/route_edit_points_test.dart`:
  - order, badges, roles, disabled arrows (7, 1 and 2 points);
  - reorder up / down (index swap, focus kept, disclosure kept open);
  - rename; delete with draft demotion;
  - coordinates and stop clamps;
  - the toggle and hint;
  - a map click in add mode adds "نقطة n" with 0.5; a pin drag moves the point;
  - card spacing (16 px between, 8 px at the ends) and one column at ≤1000;
  - the preview opens with the edited route.

## Phase 5: Polish

- [X] T019 Create `test/app/features/routes/edit/route_edit_semantics_test.dart` (field names, the colour field, disabled arrows, the disclosure state, the delete buttons).
- [X] T020 Run `dart format --line-length 120`, `flutter analyze` and `flutter test`. Fix everything, and update the shell or navigation tests that assumed an empty edit body.
- [X] T021 Browser check: release screenshots of `/routes/edit` at the 4 widths, a reorder and an open disclosure; a frame probe during reorder and disclosure (SC-004); the picker wiring (the hidden input over the swatch, `input` events recolour); console errors. Record the results in [quickstart.md](quickstart.md).

## Dependencies

- Setup (T001–T003), then Foundational (T004–T010), then US1 + 4 (T011–T015), then US2 + 3 (T016–T018), then Polish.
- [P] markers: T001–T003 can run together; T004–T006 can run together; T007–T008 touch the shared views and run before T011.

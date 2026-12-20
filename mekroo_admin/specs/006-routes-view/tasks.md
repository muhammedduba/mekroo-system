---

description: "Task list for 006-routes-view"
---

# Tasks: Routes Screen

**Input**: `specs/006-routes-view/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested (Constitution VII, SC-001 to SC-005).

**Style contract**:
- mirror Mekroo;
- regions and short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets.

## Phase 1: Setup

- [X] T001 [P] Add the missing routes-screen values to `lib/app/configs/constant/app_dimensions.dart` and `app_constants.dart`, from [contracts/routes-ui.md](contracts/routes-ui.md):
  - the column widths: 220 / 286 / 180 / 250 / 170, the fr minimums 280 / 240, the strip card 180;
  - the frame minimums 670 / 720 and the summary caps 750 / 800;
  - the phone 380 × 800, the phone map 330, 90% / 85%;
  - the read-point connector values.

  Add `fieldRequired` to `lib/app/configs/constant/app_strings.dart` and `lib/app/configs/i18n/translations/ar_sa_translations.dart`.
- [X] T002 [P] Extend `lib/app/configs/layouts/app_equal_height_row_layout.dart` with `AppGridTrack.fixed` / `.fr(min:)` tracks and `minHeight`. Move the dashboard (`dashboard_page.dart`, `dashboard_stats_view.dart`) to `tracks`. Extend `test/app/configs/layouts/app_equal_height_row_layout_test.dart` with fixed + fr, the fr minimum, and `minHeight`.
- [X] T003 [P] Create `lib/app/configs/layouts/app_fill_column_layout.dart` (body + optional footer: bounded → the body fills, unbounded → the body is natural) and `test/app/configs/layouts/app_fill_column_layout_test.dart`.
- [X] T004 [P] Create `lib/app/configs/utils/show_app_dialog.dart` (the shared transition, a `barrierDismissible` option, Esc), and refactor `show_alert_dialog.dart` onto it. The existing dialog tests must stay green.
- [X] T005 [P] Create `lib/app/core/services/map/app_map_camera_service.dart` (`cameraOf`, `remember`, and a worker that forgets outside routes and edit). Register it in `app_bindings_services.dart`. Test it in `test/app/core/services/app_map_camera_service_test.dart`.

## Phase 2: Foundational

- [X] T006 Create `lib/app/features/routes/list/design/controller/{routes_event,routes_state,routes_controller}.dart` per [data-model.md](data-model.md), and register `RoutesController` (lazyPut, fenix).
- [X] T007 Write `test/app/features/routes/list/routes_controller_test.dart`. It checks:
  - the state derivation (demo, after a city change, after a search, with the selection filtered out);
  - each event reaching the workspace;
  - the camera memory per city.
- [X] T008 [P] Create the shared views in `lib/app/features/routes/shared/design/views/`:
  - `route_bus_view.dart`;
  - `route_map_scene.dart`;
  - `route_map_area_view.dart`, which holds:
    - the map in an `AppFillColumnLayout`, with the D4 height at ≤650 and the camera memory;
    - the bottom bar, with time and km hidden at ≤1200;
  - `route_preview_view.dart`, which holds the phone frame, the map preview and the sheet, plus `showRoutePreview`.
- [X] T009 Replace `lib/app/features/routes/list/design/page/routes_page.dart` with a `GetView` + `AutoRouteWrapper` scope, a column of the toolbar and the editor frame.

## Phase 3: User Story 1 + 5 - Browse at every width (P1) 🎯 MVP

- [X] T010 [US1] Create `routes_toolbar_view.dart` (city select, chip, search, new route) with the per-width layout.
- [X] T011 [US1] Create `route_card_view.dart` (the two variants, the animated selected state, D5 hover, semantics) and `route_list_view.dart` (heading, cards with stagger, empty state, footer; the strip at ≤650).
- [X] T012 [US1] Compose the `.editor` frame in `routes_page.dart`:
  - above 1000: 3 tracks;
  - ≤1000: 2 tracks, then the summary;
  - ≤650: a column.

  It has the border, radius, clip and frame minimum.
- [X] T013 [US1] Create `test/app/features/routes/list/routes_layout_test.dart` (the contract matrix at the 4 widths, plus 360 with no overflow).

## Phase 4: User Story 2 - Summary and bottom bar (P1)

- [X] T014 [US2] Create `route_summary_view.dart`. It holds:
  - the heading and chip, the title, the grid, the edit button;
  - the points heading and the hint;
  - the reversed points with numbers, roles and dashed connectors;
  - the empty states;
  - the 750 / 800 cap with scroll (none at ≤1000);
  - the cross-fade on a selection change.
- [X] T015 [US2] Create `test/app/features/routes/list/routes_flow_test.dart`. It checks:
  - select, city, search, edit (`/routes/edit`, add mode off);
  - the summary order and roles (7 points, 1 point, no points, no route);
  - the bottom bar values;
  - the map scene following the selection and the city.

## Phase 5: User Story 3 + 4 - Dialogs (P1 / P2)

- [X] T016 [US3] Create `new_route_dialog_view.dart`: the fields (autofocus, max lengths, the code left to right), the D2 required bubble, Enter submit, the X / Esc close, the backdrop that doesn't close it; it returns `(name, code)`. Wire it to "مسار جديد", which dispatches `routeCreated`.
- [X] T017 [US4] Wire "معاينة" to `showRoutePreview`, with backdrop, X and Esc closing it and a click inside not closing it.
- [X] T018 [US3] Create `test/app/features/routes/list/routes_dialogs_test.dart`. It checks:
  - the modal's size, padding at ≤650, the required bubble, max length, a whitespace name, Enter → created (selected, search cleared, adding on, `/routes/edit`, dirty);
  - the preview's frame size, sheet order and tags (one-point case), and closing rules.

## Phase 6: Polish

- [X] T019 Create `test/app/features/routes/list/routes_semantics_test.dart` (the select label, the card texts and selected state, dialog semantics).
- [X] T020 Run `flutter analyze` and `flutter test`. Fix everything, and update the shell or navigation tests that assumed an empty routes body.
- [X] T021 Browser check: release screenshots of `/routes` at the 4 widths, with the modal and preview open; check for console errors. Record the results in [quickstart.md](quickstart.md).

## Dependencies

- Setup (T001–T005), then Foundational (T006–T009), then US1 + 5 (T010–T013), then US2 (T014–T015), then the dialogs (T016–T018), then Polish.
- [P] markers: T001–T005 can run together, and T008 can run with T006–T007.

# Implementation Plan: Routes Screen

**Branch**: `006-routes-view` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/006-routes-view/spec.md`

## Summary

This phase fills `/routes` with the `tab === 'routes'` part of `page.tsx`:
- the toolbar: city select, count, search, "مسار جديد";
- the three-pane `.editor.view-screen`: route list, map area with its bottom bar, summary;
- the new-route modal;
- the phone preview.

`RoutesController` (Mekroo pattern) derives its state from the phase 002 workspace and sends the
existing workspace events, so no rule is re-implemented (R2).

New shared pieces:
- the equal-height row gains fixed or `fr` tracks and a minimum height (R3);
- an `AppFillColumnLayout` lets the map fill its pane (R4);
- `showAppDialog` shares the confirm dialog's transition (R7);
- `AppMapCameraService` keeps the map view between the routes screen and the editor (R6);
- the map area, bottom bar, bus box and preview are shared views in `features/routes/shared` for
  phase 007 (R1).

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: get, auto_route, flutter_map (via `AppMapLayout`), lucide_icons_flutter,
flutter_animate, equatable. No new package.

**Storage**: none.

**Testing**: flutter_test:
- **Controller**: tests on the real workspace.
- **Widgets**: tests through the shell at the 4 widths and 360.
- **Browser**: a check of the release build.

**Target Platform**: web.

**Project Type**: single Flutter web app.

**Performance Goals**:
- 60 fps for the list stagger, the selection, the summary cross-fade and the dialogs;
- the map keeps its tiles across rebuilds.

**Constraints**:
- `globals.css` values, with the cascade respected (`.editor.view-screen` at ≥1550);
- no literals in widgets;
- the workspace stays the only rule holder.

**Scale/Scope**:
- 1 sub-feature `routes/list` (controller, event, state, page, 5 views);
- 1 sub-feature `routes/shared` (4 views);
- 2 layouts (1 extended);
- 1 dialog helper;
- 1 service;
- 1 new text key.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | Every value comes from the routes selectors ([contracts/routes-ui.md](contracts/routes-ui.md)), the breakpoints cascade like the CSS, and the ≥1550 specificity case is respected. Texts and icons come from `page.tsx`. | PASS |
| II. Logic Parity | City change, search (`includes`), selection (ignoring the search), creation (trimmed name, draft, 20 km/h, add mode, editor), the reversed roles, and the shared minutes and km formulas. | PASS |
| III. Mekroo Architecture & Style | `features/routes/{list,shared}/design/...`, a `GetView` + `AutoRouteWrapper` page, a controller with the regions, sealed events, an Equatable state, DI in `AppBindingsServices`, and constants and keys for every value. | PASS |
| IV. Motion | List stagger, animated selection, summary cross-fade, dialog fade and scale with blur. Durations come from `AppConstants`, with reduced motion respected. | PASS |
| V. Web-Native Feel | Pointer cursors, hover, focus rings, Enter / Space on cards, Esc on dialogs, focus trap and return, Enter submitting the form. | PASS |
| VI. Arabic RTL First | RTL panes (the list on the right), left-to-right code fields and phone top bar as in the CSS, all texts as keys. | PASS |
| VII. Testing | Controller tests, widget tests at the 4 widths (+360), flow and semantics tests, `flutter analyze` clean. | PASS |

Deviations D1–D5 are recorded in the spec.

**Post-design re-check**: PASS.
- The shared changes are additive or behavior-preserving: the dashboard keeps its widths on
  `tracks`, and `showAlertDialog` keeps its behavior on `showAppDialog`.

## Project Structure

### Documentation (this feature)

```text
specs/006-routes-view/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/routes-ui.md
├── checklists/{requirements,routes}.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/app/
├── configs/
│   ├── constant/{app_constants,app_dimensions,app_strings}.dart   # + values, fieldRequired
│   ├── i18n/translations/ar_sa_translations.dart                  # + fieldRequired
│   ├── layouts/
│   │   ├── app_equal_height_row_layout.dart                       # + AppGridTrack tracks, minHeight
│   │   └── app_fill_column_layout.dart                            # NEW body fills above the footer
│   └── utils/
│       ├── show_app_dialog.dart                                   # NEW shared dialog transition
│       └── show_alert_dialog.dart                                 # now built on showAppDialog
├── core/services/
│   ├── app_bindings_services.dart                                 # + AppMapCameraService, RoutesController
│   └── map/app_map_camera_service.dart                            # NEW
└── features/
    ├── dashboard/design/page/dashboard_page.dart                  # tracks instead of flexes
    ├── dashboard/design/page/views/dashboard_stats_view.dart      # tracks instead of flexes
    └── routes/
        ├── shared/design/views/
        │   ├── route_bus_view.dart
        │   ├── route_map_scene.dart
        │   ├── route_map_area_view.dart
        │   └── route_preview_view.dart
        └── list/design/
            ├── controller/{routes_controller,routes_event,routes_state}.dart
            └── page/
                ├── routes_page.dart
                └── views/{routes_toolbar_view,route_list_view,route_card_view,route_summary_view,new_route_dialog_view}.dart

test/app/
├── configs/layouts/app_fill_column_layout_test.dart
├── configs/layouts/app_equal_height_row_layout_test.dart          # + tracks, min
├── core/services/app_map_camera_service_test.dart
└── features/routes/list/
    ├── routes_controller_test.dart
    ├── routes_layout_test.dart
    ├── routes_flow_test.dart
    ├── routes_dialogs_test.dart
    └── routes_semantics_test.dart
```

**Structure Decision**: a single Flutter web app, following phases 001–005. Phase 007 will add
`features/routes/edit` next to `list` and reuse `shared`.

## Complexity Tracking

No constitution violations. Nothing to justify.

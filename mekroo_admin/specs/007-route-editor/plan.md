# Implementation Plan: Route Editor

**Branch**: `007-route-editor` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/007-route-editor/spec.md`

## Summary

This phase fills `/routes/edit` with the `tab === 'edit'` part of `page.tsx`:
- the toolbar: the back button and the draft indicator;
- the two-pane `.editor.edit-screen`: the editable map area (shared with phase 006) and the
  details form with the bottom-up points.

`RouteEditController` (Mekroo pattern) derives its state from the phase 002 workspace and sends the
existing workspace events, so no editing rule is re-implemented (R2).

New shared pieces:
- the routes toolbar row, the `.editor` frame and the `.details` pane move to
  `features/routes/shared` and serve both screens (R3);
- the map area gains the editor heights (R4);
- `AppColorFieldLayout` draws the colour input, and `AppBrowserService.pickColor` opens the
  browser's own picker (R5);
- `AppDisclosureLayout` is the animated `<details>` / `<summary>` (R6);
- `AppAnimatedListLayout` animates keyed children: slide on reorder, grow in, shrink out (R7).

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: get, auto_route, flutter_map (via `AppMapLayout`), lucide_icons_flutter,
equatable, package:web (colour picker). No new package.

**Storage**: none.

**Testing**: flutter_test:
- **Controller**: tests on the real workspace with the fake browser service.
- **Layouts**: unit widget tests of the colour field, the disclosure and the animated list.
- **Widgets**: tests through the shell at the 4 widths and 360.
- **Browser**: a check of the release build, including the picker wiring.

**Target Platform**: web.

**Project Type**: single Flutter web app.

**Performance Goals**:
- 60 fps for reorder, add, remove and disclosure animations;
- typing in a point field rebuilds only what changed (the map keeps its tiles).

**Constraints**:
- `globals.css` values, with the cascade respected (`.editor.edit-screen` at ≥1550,
  `.edit-screen .details` 850, `.points.bottom-up` single column);
- no literals in widgets;
- the workspace stays the only rule holder.

**Scale/Scope**:
- 1 sub-feature `routes/edit` (controller, event, state, page, 4 views);
- `routes/shared`: 3 views extracted from phase 006, 1 view extended;
- 3 new configs widgets (colour field, disclosure, animated list);
- 1 service method;
- 1 colour, a few dimensions and constants.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | Every value comes from the edit selectors ([contracts/editor-ui.md](contracts/editor-ui.md)); the cascade cases (≥1550 columns and cap, single-column points, non-collapsing point margins) are respected. Texts and icons come from `page.tsx`. | PASS |
| II. Logic Parity | Field changes, the activation guard and toast, the speed / coordinate / stop clamps, the confirmed delete, point add ("نقطة n", 0.5), move, rename, delete with draft demotion, reorder (up = +1, disabled ends), all through the tested workspace. | PASS |
| III. Mekroo Architecture & Style | `features/routes/edit/design/...`, a `GetView` + `AutoRouteWrapper` page, a controller with the regions, sealed events, an Equatable state, DI in `AppBindingsServices`, constants and keys for every value. | PASS |
| IV. Motion | Reorder slide, add / remove size-fade, disclosure expand with a turning marker; durations from `AppConstants`; reduced motion respected. | PASS |
| V. Web-Native Feel | Pointer and not-allowed cursors, hover, focus rings, Enter / Space on every control, the browser's own colour picker, keyboard focus kept on reorder. | PASS |
| VI. Arabic RTL First | RTL panes (the map on the right), the bottom-up list, the left-to-right code field, all texts as keys. | PASS |
| VII. Testing | Controller tests, layout unit tests, widget tests at the 4 widths (+360), flow and semantics tests, `flutter analyze` clean. | PASS |

Deviations D1–D3 are recorded in the spec.

**Post-design re-check**: PASS.
- The phase 006 extraction is behavior-preserving: the routes screen tests stay green unchanged.

## Project Structure

### Documentation (this feature)

```text
specs/007-route-editor/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/editor-ui.md
├── checklists/{requirements,editor}.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/app/
├── configs/
│   ├── constant/{app_constants,app_dimensions}.dart                 # + editor values
│   ├── theme/app_colors.dart                                        # + colorSwatchBorder
│   ├── animations/app_animated_list_layout.dart                     # NEW keyed enter / exit / move
│   └── layouts/
│       ├── app_color_field_layout.dart                              # NEW Chrome colour input
│       ├── app_disclosure_layout.dart                               # NEW <details> / <summary>
│       └── app_icon_button_layout.dart                              # + padding, disabled
├── core/services/
│   ├── app_bindings_services.dart                                   # + RouteEditController
│   └── browser/app_browser_service{,_stub,_web}.dart                # + pickColor
└── features/routes/
    ├── shared/design/views/
    │   ├── route_toolbar_frame_view.dart                            # NEW (from the 006 toolbar)
    │   ├── route_editor_frame_view.dart                             # NEW (from the 006 page)
    │   ├── route_details_pane_view.dart                             # NEW (from the 006 summary)
    │   └── route_map_area_view.dart                                 # + editor heights
    ├── list/design/page/{routes_page.dart,views/routes_toolbar_view.dart,views/route_summary_view.dart}  # use the shared pieces
    └── edit/design/
        ├── controller/{route_edit_controller,route_edit_event,route_edit_state}.dart
        └── page/
            ├── route_edit_page.dart
            └── views/{route_edit_toolbar_view,route_details_form_view,route_points_view,route_point_card_view}.dart

test/
├── helpers/fake_browser_service.dart                                # + pickColor recording
└── app/
    ├── configs/animations/app_animated_list_layout_test.dart
    ├── configs/layouts/{app_color_field_layout_test,app_disclosure_layout_test}.dart
    └── features/routes/edit/
        ├── route_edit_controller_test.dart
        ├── route_edit_layout_test.dart
        ├── route_edit_form_test.dart
        ├── route_edit_points_test.dart
        └── route_edit_semantics_test.dart
```

**Structure Decision**: a single Flutter web app, following phases 001–006. The editor lives in
`features/routes/edit` next to `list` and reuses `shared`.

## Complexity Tracking

No constitution violations. Nothing to justify.

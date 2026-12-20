# Implementation Plan: Dashboard

**Branch**: `004-dashboard` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/004-dashboard/spec.md`

## Summary

This phase fills the "الرئيسية" screen (`/`) with the dashboard of `page.tsx`:
- **Stat cards**: four of them.
- **NetworkCharts**: the routes-per-city bars, the readiness donut, the top-6 durations, and the
  network overview with its button.
- **Dashboard note**.

Every number comes from a pure `NetworkStatsModel` built from the workspace data, unsaved edits
included (R1–R3). A `DashboardController` (Mekroo controller / event / state) recomputes it when
the data object changes, and sends the button press to the workspace as a routes tab selection
(R4). The phase 003 shell then pushes `/routes`.

The layout follows the CSS grid with equal-height rows, through a new two-pass
`AppEqualHeightRowLayout` (R5). The bars and donut are plain widgets and one painter (R6, R7).

Motion (deviation D1) is built from shared pieces that respect reduced motion (R8):
- `AppAnimatedValue` and `AppCountUpText` for count-up, growth and sweep;
- `AppFadeSlideIn` for the card and panel stagger.

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: get, auto_route 11, flutter_animate (`AppFadeSlideIn`),
lucide_icons_flutter, equatable. No new package.

**Storage**: none (derived values only).

**Testing**: flutter_test:
- **Unit**: stats model tests.
- **Controller**: tests on the real workspace with the fake repository.
- **Widgets**: tests at 650/1000/1200/1550 (and 360), covering layout, semantics and motion.
- **Navigation**: the button, through the shell harness.
- **Browser**: a headless Chrome check of the release build.

**Target Platform**: web (VM-compilable for tests).

**Project Type**: single Flutter web app.

**Performance Goals**:
- the entrance is exact within 1 s at 60 fps;
- the stats are recomputed only on a data change: O(points) Haversine, which is trivial for the
  demo data and about 2 M points at the absolute limits.

**Constraints**:
- `globals.css` values;
- no literals in widgets;
- the semantics always expose the final values;
- no new dependency.

**Scale/Scope**:
- 1 feature: `dashboard` (model, controller, event, state, page, 6 views);
- 1 layout;
- 2 animation helpers;
- 1 color extension;
- constants.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | Every value comes from the `.stats`, `.dashboard-grid`, `.chart-*`, `.bar-*`, `.donut*`, `.overview-metric`, `.empty` and `.dashboard-note` rules, as listed in [contracts/dashboard-ui.md](contracts/dashboard-ui.md). Texts come from the existing keys and icons from `page.tsx`. The breakpoints cascade like the CSS. | PASS |
| II. Logic Parity | The formulas are the `NetworkCharts` ones, reusing the 002 `distanceKm`/`minutes`. The durations are stably sorted (R2), the rounding matches (R3), and the stats include unsaved edits. | PASS |
| III. Mekroo Architecture & Style | Uses `features/dashboard/{data/models,design/{controller,page/views}}`. The page is a `GetView` + `AutoRouteWrapper` with `AppControllerScopeLayout`. The controller follows the regions with a single `on()` and `_xxxEvent` handlers. The events are sealed and the state is Equatable. The controller is registered in `AppBindingsServices` (`lazyPut`, `fenix`). There are no literals. | PASS |
| IV. Motion | Staggered entrance, count-up, growing bars and the donut sweep, animated on data change. Durations come from `AppConstants` through `context.motion`/`context.fade`; with reduced motion, values are final at once. | PASS |
| V. Web-Native Feel | The button has the pointer cursor, hover and focus ring, and pushes a history entry through the shell. The bar list scrolls inside the panel with scroll chaining. Duration names show a tooltip (`title`). | PASS |
| VI. Arabic RTL First | Uses the existing `AppStrings` keys. The first grid column is on the right and bars grow from the right. Physical gradient directions are kept where the CSS is physical (`90deg`). | PASS |
| VII. Testing | Stats unit tests, controller tests, widget tests at the four widths, semantics and motion tests, and `flutter analyze` clean. | PASS |

Deviation D1 (motion) is recorded in the spec.

**Post-design re-check**: PASS.
- The only shared-code changes are additive: an optional `offset` on `AppFadeSlideIn`, a new
  layout, new animation helpers and a color extension.
- The button reuses the workspace → URL path of phase 003, so no second navigation path exists.

## Project Structure

### Documentation (this feature)

```text
specs/004-dashboard/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── dashboard-ui.md
└── tasks.md            # /speckit-tasks
```

### Source Code (repository root)

```text
lib/app/
├── configs/
│   ├── animations/
│   │   ├── app_animated_value.dart                 # NEW (R8): tween 0 → value, old → new
│   │   ├── app_count_up_text.dart                  # NEW (R8): formatted count-up, final text in semantics
│   │   └── app_fade_slide_in.dart                  # + optional offset
│   ├── constant/
│   │   ├── app_constants.dart                      # + valueAnimationDuration, panelSlideOffset, durationsLimit, chart flex weights, tooltipWaitDuration
│   │   └── app_dimensions.dart                     # + missing dashboard values
│   ├── extensions/
│   │   └── app_color_extension.dart                # + String.hexColor (`#rrggbb`)
│   └── layouts/
│       └── app_equal_height_row_layout.dart        # NEW (R5)
├── core/services/app_bindings_services.dart        # + DashboardController
└── features/dashboard/
    ├── data/models/
    │   ├── network_stats_model.dart                # NEW (R1–R3) + CityRouteCount, RouteDuration
    └── design/
        ├── controller/{dashboard_controller,dashboard_event,dashboard_state}.dart
        └── page/
            ├── dashboard_page.dart                 # placeholder → GetView + AutoRouteWrapper
            └── views/
                ├── dashboard_stats_view.dart       # 4 cards
                ├── dashboard_chart_panel_view.dart # panel frame + heading + caption + empty
                ├── dashboard_bar_chart_view.dart   # bar list (cities & durations)
                ├── dashboard_readiness_view.dart   # donut + legend
                ├── dashboard_overview_view.dart    # 3 metrics + button
                └── dashboard_note_view.dart

test/app/
├── features/dashboard/
│   ├── network_stats_model_test.dart
│   ├── dashboard_controller_test.dart
│   ├── dashboard_layout_test.dart                  # 4 widths + 360, overflow cases
│   ├── dashboard_semantics_test.dart
│   ├── dashboard_motion_test.dart
│   └── dashboard_navigation_test.dart
└── configs/
    ├── layouts/app_equal_height_row_layout_test.dart
    └── animations/app_count_up_text_test.dart
```

**Structure Decision**: a single Flutter web app, following the 001–003 layout. The dashboard is a
regular Mekroo feature. Its derived model sits under `data/models` like the 002 network models.
Generic pieces (the equal-height row, value animation, count-up text, hex color) go to `configs`
so later screens can reuse them: the route summary and the settings numbers.

## Complexity Tracking

No constitution violations. Nothing to justify.

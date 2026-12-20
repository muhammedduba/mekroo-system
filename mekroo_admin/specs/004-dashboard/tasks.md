---

description: "Task list for 004-dashboard"
---

# Tasks: Dashboard

**Input**: `specs/004-dashboard/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested. Constitution VII requires unit, controller and widget tests at
650/1000/1200/1550, and the spec defines SC-001 to SC-007.

**Order**:
1. Setup and Foundational: constants, the stats model, the controller, the page, and the shared
   layout and animation pieces.
2. The four stories, which then fill the screen:
   - US1: the stat cards;
   - US2: the charts and the note;
   - US3: the routes button;
   - US4: the motion.

**Style contract**:
- mirror Mekroo: `//region`, `/// *** region … *** ///`, short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets (AppColors, AppDimensions, AppConstants, AppStrings).

## Phase 1: Setup

- [X] T001 [P] Add to `lib/app/configs/constant/app_constants.dart`:
  - `valueAnimationDuration = 800`;
  - `panelSlideOffset = 0.06`;
  - `durationsLimit = 6` (`slice(0, 6)`);
  - `chartPrimaryFlex = 13` and `chartSecondaryFlex = 10` (1.3fr / 1fr);
  - `statsColumns = 4` and `statsColumnsMobile = 2`;
  - `percentScale = 100`;
  - `tooltipWaitDuration = duration400`.

  Add every missing value of [contracts/dashboard-ui.md](contracts/dashboard-ui.md) to `lib/app/configs/constant/app_dimensions.dart`, each with a `// .selector` comment, for example:
  - `gap28` (heading margin);
  - `height310` (already present: reuse);
  - `width80` / `width100` / `width28` / `width30` (name and value columns);
  - the ≤1000 donut gap `gap45` (present);
  - `fontSize09`…`fontSize28` (present).
- [X] T002 [P] Add `extension AppHexColorExtension on String { Color get hexColor }` to `lib/app/configs/extensions/app_color_extension.dart`, parsing `#rrggbb` to an opaque color. Add a unit test in `test/app/configs/extensions/app_color_extension_test.dart`.

## Phase 2: Foundational (blocks every story)

- [X] T003 Write `test/app/features/dashboard/network_stats_model_test.dart` first (R1–R3, [data-model.md](data-model.md)). It covers:
  - the demo network: 2 / 2 / 11 / 0, 0%, `cityCounts` [2, 0], `maxCityCount` 2, `durations` both routes sorted by minutes, `totalKmText` and `averagePointsText` "5.5" computed from the same data;
  - no routes: percent 0, average text "0", `hasRoutes` false, `maxMinutes` 1;
  - no cities: empty `cityCounts`, `maxCityCount` 1;
  - routes under 2 points (distance 0, minutes = ceil(Σ stop), counted in `needPointsCount`);
  - 8 routes: only 6, longest first;
  - ties in data order;
  - a decimal average (e.g. 7 points / 3 routes = "2.3");
  - percent rounding (1 of 8 active = 13);
  - fractions.
- [X] T004 Create `lib/app/features/dashboard/data/models/network_stats_model.dart` with `NetworkStatsModel.fromNetwork`, `CityRouteCount` and `RouteDuration`, all Equatable, per [data-model.md](data-model.md):
  - stable top-6 ordering by `(minutes desc, index asc)`;
  - `hasRoutes`, `totalKmText`, `averagePointsDecimals`, `averagePointsText`;
  - `fraction` getters.

  T003 must pass.
- [X] T005 [P] Create `lib/app/features/dashboard/design/controller/dashboard_event.dart`, with sealed `DashboardEvent`, `started()` and `routesPressed()`. Create `dashboard_state.dart` (`stats`, `defaultObj()`, `copyWith`).
- [X] T006 Create `lib/app/features/dashboard/design/controller/dashboard_controller.dart`:
  - `DashboardController(this._workspace)` with the Mekroo regions;
  - `onInit` dispatches `started`;
  - `_startedEvent` computes the stats and registers `ever(_workspace.state, …)`, which recomputes only when `!identical(data, _lastData)`;
  - `_routesPressedEvent` dispatches `WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes)`;
  - `onClose` disposes the worker.

  Register it in `lib/app/core/services/app_bindings_services.dart` with `Get.lazyPut(..., fenix: true)`.
- [X] T007 Write `test/app/features/dashboard/dashboard_controller_test.dart`. It runs on the real `WorkspaceController` with `NetworkFakeRepository` and covers:
  - the initial stats;
  - a point edit recomputes the stats (unsaved edits counted);
  - a toast or a tab change does not create a new state;
  - `routesPressed` sets the tab to routes;
  - the worker is disposed on close.
- [X] T008 [P] Create `lib/app/configs/layouts/app_equal_height_row_layout.dart` (R5). It is a `MultiChildRenderObjectWidget` with:
  - `flexes` and `gap`;
  - two-pass layout: width per flex and the tallest child sets the row height;
  - positions honoring `Directionality` (first child at the start).

  Add `test/app/configs/layouts/app_equal_height_row_layout_test.dart`, covering:
  - widths in a 13:10 ratio with the gap;
  - equal heights equal to the tallest child;
  - RTL order;
  - a child holding a `SingleChildScrollView` does not throw.
- [X] T009 [P] Create `lib/app/configs/animations/app_animated_value.dart` (R8). It is a `TweenAnimationBuilder<double>` from 0 to `value`, with:
  - `context.motion(AppConstants.valueAnimationDuration)`;
  - `Curves.easeOutCubic`;
  - a builder `(context, value)`.

  Create `lib/app/configs/animations/app_count_up_text.dart`:
  - it takes `value`, `decimals` and `style`;
  - it shows the animated text;
  - its semantics label is the final text, with the animated text excluded.

  Add the optional `offset` to `lib/app/configs/animations/app_fade_slide_in.dart` (default `AppConstants.fadeSlideOffset`). Add `test/app/configs/animations/app_count_up_text_test.dart`, covering:
  - mid values;
  - exact end;
  - old → new on value change;
  - reduced motion exact on the first frame;
  - semantics showing the final text.
- [X] T010 Replace `lib/app/features/dashboard/design/page/dashboard_page.dart` with:
  - `@RoutePage() class DashboardPage extends GetView<DashboardController> implements AutoRouteWrapper`;
  - `wrappedRoute` returning `AppControllerScopeLayout<DashboardController>`;
  - `build` returning a `Column` (stretch): stats, then the charts grid, then the note. The views come in later tasks; use empty `SizedBox.shrink()` slots for now.

  Regenerate the routes if needed (`dart run build_runner build --delete-conflicting-outputs`).

**Checkpoint**: `flutter analyze` is clean, the stats and controller tests pass, and `/` boots with an empty dashboard body.

## Phase 3: User Story 1 - Stat cards (P1) 🎯 MVP

**Goal**: the four cards with parity at every width, numbers including unsaved edits.

**Independent Test**: `dashboard_layout_test` stats group at 650/1000/1200/1550.

- [X] T011 [US1] Create `lib/app/features/dashboard/design/page/views/dashboard_stats_view.dart` (contract "Stats"). It has:
  - an `Obx` on `controller.state`;
  - 4 cards in `AppEqualHeightRowLayout` rows: one row of 4, or two rows of 2 at ≤650, with gaps 16 / 10;
  - a private `_StatCard`:
    - tinted 43 × 43 icon square, 21 px icon;
    - label;
    - an `AppCountUpText` number, with the caption beside it (10 gap), hidden at ≤1200;
    - padding 20 / 14, gap 14 / 9, border, radius 12, vertically centered;
  - 25 below.

  Put it in the page.
- [X] T012 [US1] Add the stats group to `test/app/features/dashboard/dashboard_layout_test.dart`, using `pumpShellAt('/')`. At each width it checks:
  - card count, order (right to left) and texts;
  - number values;
  - column count and widths;
  - padding;
  - caption visibility;
  - label and number font sizes.

  It also checks that:
  - an unsaved point edit changes "نقاط المسارات";
  - numbers use Western digits (FR-019).

## Phase 4: User Story 2 - Charts and note (P1)

**Goal**: the four panels in the 1.3fr / 1fr grid, with parity, empty states, captions, semantics and the note.

**Independent Test**: the charts groups of `dashboard_layout_test` and `dashboard_semantics_test`.

- [X] T013 [P] [US2] Create `lib/app/features/dashboard/design/page/views/dashboard_chart_panel_view.dart`. It holds the `DashboardChartPanelView` frame:
  - white, border, radius 13, padding 24 / 20, min height 310;
  - heading with title (`Semantics(header)`), subtitle and icon, 28 below;
  - `children` slot.

  Also `DashboardChartCaptionView` (`.chart-caption`) and `DashboardEmptyView` (`.empty` with its 11 bottom margin).
- [X] T014 [P] [US2] Create `lib/app/features/dashboard/design/page/views/dashboard_bar_chart_view.dart`. It takes a list of rows, each with:
  - name and optional code;
  - `fraction` and `value`;
  - an optional fill color, or the gradient;
  - `nameWidth` / `valueWidth`.

  It also takes the aria label. It renders:
  - the list: min 160 / 130, max 400, scrolling inside, padding 10, gap 25;
  - the rows:
    - name: wraps, ellipsis on a long word, tooltip for durations, code line;
    - track 17 with an `AppAnimatedValue` fill from the start side, with the physical left → right gradient;
    - value in an `OverflowBox` aligned left, overflowing left (R9);
  - `Semantics(image, label, excludeSemantics)`.
- [X] T015 [P] [US2] Create `lib/app/features/dashboard/design/page/views/dashboard_readiness_view.dart` (R7). It has:
  - a `_DonutPainter` (track circle and sector from −90° clockwise);
  - the disc 170/145 and center 128/109, with the count-up percent, "%" and the label;
  - `Semantics(image, donutAria)`;
  - the legend (min 110 / 90, gap 20, square, label, bold count at the end);
  - the wrap gap 35 / 15 / 45;
  - the empty message when there are no routes.
- [X] T016 [P] [US2] Create `lib/app/features/dashboard/design/page/views/dashboard_overview_view.dart`. It has:
  - 3 metric rows: label, then count-up value + space + unit, with the bottom border;
  - the full-width primary `AppButtonLayout` (`openRoutes`, trailing `chevronLeft` 16), 22 above, dispatching `routesPressed`.

  Also `lib/app/features/dashboard/design/page/views/dashboard_note_view.dart` (live dot + note).
- [X] T017 [US2] Compose the charts grid in `dashboard_page.dart`. Build each panel:
  - cities: rows from `cityCounts`, gradient fill, caption with the count;
  - readiness;
  - durations: rows from `durations`, route `hexColor`, the code, the empty message, the caption;
  - overview.

  Layout:
  - above 1000: two `AppEqualHeightRowLayout` rows (flex 13 / 10, gap 20) with 20 between them;
  - at ≤1000: a column with 20 gaps;
  - then the note.
- [X] T018 [US2] Add the charts groups to `test/app/features/dashboard/dashboard_layout_test.dart`. At 650/1000/1200/1550 they check:
  - the column split (13:10) or single column;
  - equal row heights;
  - panel paddings and min height;
  - donut / center sizes and the wrap gap;
  - legend width;
  - bar fractions (Aleppo full, Damascus 0);
  - the row column widths;
  - the empty messages with a no-routes network;
  - the caption texts;
  - the note.

  Overflow cases:
  - 360 px;
  - 100-character names;
  - 200 cities (the list scrolls, capped at 400);
  - a 5-digit duration;
  - 8 routes showing 6.
- [X] T019 [P] [US2] Create `test/app/features/dashboard/dashboard_semantics_test.dart`, checking:
  - the exact aria strings for the cities bars, donut and durations, joined by "، ";
  - the parts inside are excluded;
  - the legend and captions are readable;
  - the panel titles are headers.

## Phase 5: User Story 3 - Open the routes screen (P2)

**Goal**: the button opens `/routes` like the sidebar.

**Independent Test**: `dashboard_navigation_test`.

- [X] T020 [US3] Create `test/app/features/dashboard/dashboard_navigation_test.dart`, using the shell harness. It checks:
  - a tap opens `/routes`, with the "المسارات" nav item selected;
  - back returns to `/`;
  - keyboard: Tab focuses the button, which shows the focus ring, and Enter activates it;
  - hover gives the pointer cursor.

## Phase 6: User Story 4 - Motion (P2)

**Goal**: the staggered entrance, count-up, growth and sweep; old → new on data change; reduced motion.

**Independent Test**: `dashboard_motion_test`.

- [X] T021 [US4] Wrap the cards (index 0–3), the panels (4–7, `panelSlideOffset`) and the note (8) in `AppFadeSlideIn` in `dashboard_stats_view.dart` and `dashboard_page.dart`. Confirm that the bars and donut use `AppAnimatedValue`.
- [X] T022 [US4] Create `test/app/features/dashboard/dashboard_motion_test.dart`. At mid-entrance (e.g. 300 ms) it checks:
  - a card number is between 0 and final;
  - the Aleppo bar fraction is between 0 and 1;
  - the donut painter share is between 0 and its value.

  After 1 s, everything is exact. It also checks:
  - **reduced motion**: exact on the first frame;
  - **data change** (the fake repository loads a different network with latency): values move old → new, and the `AppFadeSlideIn` opacity stays at 1, so there is no re-entrance;
  - **leaving mid-entrance**: no pending timers or exceptions.

## Phase 7: Polish & Cross-Cutting

- [X] T023 Run `flutter analyze` and `flutter test`, and fix everything (style contract, no literals).
- [X] T024 Build release. Run `validate_web.mjs` on `/` at 650/1000/1200/1550 and a frame-time probe during the entrance. Check for no console errors and no external requests. Record the results in [quickstart.md](quickstart.md).
- [X] T025 Update the existing tests affected by the filled dashboard (shell layout and fade tests that assumed an empty body), and update `specs/004-dashboard/quickstart.md` with the validation log.

## Dependencies

- Setup (T001–T002), then Foundational (T003–T010), then US1 (T011–T012), then US2 (T013–T019).
- US3 (T020) needs T016–T017. US4 (T021–T022) needs US1 and US2.
- Polish comes last.

Parallel work:
- [P] T001 and T002;
- T005, T008 and T009 alongside T003–T004;
- T013, T014, T015 and T016 (different files);
- T019 alongside T018.

## Implementation Strategy

- **MVP**: Foundational and US1 (numbers on screen).
- **Then**: US2 completes parity, US3 adds the only action, and US4 adds the motion.
- Validate at each checkpoint with the four-width tests.

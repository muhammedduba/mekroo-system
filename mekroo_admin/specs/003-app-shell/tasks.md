---

description: "Task list for 003-app-shell"
---

# Tasks: App Shell

**Input**: `specs/003-app-shell/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested. Constitution VII requires widget tests at 650/1000/1200/1550, and the
spec defines SC-001 to SC-007.

**Order**:
1. Setup and Foundational: the route tree, the shell controller and the empty shell page.
2. The four stories, which then fill the frame:
   - US1: the frame layout;
   - US2: addresses and transitions;
   - US3: save, export and the pill;
   - US4: banners, links, the leave warning and the toast.

**Style contract**:
- mirror Mekroo: `//region`, `/// *** region … *** ///`, short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets (AppColors, AppDimensions, AppConstants, AppStrings).

## Phase 1: Setup

- [X] T001 [P] Add the motion constants to `lib/app/configs/constant/app_constants.dart`:
  - `screenTransitionDuration = duration300`;
  - `sidebarDuration = duration250`;
  - `bannerDuration = duration250`;
  - `saveStateDuration = duration200`;
  - `fadeThroughSplit = 0.35`;
  - `fadeThroughStartScale = 0.98`.

  Then add any frame value missing from `lib/app/configs/constant/app_dimensions.dart`, taken from [contracts/shell-ui.md](contracts/shell-ui.md):
  - sidebar paddings 30/18, 25/12 and 24/10;
  - header heights 76/60 and paddings 32/18;
  - content paddings;
  - brand 42×48 and radius 14;
  - workspace icon 30×32;
  - avatar 34;
  - dot 6;
  - nav item paddings 15×13 and 16.

  Each value needs a `// .selector` comment, like the existing ones.
- [X] T002 [P] Extend `lib/app/configs/enums/workspace_tab_enum.dart` per [data-model.md](data-model.md):
  - `path`, `breadcrumbKey`, `titleKey`, `subtitleKey`;
  - `navTab` (edit → routes);
  - `static WorkspaceTabEnum fromPath(String)` (unknown → dashboard);
  - `static const navItems`.

  Create `lib/app/configs/enums/save_state_enum.dart` (`unsaved`, `saved`, `initial`), each value with `textKey` and `dotColor`.
- [X] T003 [P] Create `lib/app/core/services/browser/app_browser_service.dart`, an abstract class with:
  - a factory using a conditional import;
  - `set leaveWarning(bool)`;
  - `openInNewTab(String url)`;
  - `openInWindow(String path)`.

  Create `app_browser_service_web.dart` (R6):
  - a `beforeunload` listener with `preventDefault()` and `returnValue = ''`, added or removed only when the value changes;
  - `window.open(url, '_blank', 'noopener')`;
  - `window.top.location.assign(path)`.

  Create `app_browser_service_stub.dart`, a no-op that records nothing, for the VM.
- [X] T004 [P] Create `lib/app/configs/animations/app_fade_through.dart`, `AppFadeThrough({required Object switchKey, required Widget child})`, per R5:
  - an `AnimatedSwitcher` lasting `context.fade(AppConstants.screenTransitionDuration)`;
  - the outgoing child fades over `Interval(1 - split, 1)` of its reversed animation;
  - the incoming child fades in over `Interval(split, 1)` and scales from 0.98, with no scale under reduced motion;
  - layout: a top-aligned `Stack`.

## Phase 2: Foundational (routes, shell skeleton)

- [X] T005 Remove the 001 placeholder:
  - `lib/app/features/home/` (controller, event, state, page);
  - its `HomeController` binding in `lib/app/core/services/app_bindings_services.dart`;
  - any home-only test.
- [X] T006 [P] Create the five placeholder pages, each an `@RoutePage()` `StatelessWidget` returning `const SizedBox.shrink()` with a `/// Filled by phase 00N.` doc:
  - `lib/app/features/dashboard/design/page/dashboard_page.dart`;
  - `lib/app/features/routes/list/design/page/routes_page.dart`;
  - `lib/app/features/routes/edit/design/page/route_edit_page.dart`;
  - `lib/app/features/cities/design/page/cities_page.dart`;
  - `lib/app/features/settings/design/page/settings_page.dart`.
- [X] T007 Create the shell controller in `lib/app/features/shell/design/controller/`, per the data model and R2:
  - `shell_state.dart`: `routedTab`, `defaultObj`, `copyWith` with a ValueGetter.
  - `shell_event.dart`: sealed, with factories `started`, `routeChanged(tab)`, `navItemPressed(tab)`, `brandPressed`, `exportPressed`, `savePressed`, `appDesignPressed`, `signInPressed`.
  - `shell_tabs_observer.dart`: an `AutoRouterObserver` whose `didInitTabRoute` and `didChangeTabRoute` dispatch `routeChanged(WorkspaceTabEnum.values[route.index])`.
  - `shell_controller.dart`:
    - `ShellController(this._router, this._workspace, this._browser)`, with the Mekroo regions;
    - `scrollController`;
    - `tabsObserver`;
    - an `ever` worker on the workspace state for the router sync (`tab != routedTab && routedTab != null` → `_router.navigatePath(tab.path)`);
    - an `ever` worker for `leaveWarning = dirty`, written only on change;
    - a handler per event;
    - `onClose` disposes the workers and the scroll controller.
- [X] T008 Update `lib/app/routes/app_routes.dart` (`home '/'`, `routes 'routes'`, `routeEdit 'routes/edit'`, `cities 'cities'`, `settings 'settings'`, `any '*'`) and `lib/app/routes/app_pages.dart`:
  - `AutoRoute(page: ShellRoute.page, path: AppRoutes.home, initial: true, children: […])`, in the `WorkspaceTabEnum` order;
  - `RedirectRoute(path: AppRoutes.any, redirectTo: AppRoutes.home)`.

  Run `dart run build_runner build --delete-conflicting-outputs` to regenerate `app_pages.gr.dart`.
- [X] T009 Create `lib/app/features/shell/design/page/shell_page.dart`:
  - `@RoutePage()`, a `GetView<ShellController>` implementing `AutoRouteWrapper` with `AppControllerScopeLayout<ShellController>`;
  - `AutoTabsRouter.builder(routes: [the five routes], navigatorObservers: () => [controller.tabsObserver], builder: …)`;
  - a `Scaffold` with the background color and the R3 `Stack`:
    - a `FocusTraversalGroup` main area: an `AnimatedPadding` (right = sidebar width), then a `SingleChildScrollView(controller: controller.scrollController)` holding the header, then the centered content (max 1900) with the heading, the banners, `AppFadeThrough(children[activeIndex])` and the footer;
    - a `FocusTraversalGroup` sidebar, positioned on the right.

  Register `AppBrowserService` (permanent) and `ShellController` (lazyPut, fenix) in `lib/app/core/services/app_bindings_services.dart`.
- [X] T010 [P] Add the test helpers:
  - `test/helpers/fake_browser_service.dart`, which records `leaveWarning` writes, opened tabs and window paths;
  - `pumpShellAt(tester, {String path = '/', double width})` in `test/helpers/pump_app.dart`. It boots the app with the fake browser service and a zero-latency fake repository, sets the initial route through `platformDispatcher.defaultRouteName`, and settles.

**Checkpoint**: the app boots on the empty shell at `/`; analyze is clean.

## Phase 3: User Story 1 - The frame looks like the original (P1) 🎯 MVP

**Goal**: sidebar, header, heading, footer, exact at the 4 widths.

**Independent test**: `shell_layout_test.dart`.

- [X] T011 [P] [US1] Write `test/app/features/shell/shell_layout_test.dart`. At 650, 1000, 1200 and 1550 it asserts:
  - sidebar width 0 / 74 / 185 / 224, and the main offset to match;
  - header height 60 / 76 / 76 / 76;
  - brand text, workspace card, nav label, side tip, profile and dots visible only above 1000;
  - nav icons-only at 1000, and the nav semantics labels kept;
  - title font 22 at 650 and 27 elsewhere;
  - heading actions in a column at 1000 and in a row at 650;
  - the footer tagline hidden at 650;
  - no overflow or exceptions at each width, nor at a 500 px-high window (sidebar scrolls, D3);
  - keyboard Tab order at 1550 (FR-024): brand → the 4 nav items → side-tip link → export → save.
- [X] T012 [P] [US1] Create `lib/app/features/shell/design/page/views/shell_nav_item_view.dart`:
  - a pressable row (icon 20, label, dot);
  - active style: background #eaf6ee, color #258549, weight 600;
  - the dot only when `isCurrent`;
  - icons only and centered on `isTabletDown`;
  - `Semantics(button, selected, label)`.
- [X] T013 [US1] Create `lib/app/features/shell/design/page/views/shell_sidebar_view.dart`:
  - an `AnimatedContainer` that sets the width and padding per band, with a white background and the left border;
  - the brand (gradient icon rotated −4°, title and caption), the workspace card, the nav label and the 4 `ShellNavItemView`s;
  - the side tip pushed to the bottom with a `Spacer`;
  - the profile with an `AppLiveDotLayout`;
  - collapsing parts wrapped in `AppSizeFade`;
  - the short-window scroll from R4.
- [X] T014 [P] [US1] Create `lib/app/features/shell/design/page/views/shell_header_view.dart`:
  - height and padding per band, the bottom border;
  - the breadcrumb (root, ChevronLeft 14, `tab.breadcrumbKey`);
  - `header-end`, with the pill slot from T020 and the avatar.

  Create `shell_footer_view.dart`, with the two texts space-between and the tagline hidden on mobile.
- [X] T015 [US1] Create `lib/app/features/shell/design/page/views/shell_page_heading_view.dart`:
  - the eyebrow, the title (`Semantics(header: true)`, 27/22) and the subtitle, inside `AppFadeThrough` keyed by tab;
  - the actions slot from T020;
  - the layout per band from [data-model.md](data-model.md).

**Checkpoint**: T011 passes at all four widths.

## Phase 4: User Story 2 - Moving between screens like a website (P1)

**Goal**: one address per screen, two-way sync, history, fade-through.

**Independent test**: `shell_navigation_test.dart` and `shell_controller_test.dart`.

- [X] T016 [P] [US2] Write `test/app/features/shell/shell_controller_test.dart`, using a recording router stub, the fake browser and the workspace harness:
  - `routeChanged(cities)` sets `routedTab` and the workspace tab, and makes no router call;
  - `editOpened`, `routeCreated` and `cityRoutesViewed` on the workspace give exactly one `navigatePath` with the right path;
  - a same-tab change makes no call;
  - `navItemPressed(current)` dispatches nothing;
  - `brandPressed` scrolls to 0;
  - `exportPressed` and `savePressed` are forwarded;
  - `appDesignPressed` and `signInPressed` reach the browser with `AppUrls.appDesign` and `AppUrls.signIn`;
  - `leaveWarning` follows `dirty`, false → true → false.
- [X] T017 [P] [US2] Write `test/app/features/shell/shell_navigation_test.dart` through the real `AppPages`, covering [contracts/navigation.md](contracts/navigation.md) N1–N7:
  - opening `/cities` and `/routes/edit` (routes active, no dot, breadcrumb "تعديل المسار");
  - `/abc` → `/`;
  - sidebar taps update the router path;
  - router back (pop or `navigatePath`) updates the workspace tab without touching `isAdding` or the selection;
  - a same-item tap does nothing;
  - edits are kept and the workspace stays dirty;
  - the outgoing heading has disappeared within 300 ms.
- [X] T018 [US2] Wire the sidebar `onPressed` to `ShellEvent.navItemPressed(item)` and the brand to `brandPressed`. Focus stays on the pressed control; a focused widget that leaves with the old body loses focus to the page (spec edge case). Make sure `AppFadeThrough` wraps the heading texts and the body with the same `switchKey` (the tab) in `shell_page.dart` and `shell_page_heading_view.dart`.

**Checkpoint**: T016 and T017 pass.

## Phase 5: User Story 3 - Saving, exporting and save-state feedback (P1)

**Independent test**: `shell_feedback_test.dart` (pill and actions) and `workspace_save_state_test.dart`.

- [X] T019 [P] [US3] Add the `SaveStateEnum get saveState` getter to `lib/app/core/controller/workspace/workspace_state.dart`, and write `test/app/core/controller/workspace_save_state_test.dart`:
  - initial → `initial`;
  - after an edit → `unsaved`;
  - after a save → `saved`;
  - an edit after a save → `unsaved`.
- [X] T020 [US3] In `shell_header_view.dart`, add the `_SaveStatePill`:
  - an `AnimatedContainer` dot that changes color in `saveStateDuration`;
  - an `AnimatedSwitcher` fade on the text;
  - 10 px text, or 8 px on mobile.

  In `shell_page_heading_view.dart`, add the actions:
  - Export: `AppButtonLayout`, Download 17, `exportPressed`;
  - Save: `AppButtonLayout` primary, Save 17, `onPressed` null unless `canSave`, label `saving` while saving.
- [X] T021 [P] [US3] Write the pill and action cases in `test/app/features/shell/shell_feedback_test.dart`:
  - after load: "نسخة أولية" with a green dot;
  - after an edit: "تغييرات غير محفوظة" with an amber dot;
  - while saving: the save button is disabled and reads "جارٍ الحفظ…";
  - after the save: "كل التغييرات محفوظة" and the toast text is shown;
  - not loaded (401): save is disabled;
  - export: the fake download receives `mekroo-network.json` with the 002 fixture text, and the pill does not change.

## Phase 6: User Story 4 - Banners, toast and leave warning (P2)

**Independent test**: the banner and toast cases in `shell_feedback_test.dart`, and the leave case in `shell_controller_test.dart`.

- [X] T022 [US4] Create `lib/app/features/shell/design/page/views/shell_banners_view.dart`, per R7:
  - **error**: `AppSizeFade` with `Semantics(role: SemanticsRole.alert, liveRegion: true)`, wrapping text, and the underlined "تسجيل الدخول" link only while not loaded, which dispatches `signInPressed`;
  - **sample**: `AppSizeFade` with a `Text.rich` holding the badge span and the text, shown while revision 0.
- [X] T023 [US4] Wire the side tip link to `appDesignPressed`. Add `Semantics(link: true)` to the brand, the side tip link and the sign-in link.
- [X] T024 [P] [US4] Add the banner and toast cases to `test/app/features/shell/shell_feedback_test.dart`:
  - a 401 load shows the error, the sign-in link and the sample banner;
  - tapping the link calls `openInWindow(AppUrls.signIn)`;
  - a 409 save shows the error with no link;
  - a successful first save collapses the sample banner;
  - the toast appears at the bottom center with the success text and is gone after 4 s;
  - reduced motion: the banners and screens switch with no scale or slide.

## Phase 7: Polish & Cross-Cutting

- [X] T025 Update `test/app/app_boot_test.dart` and `test/app/routes/app_pages_test.dart` for the shell and the new routes, and remove the home references.
- [X] T026 Run `dart format --line-length 120 lib test`, then `flutter analyze` (must be clean) and `flutter test` (all pass).
- [X] T027 Run `flutter build web --release` and the headless Chrome check (`validate_web.mjs`) at `/`, `/cities`, `/routes/edit` and `/abc`. Expect no console errors, 0 external requests and the right final path. Then do a browser walk to check the history, the export download (byte-compare it with `test/fixtures/demo_export.json`) and the leave warning. Record the results in the Validation log of `specs/003-app-shell/quickstart.md`.

## Dependencies

- **Phase 1**: T001–T004 are independent ([P]).
- **Phase 2**:
  - T005, then T006 [P], then T007, then T008, then T009;
  - T010 [P] after T003.
- **Stories**:
  - US1 (T011–T015) needs Phase 2;
  - US2 (T016–T018) needs T009 and T013;
  - US3 (T019–T021) needs T014 and T015;
  - US4 (T022–T024) needs T009.
- **Polish**: after all stories.

## Parallel Examples

- T001, T002, T003 and T004 together.
- After Phase 2: T011, T012, T014, T016 and T017 together.
- T019 and T021 while T020 is written.

## Implementation Strategy

The MVP is Phases 1–3: the frame at the four widths. Then add navigation (US2), feedback
(US3) and protection (US4), and finish with the Phase 7 browser checks.

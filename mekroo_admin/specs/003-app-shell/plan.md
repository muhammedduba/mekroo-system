# Implementation Plan: App Shell

**Branch**: `003-app-shell` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-app-shell/spec.md`

## Summary

This phase ports the frame of `Home()` in `page.tsx`:
- **Sidebar**: brand, workspace card, nav label, four nav items, side tip and profile, at the
  four responsive widths.
- **Header**: breadcrumb, save-state pill and avatar.
- **Page heading**: eyebrow, title and subtitle, with the Export and Save actions.
- **Banners**: error and sample.
- **Footer**.
- **Toast**: the existing 001/002 toast, now shown on the real frame.

The frame lives in a new `shell` feature, whose `ShellPage` is the parent route of the five
screen routes:

| Screen | Address |
|---|---|
| dashboard | `/` |
| routes | `/routes` |
| edit | `/routes/edit` |
| cities | `/cities` |
| settings | `/settings` |

The screens are rendered through `AutoTabsRouter.builder`. Only the active screen is
mounted, inside a single scroll view (R1, R3).

`ShellController` (Mekroo controller / event / state) has three jobs:
- it keeps the 002 workspace `tab` and the URL in sync, with no loop (R2);
- it drives the browser leave warning from `dirty` (R6);
- it forwards export and save to the workspace.

Screen changes fade through (R5). The sidebar width, banners and save-state pill animate
(R4, R7, R8). All of them respect reduced motion.

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: get, auto_route 11 (with `AutoTabsRouter.builder` and
`AutoRouterObserver`), lucide_icons_flutter, package:web (behind a conditional import, in
`AppBrowserService`), bot_toast (001 toast).

**Storage**: none (the workspace from 002 holds all state).

**Testing**: flutter_test:
- **Controller**: unit tests for `ShellController` with a fake browser service, a recording
  router stub and the workspace on the fake repository.
- **Shell widgets**: tests at 650/1000/1200/1550 for layout, texts, active item, banners,
  pill and actions.
- **Navigation**: tests through the real `AppPages`, for N1–N7.
- **Browser**: a headless Chrome check on the release build.

**Target Platform**: web (VM-compilable for tests).

**Project Type**: single Flutter web app.

**Performance Goals**:
- screen fade-through ≤ 300 ms at 60 fps;
- the sidebar width animation runs at 60 fps;
- only the active screen is mounted.

**Constraints**:
- pixel values from `globals.css`;
- no literals in widgets;
- no extra history entries for redirects or same-screen choices.

**Scale/Scope**:
- 1 feature: `shell` (controller, event, state, page, 6 views);
- 5 placeholder screen pages;
- 1 service: browser;
- 2 enums: one extended, one new;
- removal of the `home` placeholder.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | Every frame value comes from the CSS rules listed in [contracts/shell-ui.md](contracts/shell-ui.md). The texts and Lucide icons are those of `page.tsx`. The breakpoints are 1550/1200/1000/650. | PASS |
| II. Logic Parity | The tab, save, export, error and toast rules stay in the 002 workspace. The pill and the button-disabled rules are the original ternaries. The leave warning mirrors the original `beforeunload`. | PASS |
| III. Mekroo Architecture & Style | Uses `features/shell/design/{controller,page/views}`. `ShellPage` is a `GetView` + `AutoRouteWrapper` with `AppControllerScopeLayout`. The controller follows the regions with a single `on()` dispatcher and `_xxxEvent` handlers. The state is Equatable with `defaultObj`/`copyWith`, and the events are sealed with factories. DI lives in `AppBindingsServices`, and the constants live in `AppDimensions`/`AppConstants`/`AppStrings`. | PASS |
| IV. Motion | Fade-through between screens, plus animated sidebar width, banners and pill. Durations come from `AppConstants` through `context.motion`/`context.fade`, so reduced motion is respected. | PASS |
| V. Web-Native Feel | One URL per screen with history, a native leave warning, a native download, pointer cursors and a focus ring. The Tab order is grouped sidebar → main. | PASS |
| VI. Arabic RTL First | Uses the existing `AppStrings` keys and the RTL layout. The sidebar is on the right. | PASS |
| VII. Testing | Controller unit tests, widget tests at the four widths, navigation tests through the real router, and `flutter analyze` clean. | PASS |

Deviations D1–D3 (addresses, motion, a scrolling sidebar on short windows) are recorded in
the spec with reasons.

**Post-design re-check**: PASS.
- The browser APIs are isolated behind `AppBrowserService`, as 002 did for downloads.
- The sync rule (R2) acts only when the workspace and router tabs differ, so the two sources
  cannot loop.

## Project Structure

### Documentation (this feature)

```text
specs/003-app-shell/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── navigation.md
│   └── shell-ui.md
└── tasks.md            # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
├── main.dart
└── app/
    ├── configs/
    │   ├── animations/
    │   │   └── app_fade_through.dart                      # NEW (R5)
    │   ├── constant/
    │   │   ├── app_constants.dart                         # + screenTransitionDuration, sidebarDuration, bannerDuration, saveStateDuration, fadeThroughSplit, fadeThroughStartScale
    │   │   └── app_dimensions.dart                        # + any missing frame values (shell-ui contract)
    │   └── enums/
    │       ├── save_state_enum.dart                       # NEW
    │       └── workspace_tab_enum.dart                    # + path, keys, navTab, fromPath, navItems
    ├── core/
    │   ├── controller/workspace/workspace_state.dart      # + saveState getter
    │   └── services/
    │       ├── app_bindings_services.dart                 # + AppBrowserService, ShellController; − HomeController
    │       └── browser/                                   # NEW (R6)
    │           ├── app_browser_service.dart
    │           ├── app_browser_service_stub.dart
    │           └── app_browser_service_web.dart
    ├── features/
    │   ├── home/                                          # REMOVED (001 placeholder)
    │   ├── shell/design/
    │   │   ├── controller/{shell_controller,shell_event,shell_state,shell_tabs_observer}.dart
    │   │   └── page/
    │   │       ├── shell_page.dart
    │   │       └── views/
    │   │           ├── shell_sidebar_view.dart
    │   │           ├── shell_nav_item_view.dart
    │   │           ├── shell_header_view.dart
    │   │           ├── shell_page_heading_view.dart
    │   │           ├── shell_banners_view.dart
    │   │           └── shell_footer_view.dart
    │   ├── dashboard/design/page/dashboard_page.dart      # NEW placeholder (004)
    │   ├── routes/list/design/page/routes_page.dart       # NEW placeholder (006)
    │   ├── routes/edit/design/page/route_edit_page.dart   # NEW placeholder (007)
    │   ├── cities/design/page/cities_page.dart            # NEW placeholder (008)
    │   └── settings/design/page/settings_page.dart        # NEW placeholder (008)
    └── routes/
        ├── app_pages.dart                                 # ShellRoute + 5 children + redirect
        ├── app_pages.gr.dart                              # regenerated
        └── app_routes.dart                                # + routes, routeEdit, cities, settings

test/
├── helpers/
│   ├── fake_browser_service.dart                          # NEW
│   └── pump_app.dart                                      # + pumpShellAt(path, width)
└── app/
    ├── features/shell/
    │   ├── shell_controller_test.dart
    │   ├── shell_layout_test.dart                         # 4 widths
    │   ├── shell_navigation_test.dart                     # N1–N7
    │   └── shell_feedback_test.dart                       # pill, banners, actions, toast
    ├── core/controller/workspace_save_state_test.dart
    └── routes/app_pages_test.dart                         # updated for the new routes
```

**Structure Decision**: a single Flutter web app, following the 001/002 layout. The shell is
a regular Mekroo feature. The screen features get their final folders now, so that phases
004–008 only replace page bodies.

## Complexity Tracking

No constitution violations. Nothing to justify.

# Implementation Plan: Foundation

**Branch**: `001-foundation` | **Date**: 2026-10-21 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-foundation/spec.md`

## Summary

This phase creates the `mekroo_admin` Flutter Web project at the repository root, with the
`reference/mekroo/lib` folder layout. It delivers the following, and no admin screen:

- the boot path: `main.dart` and `app.dart` (GetMaterialApp.router, `ar_SA`, RTL, BotToast,
  bundled fonts);
- the DI hub (`AppBindingsServices`);
- the auto_route skeleton with a placeholder home;
- the full design system extracted from `globals.css` (colors, dimensions, constants, text
  styles, shadows, breakpoints);
- the Arabic text catalogue for every text in `page.tsx` and `layout.tsx`;
- shared controls matching the CSS (button, labelled input, select, number field, icon
  button, panel, live dot, pressable, focus ring);
- the plumbing adapted from Mekroo: controller scope, fade-slide-in, size-fade, status enum,
  toasts, confirmation dialog, web-safe ApiProvider and typed failures.

Verification is by unit and widget tests. These include tests that read
`reference/web/app/globals.css` and `page.tsx` and prove the color and text catalogues are
complete.

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 stable (verified with `flutter --version`)

**Primary Dependencies**:

- get 4.7.x (state + DI)
- auto_route 11.x + auto_route_generator 10.x + build_runner (navigation)
- equatable, dartz
- dio 5.x (ApiProvider), logger (debug network logs)
- flutter_animate 4.5.x
- google_fonts 8.x, using bundled assets only
- bot_toast 4.1.x
- lucide_icons_flutter
- uuid, intl, web 1.x
- flutter_map + latlong2: declared now, used from phase 005

**Storage**: N/A in this phase. No local persistence is needed; the original keeps nothing in
browser storage.

**Testing**: flutter_test (unit + widget). Catalogue-completeness tests read files under
`reference/` with `dart:io`; this is test-only, since tests run on the VM. Widget tests pump
at 650 / 1000 / 1200 / 1550 px.

**Target Platform**: Web only (Chrome, Edge, Firefox and Safari, current versions). Renderer:
Flutter default (CanvasKit/Skwasm).

**Project Type**: Single Flutter web application at the repository root.

**Performance Goals**: 60 fps hover and press feedback. The first frame shows the correct
font with no fallback flash.

**Constraints**:

- CSS px = logical px: text scale is locked to 1.0 and there is no flutter_screenutil.
- No `dart:io` in `lib/`.
- No raw literals in widgets.
- `reference/` is read-only and excluded from analysis.

**Scale/Scope**:

- ~127 color tokens and ~175 Arabic strings;
- 9 shared controls;
- ~45 Dart files in `lib/` and ~15 test files.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate for this phase | Status |
|---|---|---|
| I. UI Parity | Every token value comes from `globals.css`. Controls are tested against the CSS values. There is no redesign. | PASS |
| II. Logic Parity | The number-field clamp reproduces `Math.max(min, Math.min(max, Number(v)))`. The limits and defaults come from `page.tsx`, `route.ts` and the data doc. | PASS |
| III. Mekroo Architecture & Style | Folders, file names, regions, the GetView + AutoRouteWrapper page, `AppControllerScopeLayout`, `AppBindingsServices` and the Equatable state with `defaultObj` + `copyWith` all mirror Mekroo. Only flutter_screenutil is dropped. | PASS |
| IV. Motion | Durations live in `AppConstants`. Controls, toast and dialog animate, and every animation checks reduced motion. | PASS |
| V. Web-Native Feel | Pointer and not-allowed cursors, hover states, a #34a853 keyboard focus ring and path URLs via the router are in place. The leave warning, per-screen URLs and download are later phases. | PASS (scoped) |
| VI. Arabic RTL First | `ar_SA` is the only locale, RTL, and every text goes through `AppStrings` keys. | PASS |
| VII. Testing | Unit tests cover tokens, breakpoints and the clamp. Widget tests cover controls at 4 widths. `flutter analyze` is clean. | PASS |

**Deviations recorded in the spec**:

- an in-app confirmation dialog replaces `confirm()`;
- the fonts are bundled instead of fetched from Google Fonts;
- Arimo replaces Arial.

All three are justified in spec Assumptions, so no Complexity Tracking entries are needed.

**Post-design re-check (after Phase 1)**: still PASS.

- The contracts keep every control value traceable to a CSS rule.
- ApiProvider keeps Mekroo's static callback API, replacing only the `dart:io` parts and the
  auth interceptor, which have no counterpart in the original.

## Project Structure

### Documentation (this feature)

```text
specs/001-foundation/
├── plan.md              # This file
├── research.md          # Phase 0 decisions
├── data-model.md        # Token / string / failure entities
├── quickstart.md        # How to run and validate this phase
├── contracts/
│   ├── shared-controls.md   # Public API + CSS mapping of each shared control
│   ├── api-provider.md      # HTTP client + failure mapping contract
│   └── text-catalogue.md    # Key naming, regions, parameterised strings
└── tasks.md             # /speckit-tasks output
```

### Source Code (repository root)

```text
pubspec.yaml                     # package mekroo_admin, web only
analysis_options.yaml            # flutter_lints, excludes reference/**
assets/google_fonts/             # Alexandria-{Light,Regular,Medium,SemiBold,Bold}.ttf, Arimo-{Regular,Bold}.ttf + OFL license files
web/index.html                   # lang="ar" dir="rtl", <title>, meta description, #f7f9fa background
lib/
├── main.dart                    # bindings, path URL strategy, fonts preload, runApp
├── app.dart                     # GetMaterialApp.router, ar_SA, RTL, BotToast, theme, text scale 1.0
└── app/
    ├── configs/
    │   ├── animations/          # app_fade_slide_in.dart, app_size_fade.dart
    │   ├── constant/            # app_constants.dart, app_dimensions.dart, app_strings.dart, app_fonts.dart, app_urls.dart, app_breakpoints.dart
    │   ├── enums/               # state_app_enum.dart, app_button_variant_enum.dart, app_field_style_enum.dart, app_screen_enum.dart
    │   ├── extensions/          # app_color_extension.dart (route-color alpha tints), app_motion_extension.dart (reduced motion)
    │   ├── i18n/                # app_translations.dart, translations/ar_sa_translations.dart
    │   ├── layouts/             # app_controller_scope_layout.dart, app_pressable_layout.dart, app_button_layout.dart,
    │   │                        # app_text_field_layout.dart, app_select_layout.dart, app_number_field_layout.dart,
    │   │                        # app_icon_button_layout.dart, app_panel_layout.dart, app_live_dot_layout.dart, app_focus_ring_layout.dart
    │   ├── theme/               # app_colors.dart, app_text_style.dart, app_shadows.dart, app_theme.dart
    │   └── utils/               # show_alert_dialog.dart, app_number_parser.dart, toasts/messages_toasts.dart
    ├── core/
    │   ├── api/                 # api_provider.dart, network_logger.dart
    │   ├── error/               # app_exceptions.dart, app_failures.dart, app_exception_handler.dart, export_error.dart
    │   └── services/            # app_bindings_services.dart
    ├── features/
    │   └── home/design/         # placeholder: controller/{home_controller,home_event,home_state}.dart, page/home_page.dart
    └── routes/                  # app_pages.dart, app_routes.dart, app_pages.gr.dart (generated)
test/
├── helpers/                     # pump_app.dart (pump at width, ar_SA, RTL), css_reader.dart
└── app/
    ├── configs/                 # colors_catalogue_test, dimensions/breakpoints_test, text_catalogue_test, number_clamp_test,
    │                            # layouts/*_test (button, field, select, number, icon button, panel, live dot, pressable),
    │                            # toasts_test, show_alert_dialog_test, controller_scope_test
    ├── core/                    # api_provider_test (status → failure mapping), exception_handler_test
    └── app_boot_test.dart       # shell boots, ar_SA, RTL, background, unknown route → home
```

**Structure Decision**: a single Flutter project at the repository root, so `CLAUDE.md`,
`PHASES.md`, `.specify/` and `reference/` stay beside it. `lib/` mirrors
`reference/mekroo/lib` one to one. The extra files (`app_breakpoints.dart`, the focus ring,
the select and number field) sit in the Mekroo folder their kind belongs to. Tests mirror
`lib/`, as in Mekroo's `test/app/...`.

## Complexity Tracking

No constitution violations. The three intentional deviations are recorded in the spec
Assumptions with reasons.

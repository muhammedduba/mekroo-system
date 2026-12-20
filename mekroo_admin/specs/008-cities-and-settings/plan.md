# Implementation Plan: Cities and Settings

**Branch**: `008-cities-and-settings` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/008-cities-and-settings/spec.md`

## Summary

This phase fills `/cities` and `/settings` with the `tab === 'cities'` and `tab === 'settings'`
parts of `page.tsx`, and the "إضافة مدينة" modal.

`CitiesController` and `SettingsController` (Mekroo pattern) derive their state from the phase 002
workspace and send the existing workspace events, so no rule is re-implemented (R1).

New shared pieces:
- `AppAutoTableLayout`: the `<table>` with the browser's automatic column algorithm, collapsed
  borders, middle-aligned cells and animated row presence (R2, R3, R6);
- `AppInlineFlowLayout`: inline content that wraps like text (a label with its field on the same
  line when it fits; a button and an icon button), aligned on baselines (R4);
- `AppModalLayout` and `AppFieldBubbleLayout`: the `.modal` frame and the validation bubble,
  extracted from the phase 006 route modal (R5);
- `AppHtmlNumberUtil`: the browser's number-input parsing and range messages for the city modal
  (R5);
- `AppNumberFieldLayout` gains `clampsTyping` (the transfer field) and the label font for fields
  placed inside a label (R7).
- Found by the browser check and fixed for every screen: the theme's desktop density and Flutter's taller
  Alexandria line made fields shorter / taller than Chrome's; `VisualDensity.standard` and
  `AppTextStyle.normalLine` give Chrome's sizes (research R10).

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: get, auto_route, lucide_icons_flutter, equatable, flutter_animate. No new
package.

**Storage**: none.

**Testing**: flutter_test:
- **Pure logic**: the column algorithm and the number-input parsing.
- **Controllers**: tests on the real workspace with the fake repository and messages service.
- **Layouts**: unit widget tests of the auto table, the inline flow, the modal frame.
- **Widgets**: tests through the shell at the 4 widths and 360, against the values of a reference
  render of the original markup ([contracts/cities-settings-ui.md](contracts/cities-settings-ui.md)).
- **Browser**: a check of the release build (screenshots, the export download, the leave warning).

**Target Platform**: web.

**Project Type**: single Flutter web app.

**Performance Goals**: 60 fps for row enter / exit; typing in a city field rebuilds only the table.

**Constraints**:
- `globals.css` values, with the table layout of Chrome (measured, see research R2–R4);
- no literals in widgets;
- the workspace stays the only rule holder.

**Scale/Scope**:
- 2 features (`cities`, `settings`): controller, event, state, page and views each;
- 1 dialog (new city);
- 4 new configs widgets (auto table, inline flow, modal frame, field bubble) and 1 util;
- 2 controls extended (number field, text field font);
- 3 strings (the number messages), a few dimensions and constants.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | Every value comes from the `.panel`, `table`, `th`, `td`, `.settings`, `.info-box`, `.modal` rules; the table follows Chrome's automatic layout, measured against a reference render at 5 widths ([contracts](contracts/cities-settings-ui.md)). Texts and icons come from `page.tsx`. | PASS |
| II. Logic Parity | Rename as typed, clamped coordinates, view routes, the guard order (routes, then last city, then confirm), create with the trimmed name and current city, the unclamped transfer with 0..60 arrows, the export; all through the tested workspace. The modal validation follows the browser (required, bad input, range). | PASS |
| III. Mekroo Architecture & Style | `features/{cities,settings}/design/...`, `GetView` + `AutoRouteWrapper` pages, controllers with the regions, sealed events, Equatable states, DI in `AppBindingsServices`, constants and keys for every value. | PASS |
| IV. Motion | Rows grow in / shrink out and stagger in on first build; the modal and toast transitions of phase 001; durations from `AppConstants`; reduced motion respected. | PASS |
| V. Web-Native Feel | Pointer cursors, hover, focus rings, RTL Tab order, Enter submits the modal, Esc closes it, sideways scroll of the panel, native JSON download. | PASS |
| VI. Arabic RTL First | RTL table (first column on the right), Arabic-Indic digits in the range messages, all texts as keys. | PASS |
| VII. Testing | Unit tests of the algorithm and parser, controller tests, layout tests, widget tests at the 4 widths (+360), flow and semantics tests, `flutter analyze` clean. | PASS |

Deviations D1–D2 are recorded in the spec.

**Post-design re-check**: PASS.
- The phase 006 modal extraction is behavior-preserving: the routes modal tests stay green
  unchanged.

## Project Structure

### Documentation (this feature)

```text
specs/008-cities-and-settings/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/cities-settings-ui.md
├── checklists/{requirements,screens}.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/app/
├── configs/
│   ├── constant/{app_constants,app_dimensions,app_strings}.dart        # + table / settings values, 3 messages
│   ├── i18n/translations/ar_sa_translations.dart                     # + 3 messages
│   ├── utils/app_html_number_util.dart                               # NEW number-input parsing + messages
│   ├── utils/app_auto_table_util.dart                                # NEW column algorithm
│   └── layouts/
│       ├── app_modal_layout.dart                                     # NEW (from the 006 route modal)
│       ├── app_field_bubble_layout.dart                              # NEW (from the 006 route modal)
│       ├── app_inline_flow_layout.dart                               # NEW inline wrapping + baselines
│       ├── app_auto_table_layout.dart                                # NEW <table>
│       ├── app_number_field_layout.dart                              # + clampsTyping, fontSize
│       └── app_text_field_layout.dart                                # + fontSize
├── core/services/app_bindings_services.dart                          # + 2 controllers
└── features/
    ├── routes/list/design/page/views/new_route_dialog_view.dart      # uses the modal frame + bubble
    ├── cities/design/
    │   ├── controller/{cities_controller,cities_event,cities_state}.dart
    │   └── page/
    │       ├── cities_page.dart
    │       └── views/{cities_table_view,city_center_cell_view,city_manage_cell_view,new_city_dialog_view}.dart
    └── settings/design/
        ├── controller/{settings_controller,settings_event,settings_state}.dart
        └── page/
            ├── settings_page.dart
            └── views/settings_info_box_view.dart

test/app/
├── configs/utils/{app_auto_table_util_test,app_html_number_util_test}.dart
├── configs/layouts/{app_auto_table_layout_test,app_inline_flow_layout_test,app_modal_layout_test}.dart
└── features/
    ├── cities/{cities_controller_test,cities_layout_test,cities_flow_test,new_city_dialog_test,cities_semantics_test}.dart
    └── settings/{settings_controller_test,settings_layout_test,settings_flow_test}.dart
```

**Structure Decision**: a single Flutter web app, following phases 001–007. The two screens live in
their own features, which already hold the placeholder pages of phase 003.

## Complexity Tracking

No constitution violations. Nothing to justify.

The custom table and inline layouts are the one non-trivial addition. Flutter's `Table` shares
extra room differently from the browser (it fills flex columns, not in proportion to content), and
`LayoutBuilder` cannot answer the intrinsic-width questions a table asks its cells. Two small render
objects give the exact browser widths (research R2–R4).

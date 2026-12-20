---

description: "Task list for 008-cities-and-settings"
---

# Tasks: Cities and Settings

**Input**: `specs/008-cities-and-settings/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested (Constitution VII, SC-001 to SC-005).

**Style contract**:
- mirror Mekroo;
- regions and short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets.

## Phase 1: Setup

- [X] T001 [P] Add the values from [contracts/cities-settings-ui.md](contracts/cities-settings-ui.md): the table and settings sizes in `lib/app/configs/constant/app_dimensions.dart` (cell paddings, the 180 field cap, the 280 / 800 widths, the info box, the h3 sizes); the coordinate step `0.0001`, the modal defaults `34.73` / `36.71`, Chrome's input metrics (default width 159 / 184 px: 20 characters) and the half border in `lib/app/configs/constant/app_constants.dart`; the colours `tableHeader` (`#98a49b`), `tableHeaderBorder` (`#e6ece7`), `tableRowBorder` (`#edf1ed`), `infoBox` (`#f3f8f2`) in `lib/app/configs/theme/app_colors.dart` (reuse existing ones when equal).
- [X] T002 [P] Add the 3 number messages to `lib/app/configs/constant/app_strings.dart` and `lib/app/configs/i18n/translations/ar_sa_translations.dart` ("يُرجى إدخال عدد.", "يجب أن تكون القيمة أقل من أو تساوي @limit.", "يجب أن تكون القيمة أكبر من أو تساوي @limit.").
- [X] T003 [P] Create `lib/app/configs/utils/app_html_number_util.dart` (parse, digits, limit form, validation order) and `test/app/configs/utils/app_html_number_util_test.dart` with the measured Chrome cases.
- [X] T004 [P] Create `lib/app/configs/utils/app_auto_table_util.dart` (`columnWidths`) and `test/app/configs/utils/app_auto_table_util_test.dart` (the 3 cases and the 6 measured rows of research R2).

## Phase 2: Foundational

- [X] T005 Extract `AppModalLayout` (`lib/app/configs/layouts/app_modal_layout.dart`) and `AppFieldBubbleLayout` (`lib/app/configs/layouts/app_field_bubble_layout.dart`) from `new_route_dialog_view.dart`, and move the route modal onto them. The routes modal tests stay green unchanged; add `test/app/configs/layouts/app_modal_layout_test.dart`.
- [X] T006 [P] Add `fontSize` to `AppTextFieldLayout` and `fontSize` + `clampsTyping` (default true) to `AppNumberFieldLayout`; existing tests stay green, add cases to `test/app/configs/layouts/app_fields_test.dart`.
- [X] T007 [P] Create `lib/app/configs/layouts/app_inline_flow_layout.dart` (RTL lines, fill children capped with their default width as widest contribution, end margins, baseline alignment with an optional fixed baseline, intrinsic widths) and `test/app/configs/layouts/app_inline_flow_layout_test.dart`.
- [X] T008 Create `lib/app/configs/layouts/app_auto_table_layout.dart` (header + keyed rows, widths from T004, collapsed half borders, middle alignment, width `max(available, Σmin)`, row presence and first-build stagger, column-header semantics) and `test/app/configs/layouts/app_auto_table_layout_test.dart`.
- [X] T009 [P] Create `lib/app/features/cities/design/controller/{cities_event,cities_state,cities_controller}.dart` and `lib/app/features/settings/design/controller/{settings_event,settings_state,settings_controller}.dart` per [data-model.md](data-model.md); register both (lazyPut, fenix) in `lib/app/core/services/app_bindings_services.dart`.
- [X] T010 Write `test/app/features/cities/cities_controller_test.dart` and `test/app/features/settings/settings_controller_test.dart`.

## Phase 3: User Story 1 + 4 - Cities table at every width (P1) 🎯 MVP

- [X] T011 [US1] Replace `lib/app/features/cities/design/page/cities_page.dart` with a `GetView` + `AutoRouteWrapper` scope: the panel (heading with "إضافة مدينة", sideways scroll with the heading inside) and the table.
- [X] T012 [US1] Create `lib/app/features/cities/design/page/views/cities_table_view.dart` (header cells, rows keyed by city id, name cell, count cell), `city_center_cell_view.dart` (the `.two-col` of inline-flow labels with clamped number fields) and `city_manage_cell_view.dart` (view button + delete in an inline flow).
- [X] T013 [US1] Create `test/app/features/cities/cities_layout_test.dart` (the contract geometry at 1550 / 1200 / 1000 / 650 / 360 within 1 px, the scroll at 360, no overflow).
- [X] T014 [US1] Create `test/app/features/cities/cities_flow_test.dart`: rename (unsaved, toolbar select follows), clamps and arrows, view routes (`/routes`, current city, first route or none), delete with each guard, confirm and cancel, row exit.

## Phase 4: User Story 2 - Add a city (P1)

- [X] T015 [US2] Create `lib/app/features/cities/design/page/views/new_city_dialog_view.dart` (fields, input filter, ordered validation with the bubble, Enter / X / Esc, result) and wire "إضافة مدينة" in the page.
- [X] T016 [US2] Create `test/app/features/cities/new_city_dialog_test.dart` (layout at 1550 / 650, each message, order, spaces-only name, digits, create → row enters, current city, stays on `/cities`).

## Phase 5: User Story 3 - Settings (P2)

- [X] T017 [US3] Replace `lib/app/features/settings/design/page/settings_page.dart` (`GetView` + `AutoRouteWrapper`) and create `views/settings_info_box_view.dart`: the panel of research R8 with the transfer field (`clampsTyping: false`, 0..60 arrows) and the export button.
- [X] T018 [US3] Create `test/app/features/settings/settings_layout_test.dart` (R8 positions at the 4 widths) and `settings_flow_test.dart` (typing, empty → 0, 70 kept, arrows bounded, unsaved, export file).

## Phase 6: Polish

- [X] T019 Create `test/app/features/cities/cities_semantics_test.dart` (column headers, field names, buttons, the modal, settings fields).
- [X] T020 Run `dart format --line-length 120`, `flutter analyze` and `flutter test`; fix everything, including shell tests that assumed empty bodies.
- [X] T021 Browser check: release screenshots of `/cities` and `/settings` at the 4 widths against the reference render, the modal with a message, the export download compared with the original's file, the leave-page warning, a frame probe of a row exit, console errors. Record the results in [quickstart.md](quickstart.md).

## Dependencies

- Setup (T001–T004), then Foundational (T005–T010), then US1 + 4 (T011–T014), then US2 (T015–T016), then US3 (T017–T018), then Polish.
- [P] markers: T001–T004 can run together; T006, T007 and T009 can run together; T008 needs T004 and T007's conventions.

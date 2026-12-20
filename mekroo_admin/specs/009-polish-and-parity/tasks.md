---

description: "Task list for 009-polish-and-parity"
---

# Tasks: Polish and Parity

**Input**: `specs/009-polish-and-parity/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested (Constitution VII, SC-001 to SC-010).

**Style contract**:
- mirror Mekroo;
- regions and short `///` docs;
- `package:mekroo_admin/...` imports;
- no raw literals in widgets.

**Browser probes**: Node scripts in the session scratchpad. `cdp.mjs` is the helper; the original is
built in `orig/` (research R1). They are tools, not repository files.

## Phase 1: Setup

- [X] T001 [P] Add the golden test infrastructure:
  - `dart_test.yaml` at the repository root (declares the `golden` tag);
  - `test/helpers/golden_helpers.dart`:
    - `loadGoldenFonts()`: `preloadAppFonts` plus the Lucide font through `FontLoader`;
    - `pumpGolden(tester, path, width, height)`: `pumpShellAt` (offline tiles) with
      `disableAnimations: true`, then settle;
  - `test/goldens/flutter_test_config.dart`: compares only on Windows (research R7).
- [X] T002 [P] Write the scratchpad probe `parity_probe.mjs`. For each screen and overlay of contracts
  §4 at 650 / 1000 / 1200 / 1600, it:
  - serves the original (`orig/site`) and the release build of this app;
  - answers both apps' tile requests with the same image (CDP `Fetch`);
  - reads the original's boxes with `getBoundingClientRect`;
  - saves 1:1 screenshots of both apps for `png_scan.mjs`.

## Phase 2: Foundational

- [X] T003 [P] Add `isLink` to `lib/app/configs/layouts/app_pressable_layout.dart`. When it is set,
  the element is announced as a link (`Semantics(link: true)`) instead of a button. Add the cases to
  `test/app/configs/layouts/app_controls_states_test.dart`.
- [X] T004 [P] Default the plain (non-danger) hover colour of
  `lib/app/configs/layouts/app_icon_button_layout.dart` to `AppColors.text` (D1). Add a test of rest,
  hover and danger hover.
- [X] T005 [P] Give `showAppDialog` (`lib/app/configs/utils/show_app_dialog.dart`) an inner
  `FocusScopeNode(traversalEdgeBehavior: closedLoop)`, so Tab wraps inside overlays (D2). Keep the Esc
  binding. The confirmation keeps its cancel-first focus (D4). Test the wrap in
  `test/app/configs/utils/show_alert_dialog_test.dart`.

## Phase 3: User Story 1 - Every control reacts like a website control (P1)

- [X] T006 [US1] Apply contracts §1:
  - **Nav items** (`shell_nav_item_view.dart`): an item that is not active gets the hover background
    `#f3f8f4`.
  - **Links**: the brand (85 % opacity on hover), "عرض تصميم التطبيق" (`shell_sidebar_view.dart`),
    "تسجيل الدخول" (`shell_banners_view.dart`) and the attribution (`app_map_overlays_layout.dart`).
    Each uses `isLink`, and each text link is underlined on hover.
  - **X buttons**: the modal X (`app_modal_layout.dart`) and the preview X
    (`route_preview_view.dart`) get the plain icon hover.
  - **Other elements**: the remaining inventory rows already match. Fix any that the T007 test finds
    off.
- [X] T007 [US1] Write `test/app/polish/interaction_states_test.dart`. For every row of contracts §1
  in the real app at 1550, it checks with a mouse gesture and a keyboard focus:
  - the rest and hover colours;
  - the cursor;
  - the keyboard-only ring, or the ring on any focus for fields;
  - the disabled opacity and cursor (save while saving, end arrows);
  - the semantics role and name.

## Phase 4: User Story 2 - The whole app works from the keyboard (P1)

- [X] T008 [US2] Make the editor's point list
  (`lib/app/features/routes/edit/design/page/views/route_points_view.dart`) traverse from `nodes[0]`
  (bottom) upward with a `FocusTraversalGroup` + `OrderedTraversalPolicy`. Fix any other order that
  T009 finds different from contracts §2.
- [X] T009 [US2] Write `test/app/polish/tab_order_test.dart`. On each screen, at 1550 and at 650, it
  presses Tab from the page start, records the focused control's semantics label, and compares the
  list with contracts §2. Shift+Tab gives the reverse. Disabled arrows are skipped.
- [X] T010 [US2] Write `test/app/polish/overlay_keyboard_test.dart`. It covers:
  - **Initial focus**: the name field in both modals, the X in the preview, cancel in the
    confirmation.
  - **Enter in a modal**: in each field of both modals it submits, with an invalid field showing its
    bubble.
  - **Esc**: closes each overlay (the confirmation as cancel). With a select menu open, only the menu
    closes. With nothing open, Esc does nothing.
  - **Tab wrap**: Tab and Shift+Tab wrap inside each overlay.
  - **Focus return**: the focus goes back to the opener. When the opener is gone (a confirmed
    delete), it goes to the nearest control.

## Phase 5: User Story 5 - Reduced motion everywhere (P2)

- [X] T011 [US5] In `lib/app/configs/layouts/map/app_map_layout.dart`, use
  `TileDisplay.instantaneous()` with reduced motion, without rebuilding the tile layer. Fix any other
  row of contracts §3 that T012 finds moving.
- [X] T012 [US5] Write `test/app/polish/reduced_motion_test.dart`. It triggers each row of contracts
  §3 with `disableAnimations: true` and checks:
  - the final state on the first frame after the trigger, or after `reducedFadeDuration` for "fade"
    rows;
  - no transform or size in between.

  It also turns the setting on in a running app and checks that the next animation follows it.

## Phase 6: User Story 3 - Same look as the original at every width (P1)

- [X] T013 [US3] In `lib/app/configs/theme/app_text_style.dart`:
  - give the catalogue styles that use a `normal` CSS line `normalLine`;
  - add `sized(style, size)`, which recomputes that line for another size;
  - replace `copyWith(fontSize: …)` on those styles across `lib/` with `sized`;
  - leave the styles with a CSS `line-height` (`p`, `.sample`, `.estimate-note p`, `.empty`,
    `.chart-caption`, `.dashboard-note`) unchanged;
  - update `test/app/configs/theme/app_text_style_test.dart`.
- [X] T014 [US3] Run the full suite. Update the expected heights in the layout tests of phases
  003–008 that came from Flutter's line to the values measured in the running original, and note
  each source in the test.
- [X] T015 [US3] Run `parity_probe.mjs` (T002) on the release build at the 4 widths. Fix every
  region of contracts §4 that is off by more than 1 px, including the 1 px button baselines (FR-017).
  Fill `specs/009-polish-and-parity/checklists/parity.md` (data-model) and record any remaining
  difference as a deviation in the spec.
- [X] T016 [US3] Write the golden tests in `test/goldens/` (contracts §5): the dashboard, routes,
  editor, cities and settings at 4 widths, and the 6 overlays and states at 2 widths. Generate the
  baselines with `--update-goldens`, check them by eye against the parity screenshots, and show that
  a 1 px change makes a test fail (then revert it).

## Phase 7: User Story 4 - Same behaviour as the original (P1)

- [X] T017 [US4] Write `test/app/behaviour_parity_test.dart`. It drives the 10 items of contracts §6
  through the real app's screens (`pumpShellAt`), one test per item:
  - **A/1**: read on the card, the summary, the bottom bar, the preview and the dashboard;
  - **Revision and 409**: through a data source that records the revision and can answer 409;
  - **Export**: the bytes compared with the original's file.
- [X] T018 [US4] In the browser, run `behaviour_probe.mjs` on this app's release build and on the
  running original, with the same `/api/network` stub. It compares:
  - the A/1 values;
  - reorder, delete to draft, the activation toast and the city guards;
  - the save-state pill, the leave warning, the PUT revisions, the 409 banner;
  - the export bytes.

  Fill `specs/009-polish-and-parity/checklists/behaviour.md`.

## Phase 8: User Story 6 - Fast, steady loading and map browsing (P2)

- [X] T019 [US6] Register one `NetworkTileProvider` in `lib/app/core/services/app_bindings_services.dart`
  for `AppMapLayout` to use, and set `evictErrorTileStrategy: notVisible` (FR-025,
  FR-026). Test that a failed tile is requested again when its view comes back
  (`test/app/configs/layouts/map/app_map_feedback_test.dart`).
- [X] T020 [US6] Run `perf_probe.mjs` on the release build (cold profile, local static server). It
  records:
  - the time to the first full frame, and the fonts in the first-frame screenshot;
  - every request, which must be first-party or tiles;
  - tile downloads not served from cache, after pan back, zoom back, a screen change and back, and
    the preview;
  - frame intervals during a pan, a pin drag, a screen change and a list entry.

  Record the results in `quickstart.md`.

## Phase 9: User Story 7 - Developer hand-off (P3)

- [X] T021 [US7] Rewrite `README.md` (research R12, FR-027): run / check / build / host, the data
  sources, the switch steps, the contract and status table, the verification, the tile policy and
  the layout.

## Phase 10: Polish

- [X] T022 Run `dart format --line-length 120`, `flutter analyze` and `flutter test` (goldens
  included), and fix everything. Fill the validation log in `quickstart.md`. Check that every
  deviation found is in the spec.

## Dependencies

- **Setup and foundations**: Setup (T001, T002) [P], then Foundational (T003–T005) [P].
- **Stories in order**:
  - US1 (T006–T007);
  - US2 (T008–T010);
  - US5 (T011–T012);
  - US3 (T013–T016): T015 needs T002, T006 and T013. T016 comes last, so the baselines lock the fixed
    look;
  - US4 (T017–T018);
  - US6 (T019–T020);
  - US7 (T021);
  - Polish (T022).
- **Independent stories**: US4 and US7 can run in parallel with US3. They touch different files.

## Implementation Strategy

- **First**: US1 and US2, since their shared fixes change what the screenshots and goldens see.
- **Then**: the text-line pass and the parity loop, so the goldens are taken once, on the final
  look.
- **Finally**: behaviour, performance and the README, which only add tests and documents.

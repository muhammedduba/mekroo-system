---

description: "Task list for 002-network-data"
---

# Tasks: Network Data & Workspace State

**Input**: `specs/002-network-data/` (plan, spec, research, data-model, contracts, quickstart)

**Tests**: Requested. Constitution VII and spec FR-017 / SC-001…SC-006 require them.

**Order**: the data source (US7) is needed by the load (US1), so the models, calculations,
validator and repositories come first. The workspace stories follow.

**Style contract**:
- mirror Mekroo: `//region`, `/// *** region … *** ///`, short `///` docs, `// TODO(backend):`;
- no raw literals (use AppConstants / AppStrings / AppColors);
- `package:mekroo_admin/...` imports.

## Phase 1: Setup

- [X] T001 [P] Create `lib/app/configs/enums/route_status_enum.dart` (`draft`, `active`, with `fromJson(String)` and `toJson()` returning the name) and `lib/app/configs/enums/workspace_tab_enum.dart` (`dashboard`, `routes`, `edit`, `cities`, `settings`).
- [X] T002 [P] Create `lib/app/configs/extensions/app_json_number_extension.dart`, an extension on `double` with `Object toJsonNumber()`:
  - an int when the value is finite and integral, and `0` for −0;
  - otherwise the double.

  It reproduces the `JSON.stringify` number output (research R1).
- [X] T003 [P] Create `lib/app/configs/utils/app_geo_util.dart`, `abstract class AppGeoUtil` with:
  - `haversineKm(lat1, lng1, lat2, lng2)`, a literal port of `km()` with `AppConstants.earthRadiusKm`;
  - `formatKm(double km)` (`toStringAsFixed(1)`).

## Phase 2: Foundational (models)

- [X] T004 [P] Write `test/app/features/network/network_models_test.dart`:
  - decode `reference/web/docs/network.example.json` `data` into `NetworkModel` and re-encode it with `JsonEncoder.withIndent('  ')`; the text equals the source `data` re-indented (SC-001);
  - `20.0` → `20`, `0.5` → `0.5`, `-0.0` → `0`;
  - key order per contracts/network-json.md;
  - `NetworkDemoData.network` equals the example data (FR-003).
- [X] T005 [P] Create `lib/app/features/network/data/models/city_model.dart` (`id`, `name`, `lat`, `lng`) and `route_point_model.dart` (`id`, `name`, `lat`, `lng`, `stop`): Equatable, `copyWith`, `fromJson` (numbers via `(json['lat'] as num).toDouble()`) and `toJson` in the original key order.
- [X] T006 Create `lib/app/features/network/data/models/route_line_model.dart` (depends on T001 and T005):
  - fields `id`, `cityId`, `name`, `code`, `color`, `status`, `speed`, `nodes`;
  - `copyWith`, `fromJson` and `toJson` (key order `id, cityId, name, code, color, status, speed, nodes`);
  - derived getters `distanceKm` (the sum of `AppGeoUtil.haversineKm` over consecutive nodes) and `minutes` (`(distanceKm / speed * 60 + Σstop).ceil()`), with `int pointsCount`.
- [X] T007 Create `lib/app/features/network/data/models/network_model.dart` (`cities`, `routes`, `transfer`; `copyWith`, `fromJson`, `toJson`; `Map<String, Object?> toExportJson()` = `{'version': 1, ...toJson()}`), `network_snapshot_model.dart` (`NetworkModel? data`, `int revision`) and `network_demo_data.dart` (`abstract class NetworkDemoData { static NetworkModel get network }`, value for value from `page.tsx` `demo`, with a `// TODO(backend):` note that the demo fallback must be reviewed before production, per docs/02).

## Phase 3: User Story 2 - Distance & time (P1)

- [X] T008 [P] [US2] Write `test/app/features/network/route_math_test.dart`:
  - A/1 has `distanceKm` 8.3035037547711 (±1e-9), `formatKm` "8.3" and `minutes` 29;
  - A/6 has "4.9" and 19 minutes;
  - 0 points gives 0 km and 0 min; 1 point with stop 2.5 gives 0 km and 3 min;
  - 10 generated routes are compared with an inline port of the JS formula;
  - `formatKm` of 0.05, 0.25, 8.35, 4.857, 0.15 and 2.45 gives "0.1", "0.3", "8.3", "4.9", "0.1" and "2.5": the JS `toFixed(1)` outputs, verified with Node on 2026-10-22.

## Phase 4: User Story 7 - Data sources & validation (P3, needed by US1)

- [X] T009 [P] [US7] Write `test/app/features/network/network_validator_test.dart`. It covers at least 25 payloads, each listing the expected `NetworkValidationEnum` (SC-004):
  - the valid demo;
  - revision −1 and revision 1.5;
  - an empty city name and a 101-character city name;
  - lat 86 and lng −181;
  - 201 cities;
  - an empty route name and an empty code;
  - a 21-character code;
  - colors "#34A853" (valid), "34a853" and "#34a85";
  - status "paused";
  - speed 0 and speed 121;
  - a point name of 101 characters and an empty point name (valid);
  - stop −1 and stop 61;
  - 1001 nodes;
  - transfer 61;
  - a missing `transfer`;
  - lat given as the string "36";
  - duplicate city ids and duplicate route ids;
  - a route with an unknown cityId;
  - an active route with 1 node and an active route with 2 nodes (valid).
- [X] T010 [US7] Create `lib/app/features/network/data/repository/network_validator.dart`, with `NetworkValidator.validate(Map<String, dynamic> body)` returning `NetworkValidationEnum` (research R3). Put the enum in `lib/app/configs/enums/network_validation_enum.dart`.
- [X] T011 [P] [US7] Write `test/app/features/network/network_fake_repository_test.dart`:
  - a fresh repository gives `{null, 0}`;
  - saving the demo at revision 0 gives 1, and GET then gives the data with revision 1;
  - saving at 1 gives 2;
  - saving at 1 again gives `ConflictFailure` with 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.';
  - saving at 0 while something is stored gives 409;
  - invalid fields give `BadRequestFailure` 'تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة';
  - an integrity error gives 'تحقق من المدن ونقاط المسارات النشطة';
  - `simulateConflict` and `failure` work;
  - the latency is observed (SC-005).
- [X] T012 [US7] Create `lib/app/features/network/data/repository/network_repository.dart` (the abstract contract) and `network_fake_repository.dart` (contract network-repository; `// TODO(backend):` header like Mekroo's fake repositories; depends on T007 and T010).
- [X] T013 [P] [US7] Write `test/app/features/network/network_api_repository_test.dart`, using the 001 `_FakeAdapter` pattern:
  - GET 200 `{data: null, revision: 0}` → snapshot with null data;
  - GET 200 with the example → parsed data;
  - PUT 200 `{revision: 2}` → `Right(2)`, and the request body is `{data, revision}`;
  - 401 / 403 / 409 / 400 carry the server message;
  - a malformed success body (not JSON, or not the expected shape) → `UnknownFailure` with the message `AppStrings.loadFailed` ("تعذر تحميل البيانات"), per the spec Edge Cases.
- [X] T014 [US7] Create `lib/app/features/network/data/repository/network_api_repository.dart`, over `ApiProvider` with a `Completer` bridge to `Either` and `AppUrls.network`. A malformed success body gives `UnknownFailure(message: AppStrings.loadFailed.tr)`.

## Phase 5: User Story 1 - Load like the original (P1) 🎯 MVP

- [X] T015 [P] [US1] Create `lib/app/core/services/messages/app_messages_service.dart`:
  - `abstract class AppMessagesService { void toast(String message); Future<bool> confirm(String question); }`;
  - `class AppMessagesServiceImpl` using the 001 `showToast` and `showAlertDialog` with `Get.find<AppPages>().navigatorKey.currentContext`; when there is no context, `confirm` returns false.

  Also create `test/helpers/fake_messages_service.dart`, which records toasts and answers confirms from a queue.
- [X] T016 [P] [US1] Create the download service under `lib/app/core/services/download/`:
  - `app_file_download_service.dart` (abstract plus a factory using a conditional import);
  - `app_file_download_service_web.dart` (package:web Blob, `URL.createObjectURL`, an `<a download>` click, then revoke);
  - `app_file_download_service_stub.dart` (throws `UnsupportedError`).

  Also create `test/helpers/fake_download_service.dart`, which records the file name and text.
- [X] T017 [US1] Create `lib/app/core/controller/workspace/workspace_state.dart`:
  - an Equatable state with the data-model fields;
  - `defaultObj()` with the demo data and the original initial values;
  - `copyWith` with `ValueGetter` for the nullable `cityId` and `selectedRouteId`;
  - the derived getters `currentCity`, `currentRoute`, `visibleRoutes`, `canSave` and `isSample`.
- [X] T018 [US1] Create `lib/app/core/controller/workspace/workspace_event.dart`: a sealed `WorkspaceEvent` with one factory per row of contracts/workspace-events.md and one class per event.
- [X] T019 [P] [US1] Write `test/app/core/controller/workspace_load_test.dart`, covering US1 AS1–AS4:
  - data null → demo, revision 0, loaded, selection aleppo/a1;
  - a seeded network (revision 5) → its data, first city, first route overall, loaded;
  - a 401 failure → error 'يرجى تسجيل الدخول', not loaded, demo data;
  - an empty-message failure → 'تعذر تحميل البيانات';
  - `started` runs only once.
- [X] T020 [US1] Create `lib/app/core/controller/workspace/workspace_controller.dart` (research R5; Mekroo regions; depends on T012, T015–T018):
  - the constructor takes the repository, the messages service, the download service and `newId`;
  - `state` held in `.obs`;
  - `onReady` dispatches `started`; `onClose` cancels the toast timer;
  - the `on()` dispatcher plus `_startedEvent` (load).
- [X] T021 [US1] Register the workspace in `lib/app/core/services/app_bindings_services.dart`:
  - `Get.lazyPut<NetworkRepository>(() => NetworkFakeRepository(), fenix: true)` with `// TODO(backend): register NetworkApiRepository when /api/network is deployed.`;
  - the `AppMessagesService` and `AppFileDownloadService` implementations;
  - `Get.put<WorkspaceController>(…, permanent: true)` after `AppPages`.

## Phase 6: User Story 3 - In-memory edits (P1)

- [X] T022 [P] [US3] Write `test/app/core/controller/workspace_routes_test.dart`, covering the route-field rows of contracts/workspace-events.md:
  - name / code / color update and mark dirty;
  - speed 500 → 120 and 0 → 1;
  - activating with fewer than 2 points → toast and no change; activating with ≥2 points → active;
  - an update with no current route still marks dirty and changes nothing;
  - route deletion confirmed → removed and selection null; declined → unchanged;
  - `routeCreated(' دائري جنوبي ', ' A/2 ')` → trimmed, defaults, selected, search cleared, adding, tab edit; an empty name is ignored.
- [X] T023 [P] [US3] Write `test/app/core/controller/workspace_points_test.dart`, covering:
  - `pointAdded` appends "نقطة 8", stop 0.5 and a new id; it is ignored with no current route;
  - `pointMoved`;
  - `pointRenamed`;
  - `pointDeleted` demotes an active route at 2 points and keeps the status at 3 points;
  - `pointsReordered`: up swaps with the next, down with the previous, and out of range is ignored;
  - lat / lng / stop clamped.
- [X] T024 [P] [US3] Write `test/app/core/controller/workspace_cities_test.dart`, covering:
  - `cityCreated` appends and becomes current;
  - `cityRenamed`;
  - the clamped lat / lng;
  - `cityDeleteRequested`: has routes → toast 'احذف مسارات المدينة أولًا'; last city → 'يجب الإبقاء على مدينة واحدة'; otherwise confirm → removed, decline → unchanged; deleting the current city falls back to the first city;
  - `transferChanged(90)` is stored unclamped and marks dirty.
- [X] T025 [US3] Implement in `workspace_controller.dart` the `_mutate` and `_updateLine` helpers and every route, point and city event handler of contracts/workspace-events.md (depends on T020).

## Phase 7: User Story 4 - Save with revision (P1)

- [X] T026 [P] [US4] Write `test/app/core/controller/workspace_save_test.dart`, covering US4 AS1–AS6:
  - the saving flag is true during the request and the error is cleared;
  - the revision goes 0 → 1, dirty becomes false and the toast appears;
  - 409 → error message, revision and dirty unchanged, saving false;
  - integrity 400 and schema 400 (transfer 90) messages;
  - the guard when not loaded or already saving;
  - an edit during the save keeps dirty true after success (clarified).
- [X] T027 [US4] Implement `_saveRequestedEvent` with `_dataVersion` tracking in `workspace_controller.dart`.

## Phase 8: User Story 5 - Export (P2)

- [X] T028 [P] [US5] Write `test/app/core/controller/workspace_export_test.dart`:
  - exporting the demo writes the file name `mekroo-network.json`;
  - the text equals a reference string, produced once with `JSON.stringify({version: 1, ...demo}, null, 2)` by Node from page.tsx's demo and stored in `test/fixtures/demo_export.json`;
  - unsaved edits are included, dirty is unchanged, and the repository is not called.
- [X] T029 [US5] Implement `_exportRequestedEvent` in `workspace_controller.dart`.

## Phase 9: User Story 6 - Navigation, selection & toast (P2)

- [X] T030 [P] [US6] Write `test/app/core/controller/workspace_navigation_test.dart`, covering US6 AS1–AS6:
  - `tabSelected`, `editOpened` and `backToRoutes` (add mode off);
  - `cityChanged` → first route or null, add off;
  - `searchChanged` → `visibleRoutes` for "A/6" and "شمال";
  - `routeSelected` → add off;
  - `currentRoute` is null for another city's route;
  - `cityRoutesViewed`;
  - the toast is cleared after 4 s with `fakeAsync`; a different message restarts the timer; the same message does not.
- [X] T031 [US6] Implement the navigation, selection and toast handlers (`_toast` with the timer) in `workspace_controller.dart`.

## Phase 10: Polish

- [X] T032 Run `dart format lib test` and `flutter analyze` until clean, then `flutter test` until all pass.
- [X] T033 Check that `flutter build web --release` still builds with the web download implementation. Record quickstart rows 1–7 under "Validation log" in `specs/002-network-data/quickstart.md`.

## Dependencies

- **Setup**: T001–T003 → T005–T007 → T008 (US2).
- **US7**: T009 → T010 → T011 → T012; T013 → T014.
- **US1**: T015, T016 → T017, T018 → T019 → T020 → T021.
- **US3 / US4 / US5 / US6**: each depends on T020.

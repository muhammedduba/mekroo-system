# Implementation Plan: Network Data & Workspace State

**Branch**: `002-network-data` | **Date**: 2026-10-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-network-data/spec.md`

## Summary

This phase ports the data layer and the `Home()` state machine of `page.tsx`:
- **Models**: Equatable models for city, point, route and network, with JSON identical to
  `network.example.json` (JS number formatting, original key order).
- **Calculations**: Haversine distance and the minutes formula.
- **Validator**: reproduces the Zod schema and the integrity checks of `route.ts`, with the
  same messages.
- **Data sources**: one `NetworkRepository` contract, implemented by
  `NetworkFakeRepository` (registered by default; in-memory store with server-identical
  revision, 409 and validation behavior) and `NetworkApiRepository` (over the 001
  `ApiProvider`).
- **Workspace**: a permanent `WorkspaceController` (Mekroo controller / event / state
  pattern) that owns the session state and exposes every original handler as an event.

UI side effects (toast, confirm dialog, file download) go through small injected services,
so all logic is unit-tested without a browser.

## Technical Context

**Language/Version**: Dart 3.13.3 / Flutter 3.47.4 (web)

**Primary Dependencies**: get, equatable, dartz, dio (via ApiProvider), uuid, package:web
(download, behind a conditional import), bot_toast (through the 001 toast).

**Storage**: in-memory only. The fake repository keeps the network and revision for the
session; the server is the real store.

**Testing**: flutter_test unit tests:
- the models, JSON round-trip and number formatting;
- the calculations against the original formulas;
- the validator (≥25 payloads);
- both repositories (the API one with the 001 fake HTTP adapter);
- the workspace (every event, with a fake messages service and a fake download service).

**Target Platform**: web. All code compiles on the VM for tests (no direct `dart:js_interop`
import outside the web implementation file).

**Project Type**: single Flutter web app (as 001).

**Performance Goals**:
- loading the demo source in under 1 s;
- the calculations are pure and O(points);
- a mutation copies only the changed route (structural sharing of the immutable lists).

**Constraints**:
- byte-identical export;
- no change to the data order;
- no network call outside the repositories.

**Scale/Scope**: up to 200 cities, 2000 routes and 1000 points per route (the server
limits).

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|---|---|---|
| I. UI Parity | No UI in this phase. The texts used (toasts, confirmations, errors) are 001 `AppStrings` keys. | PASS |
| II. Logic Parity | Every handler of `Home()` is ported with tests derived from the original. The two deviations (Arabic fallback messages, save race) are recorded in the spec with reasons. | PASS |
| III. Mekroo Architecture & Style | The workspace follows Mekroo's global controllers (`core/controller/<name>/…_controller.dart`, `_event.dart`, `_state.dart`). The data lives in `features/network/data/{models,repository}`, with the repository interface plus `…_fake_repository.dart` and `…_api_repository.dart` and `// TODO(backend):` markers. Registration is in `AppBindingsServices`, with an `Either<Failure,T>` API. | PASS |
| IV. Motion | Not applicable in this phase; the toast motion comes from 001. | PASS |
| V. Web-Native Feel | The native JSON download uses package:web (Blob plus an anchor). The dirty flag is exposed for the phase 003 leave warning. | PASS |
| VI. Arabic RTL First | All messages are `AppStrings` keys or Arabic server messages. | PASS |
| VII. Testing | Pure logic has unit tests, and the controller is tested against the fake repository. There are no screens in this phase. | PASS |

**Post-design re-check**: PASS. The services are injected, so the controller has no
`BuildContext` and no direct UI call.

## Project Structure

### Documentation (this feature)

```text
specs/002-network-data/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── network-json.md        # JSON shape, key order, number formatting
│   ├── network-repository.md  # load/save contract + fake/API behavior + validator messages
│   └── workspace-events.md    # every WorkspaceEvent ↔ page.tsx handler, effects
└── tasks.md
```

### Source Code

```text
lib/app/
├── configs/
│   ├── enums/            # route_status_enum.dart, workspace_tab_enum.dart
│   ├── extensions/       # app_json_number_extension.dart (JS number formatting)
│   └── utils/            # app_geo_util.dart (Haversine)
├── core/
│   ├── controller/workspace/   # workspace_controller.dart, workspace_event.dart, workspace_state.dart
│   └── services/
│       ├── app_bindings_services.dart                 # + repository, services, permanent workspace
│       ├── messages/app_messages_service.dart          # toast + confirm (real impl uses 001 toast/dialog)
│       └── download/app_file_download_service.dart     # interface + conditional web/stub impls
│           ├── app_file_download_service_web.dart
│           └── app_file_download_service_stub.dart
└── features/network/data/
    ├── models/           # city_model.dart, route_point_model.dart, route_line_model.dart, network_model.dart,
    │                     # network_snapshot_model.dart, network_demo_data.dart
    └── repository/       # network_repository.dart, network_fake_repository.dart, network_api_repository.dart,
                          # network_validator.dart
test/app/
├── features/network/     # models_json_test, route_math_test, network_validator_test,
│                         # network_fake_repository_test, network_api_repository_test
├── core/controller/      # workspace_load_test, workspace_routes_test, workspace_points_test,
│                         # workspace_cities_test, workspace_save_test, workspace_export_test, workspace_toast_test
└── helpers/              # fake_messages_service.dart, fake_download_service.dart
```

**Structure Decision**:
- **Workspace location**: the workspace is app-wide like Mekroo's `NetworkController`, so it
  lives in `core/controller/workspace/`.
- **Data location**: the network data is a feature-level data module, as in Mekroo's
  `features/home/data`. The screens of 004–008 will be features beside it (`dashboard`,
  `routes`, `cities`, `settings`) that all read the workspace.

## Complexity Tracking

| Item | Why needed | Simpler alternative rejected because |
|---|---|---|
| Conditional import for the download service | package:web cannot compile on the VM where the unit tests run | Importing package:web directly would make every workspace test fail to compile |
| Injected `AppMessagesService` instead of calling `showToast` / `showAlertDialog` directly (Mekroo calls toasts directly) | The controller must ask for confirmation and await the answer without a `BuildContext`, and tests must observe toasts | Direct calls need a widget tree and a BotToast overlay in every unit test |

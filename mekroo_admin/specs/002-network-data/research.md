# Research: Network Data & Workspace State

## R1. Models and numbers

- **Decision**:
  - The models are immutable Equatable classes with `copyWith`, `fromJson` and `toJson`:
    `CityModel`, `RoutePointModel`, `RouteLineModel` and `NetworkModel`. Status is a
    `RouteStatusEnum` (`draft` / `active`, serialized as its name).
  - Numbers are stored as `double`.
  - `toJson` writes them through `AppJsonNumberExtension.toJsonNumber`. It returns an `int`
    when the value is integral and finite (and −0 becomes 0, as `JSON.stringify(-0)` gives
    `0`); otherwise it returns the double.
  - Each `toJson` map literal lists the keys in the original order:
    - city: `id, name, lat, lng`;
    - point: `id, name, lat, lng, stop`;
    - route: `id, cityId, name, code, color, status, speed, nodes`;
    - network: `cities, routes, transfer`.
- **Rationale**: Dart's `jsonEncode(20.0)` gives `20.0`, while JS gives `20`. Integral
  doubles must therefore become ints for byte-identical export and round-trip (FR-002,
  SC-001, SC-006).
- **Pretty print**: `JsonEncoder.withIndent('  ')` produces the same layout as
  `JSON.stringify(v, null, 2)`:
  - `"key": value` with one space;
  - empty arrays as `[]`;
  - no escaping of non-ASCII characters.

  A test pins this against a reference string.
- **Alternatives**: keep JSON numbers as `num`. Rejected: values edited in the UI arrive as
  doubles, so the formatting problem would remain.

## R2. Calculations

- **Decision**:
  - `AppGeoUtil.haversineKm(lat1, lng1, lat2, lng2)` uses R = `AppConstants.earthRadiusKm`.
    It is a literal port of `km()`: `2R·asin(√(sin²(Δφ/2) + cos φ1 cos φ2 sin²(Δλ/2)))`.
  - `RouteLineModel` has the derived getters `distanceKm` (sum over consecutive points) and
    `minutes` (`(distanceKm / speed * 60 + Σstop).ceil()`).
  - `AppGeoUtil.formatKm(km)` uses `toStringAsFixed(1)`. Dart and V8 share the same
    double-conversion algorithm, so ties round the same way. Tests cover 0.05, 0.25, 8.35 and
    4.857.
- **Rationale**: the derived getters follow Mekroo's model and state style. The math is
  isolated so that it can be tested (SC-002).

## R3. Validator

- **Decision**: `NetworkValidator.validate(Map<String, dynamic> body)` works on the raw JSON
  request body (like Zod on `req.json()`) and returns
  `NetworkValidationEnum { valid, invalidFields, invalidIntegrity }`.
  - **Schema pass**: it checks types (`String` / `num` / `int` / `List` / `Map`) and the
    ranges, lengths, regex and enums of FR-006. Any violation gives `invalidFields`. `NaN`
    and infinities fail, because JSON cannot carry them and Zod's min/max reject them. Extra
    keys are ignored (Zod strips them).
  - **Integrity pass**: duplicate city ids, duplicate route ids, a missing cityId, or an
    active route with fewer than 2 nodes give `invalidIntegrity`.
  - String lengths use UTF-16 code units, which is what Zod's `max` counts.
- **Rationale**: the fake repository must answer exactly like the server (FR-008, SC-004).
  Validating the encoded map also catches encoding bugs.

## R4. Repository contract

- **Decision** (Mekroo style, `Future<Either<Failure, T>>`):

  ```dart
  abstract class NetworkRepository {
    Future<Either<Failure, NetworkSnapshotModel>> getNetwork();     // {data?, revision}
    Future<Either<Failure, int>> saveNetwork(NetworkModel data, int revision);
  }
  ```

  - **`NetworkFakeRepository`**:
    - starts with `_stored = null` and `_revision = 0`, with a latency of
      `AppConstants.duration300`;
    - `saveNetwork` validates `{data: data.toJson(), revision}` and maps the result to
      `BadRequestFailure` with the right message;
    - it then applies the `route.ts` revision rule (insert when the revision is 0 and nothing
      is stored, update when the revisions are equal), and otherwise returns
      `ConflictFailure`;
    - debug switches: `simulateConflict`, `failure` (a `Failure` returned by the next calls)
      and `seed(NetworkModel, revision)`.
  - **`NetworkApiRepository`**: `ApiProvider.get` / `put` on `AppUrls.network`, bridged to
    `Either` with a `Completer`. It parses `data` with `NetworkModel.fromJson` when it is not
    null; a malformed body gives `UnknownFailure`.
  - **Registration**: `Get.lazyPut<NetworkRepository>(() => NetworkFakeRepository(), fenix: true)`
    with `// TODO(backend): register NetworkApiRepository when /api/network is deployed.`
- **Load message**: when GET fails with a failure whose message is empty, the workspace
  uses "تعذر تحميل البيانات" (`AppStrings.loadFailed`), matching
  `j.error || 'تعذر تحميل البيانات'`.

## R5. Workspace controller

- **Decision**:
  - `WorkspaceController extends GetxController`. It is constructed with
    `NetworkRepository`, `AppMessagesService`, `AppFileDownloadService` and a
    `String Function() newId` (default: uuid v4), and registered `permanent: true`.
  - `onReady` dispatches `WorkspaceEvent.started()` (load).
  - `state` is a `WorkspaceState` (Equatable, `defaultObj()` = demo data and the
    original initial values) held in `.obs`.
  - **Derived getters on the state**: `currentCity`, `currentRoute`, `visibleRoutes`
    (`'${name} ${code}'.contains(search)`), `canSave` (loaded and not saving).
  - **Events**: there is one sealed `WorkspaceEvent` with a factory per original handler (see
    contracts/workspace-events.md), handled by the single `on({required WorkspaceEvent event})`
    dispatcher with `_xxxEvent` private handlers.
  - **Mutations**: `_mutate(NetworkModel Function(NetworkModel))` sets the data, sets dirty,
    and increments a private `_dataVersion`. `_updateLine(...)` maps over the routes whose id
    equals `currentRoute?.id`; when there is no current route, nothing changes but the
    workspace is still dirty, as in the original.
  - **Save race** (clarified): `_save` keeps `versionAtStart`. On success it sets
    `dirty = _dataVersion != versionAtStart`.
  - **Toast**: `_toast(message)`:
    - ignores a message equal to the current non-empty toast;
    - otherwise sets `state.toast`, calls `messages.toast(message)`, and (re)starts a 4 s
      `Timer` that clears it.

    The timer is cancelled in `onClose`.
  - **Confirm**: `await messages.confirm(question)`, then the mutation runs only on `true`.
- **Rationale**: this ports the original one to one, stays testable, and keeps the Mekroo
  shape.

## R6. Services

- **`AppMessagesService`** (`core/services/messages/`):
  - `void toast(String message)` and `Future<bool> confirm(String question)`;
  - the default implementation calls the 001 `showToast` and `showAlertDialog` with the
    router's navigator context (`Get.find<AppPages>().navigatorKey.currentContext`);
  - the tests use a fake that records toasts and answers confirms from a queue.
- **`AppFileDownloadService`** (`core/services/download/`):
  - `void downloadText({required String fileName, required String text, String mimeType = 'application/json'})`;
  - the web implementation creates a `Blob`, an object URL and an `<a download>`, clicks it,
    and revokes the URL, exactly like `exportData`;
  - the stub (VM) implementation throws `UnsupportedError`;
  - it is selected by `import 'app_file_download_service_stub.dart' if (dart.library.js_interop) 'app_file_download_service_web.dart';`.

## R7. IDs

- **Decision**: use `const Uuid().v4()` (uuid package) for new cities, routes and points,
  like `crypto.randomUUID()`. It is injectable in the workspace for deterministic tests.

## R8. Tabs

- **Decision**: `WorkspaceTabEnum { dashboard, routes, edit, cities, settings }`. Phase 003
  maps each one to a route path.

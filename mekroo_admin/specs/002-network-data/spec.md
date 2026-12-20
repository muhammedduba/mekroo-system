# Feature Specification: Network Data & Workspace State

**Feature Branch**: `002-network-data`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Network data layer and global workspace state. Models CityModel, RoutePointModel (id, name, lat, lng, stop), RouteLineModel (id, cityId, name, code, color, status draft|active, speed, nodes) and NetworkModel (cities, routes, transfer) with JSON identical to reference/web/docs/network.example.json. Route calculations: distanceKm (Haversine, R=6371) and minutes = ceil(km/speed*60 + sum(stop)). Validation mirroring the Zod schema and checks in reference/web/app/api/network/route.ts. NetworkRepository (getNetwork → {data?, revision}; saveNetwork(data, revision) → new revision) with NetworkFakeRepository (demo data from page.tsx, in-memory revision, can simulate 409) registered by default and NetworkApiRepository over ApiProvider using GET/PUT /api/network with typed failures for 400/401/403/409 and the server's Arabic {error} message. A permanent WorkspaceController that ports the Home() state of page.tsx one-to-one: data, revision, loaded, error, dirty, saving, current tab, cityId, selected route, search, add mode, focus, toast; mutate/updateLine/reorder/save/export semantics exactly as page.tsx (fallback to demo when GET returns data null; select first city and route after load)."

## Context

The original admin keeps the whole network in one page component (`Home()` in
`reference/web/app/page.tsx`):
- it loads the network once;
- it edits it in memory;
- it saves the full snapshot with a revision number.

This phase ports that data and behavior with **no visual change** (Constitution II). It covers:
- the network data and its exact JSON;
- the route distance and time calculations;
- the server's validation rules;
- loading and saving through a swappable data source;
- one app-wide workspace state that reproduces **every** state transition of `Home()`.

Screens arrive in phases 003–008. They only display this state and send it user actions, so
all the behavior rules live here and are tested once.

Users: the network administrator, through the screens of later phases. The developers of
phases 003–008 consume the workspace.

## Clarifications

### Session 2026-10-22

- Q: When the admin edits during a save, the original marks everything saved even though the
  latest edit was not sent. What should happen? → A: The workspace stays unsaved (dirty) if
  the data changed while the save was running. This is an intentional, documented deviation
  that prevents silent data loss; the next save sends the edit.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The network loads like the original (Priority: P1)

When the admin opens the app, the network is loaded once. The result depends on the server:
- **Saved network**: its cities and routes become the working data, the first city and the
  first route are selected, and its revision is remembered.
- **No saved network yet**: the built-in demo network (2 cities, routes A/1 and A/6) stays as
  the working data, and the revision is 0. The UI later shows "نسخة أولية" and the sample
  banner.
- **Load fails**: the error message is kept, saving stays disabled, and the demo data stays
  visible.

**Why this priority**: every screen depends on loaded data. Without it nothing can be shown.

**Independent Test**: with the default demo data source and a source preloaded with a saved
network, start the workspace and inspect its state. Then make the source fail with a 401 and
start the workspace again.

**Acceptance Scenarios**:

1. **Given** the data source returns `{data: null, revision: 0}`, **When** the workspace
   loads, **Then**:
   - the data equals the demo network of `page.tsx`;
   - the revision is 0 and the workspace is loaded;
   - the selection stays the demo default (city `aleppo`, route `a1`);
   - there is no error.
2. **Given** the source returns a saved network with revision 5, **When** loading finishes,
   **Then**:
   - the data is that network;
   - the selected city is its first city and the selected route is its first route overall;
   - the revision is 5 and the workspace is loaded.
3. **Given** the source answers 401 with `{error: "يرجى تسجيل الدخول"}`, **When** loading
   finishes, **Then**:
   - the error is "يرجى تسجيل الدخول";
   - the workspace is not loaded, which keeps saving disabled and shows the sign-in link
     later;
   - the data is still the demo network.
4. **Given** the source fails without an error message, **When** loading finishes, **Then**
   the error is "تعذر تحميل البيانات".

---

### User Story 2 - Route distance and time are identical to the original (Priority: P1)

Every displayed distance and estimated time is computed exactly as the original:
- distance = the sum of great-circle (Haversine, Earth radius 6371 km) distances between
  consecutive points, from the origin to the destination;
- minutes = `ceil(distanceKm / speed × 60 + Σ stop)`.

**Why this priority**: the dashboard, the route list, the summary, the map bar and the
preview all display these numbers. Any drift breaks parity.

**Independent Test**: compute both values for the demo routes and for edge inputs, and
compare them with the original formulas.

**Acceptance Scenarios**:

1. **Given** demo route A/1 (7 points, speed 20, stop 0.5 each), **Then** its distance is
   8.3035… km (shown as "8.3") and its time is 29 minutes.
2. **Given** demo route A/6 (4 points, speed 18), **Then** its distance shows as "4.9" km and
   its time is 19 minutes.
3. **Given** a route with 0 or 1 point, **Then** its distance is 0 and its time is
   `ceil(Σ stop)`; with no points the time is 0.

---

### User Story 3 - Edits stay in memory and mark the workspace dirty (Priority: P1)

Every change the admin makes updates the working network in memory and marks it as unsaved
("dirty"). The edits are applied with the original's exact rules:
- **Route fields**: name, code, color, speed (clamped 1–120) and status.
- **Activation**: activating a route with fewer than 2 points is refused, with the toast
  "أضف نقطتين على الأقل لتفعيل المسار".
- **Points**: adding a point at the end, named "نقطة n" with stop 0.5; moving a point; renaming
  it; editing lat (−85..85), lng (−180..180) or stop (0..60).
- **Point deletion**: when it leaves fewer than 2 points, the route goes back to draft.
- **Reordering**: "move up" swaps the point with the next index.
- **Route creation and deletion**.
- **Cities**: adding, renaming, editing the center (clamped), and deleting with the guards
  "احذف مسارات المدينة أولًا" and "يجب الإبقاء على مدينة واحدة".
- **Transfer time**: stored as typed, with no clamp, exactly like the original.

**Why this priority**: this is the core of the admin. Logic Parity is NON-NEGOTIABLE.

**Independent Test**: dispatch each action on a known network and compare the resulting data,
selection, dirty flag and toast with the original `page.tsx` handlers.

**Acceptance Scenarios**:

1. **Given** route a1 is selected, **When** its speed is set to 500, **Then** its speed is 120
   and the workspace is dirty.
2. **Given** a route with 1 point, **When** activation is requested, **Then** the status stays
   draft, the toast is "أضف نقطتين على الأقل لتفعيل المسار", and the data is unchanged.
3. **Given** an active route with exactly 2 points, **When** one point is deleted, **Then** 1
   point remains and the status is draft.
4. **Given** points [A, B, C] (A is the origin), **When** A is "moved up", **Then** the order
   is [B, A, C]. **When** C is "moved up", **Then** nothing changes.
5. **Given** a route with 7 points and add mode on, **When** the map adds a point at (36.2,
   37.1), **Then**:
   - an 8th point "نقطة 8" is appended at that position with stop 0.5;
   - it has a new unique id;
   - the workspace is dirty.
6. **Given** a city that has routes, **When** its deletion is requested, **Then** nothing is
   deleted and the toast is "احذف مسارات المدينة أولًا".
   - **Given** it is the only city, the toast is "يجب الإبقاء على مدينة واحدة".
   - Otherwise the admin is asked "حذف المدينة؟", and the city is removed only if they
     confirm.
7. **Given** a route is selected, **When** its deletion is confirmed ("حذف هذا المسار وجميع
   نقاطه؟"), **Then** the route is removed and no route is selected. When the admin declines,
   nothing changes.
8. **Given** the routes screen, **When** a new route "دائري جنوبي" with code " A/2 " is created,
   **Then**:
   - it is added to the current city with code "A/2", color #34a853, status draft, speed 20
     and no points;
   - it becomes selected and the search is cleared;
   - add mode turns on and the edit screen opens.
9. **Given** the cities screen, **When** a city "حمص" is created with lat 34.73 and lng 36.71,
   **Then** it is appended and becomes the current city.

---

### User Story 4 - Saving the whole network with revision protection (Priority: P1)

Saving sends the full current network with the revision it was loaded or last saved with:
- **Success**: the new revision is stored, the workspace is no longer dirty, and the toast
  "تم حفظ شبكة المسارات بنجاح" appears.
- **Failure**: the server's Arabic message becomes the error. A 409 conflict gives
  "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ."

**Why this priority**: data must reach the server safely. The revision check prevents
silently overwriting work saved in another window.

**Independent Test**: save through the demo data source on a fresh store (revision 0 → 1),
again (1 → 2), and with a simulated conflict (409). Then save invalid data (400).

**Acceptance Scenarios**:

1. **Given** an edit made while a save is running, **When** the save succeeds, **Then** the
   revision is updated, the workspace stays dirty and the toast still appears.
2. **Given** a dirty workspace with revision 0 and an empty store, **When** saving, **Then**:
   - saving is true while the request runs, and the error is cleared at the start;
   - the revision becomes 1 and the workspace is no longer dirty;
   - the toast is "تم حفظ شبكة المسارات بنجاح".
3. **Given** another window has saved since (the stored revision differs), **When** saving,
   **Then**:
   - the error is "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.";
   - the revision and the dirty flag are unchanged, and saving returns to false.
4. **Given** an active route with fewer than 2 points, or a route whose city does not exist,
   **When** saving, **Then** the error is "تحقق من المدن ونقاط المسارات النشطة".
5. **Given** a field out of range (for example transfer 90, typed in the settings field the
   original does not clamp), **When** saving, **Then** the error is "تعذر حفظ البيانات، تحقق
   من الحقول وأعد المحاولة".
6. **Given** the workspace is not loaded, or a save is already running, **When** a save is
   requested, **Then** nothing is sent.

---

### User Story 5 - Export the network file exactly like the original (Priority: P2)

Export downloads `mekroo-network.json`: the current network, including unsaved edits,
wrapped as `{version: 1, cities, routes, transfer}` and pretty-printed with 2-space
indentation. The file is byte-identical to what the original produces for the same data.

**Why this priority**: the export feeds the mobile app and backups. It is used from the
header and from the settings.

**Independent Test**: export the demo network and compare the text with
`JSON.stringify({version: 1, ...demo}, null, 2)`, including the number formatting (20 not
20.0, 0.5, 36.2087).

**Acceptance Scenarios**:

1. **Given** the demo network, **When** it is exported, **Then** the file name is
   `mekroo-network.json`. The content starts with `{\n  "version": 1,\n  "cities": [`, has the
   keys in the original order, and writes integral numbers without a decimal part.
2. **Given** unsaved edits, **When** exporting, **Then** the edits are included, the workspace
   stays dirty, and nothing is sent to the server.

---

### User Story 6 - Navigation and selection state (Priority: P2)

The workspace keeps the screen-related state of the original:
- the current tab: dashboard, routes, edit, cities or settings;
- the current city and the selected route;
- the search text;
- add mode;
- the map focus counter;
- the toast.

The derived values follow the same rules as the original:
- **Current city**: the city with the selected id, or the first city.
- **Current route**: the selected route, but only if it belongs to the current city.
- **Visible routes**: the current city's routes whose "name code" text contains the search.

**Why this priority**: every screen reads these values. Getting them right once keeps the
screens simple.

**Independent Test**: dispatch navigation and selection actions and check the derived current
city, current route and visible routes.

**Acceptance Scenarios**:

1. **Given** the routes screen, **When** the city changes to damascus, **Then**:
   - the selected route becomes damascus's first route, or none;
   - add mode turns off.
2. **Given** the search "A/6" on aleppo, **Then** the visible routes are only "باص القلعة".
   **Given** the search "شمال", **Then** they are only "دائري شمالي".
3. **Given** a selected route of another city (for example after loading), **Then** the
   current route is none.
4. **Given** the edit screen, **When** the admin goes back to the routes, **Then** the tab is
   routes and add mode is off. Opening the edit screen also turns add mode off.
5. **Given** the cities screen, **When** "عرض المسارات" is used on a city, **Then**:
   - that city becomes current;
   - its first route is selected, or none;
   - the tab becomes routes.
6. **Given** a toast is set, **When** 4 seconds pass, **Then** it is cleared. Setting a
   different message restarts the 4 seconds.

---

### User Story 7 - Swappable data source (Priority: P3)

The app ships with an in-browser demo data source that behaves like the original server:
- it starts empty: no saved network, revision 0;
- it validates like the server;
- it keeps the revision in memory;
- it can simulate a conflict or a sign-in error.

An HTTP data source talks to `GET/PUT /api/network` with the same contract. Switching between
them is a one-line change in the dependency setup, marked for the backend team.

**Why this priority**: the backend is not ready yet. The demo source lets every phase run
without it, and the HTTP source is ready for later.

**Independent Test**: run the same load and save scenarios against both sources. The HTTP one
runs against a canned HTTP layer.

**Acceptance Scenarios**:

1. **Given** the HTTP source and a server answering 200
   `{data: {...}, revision: 3}`, **When** loading, **Then** the same state results as with the
   demo source holding that network.
2. **Given** the HTTP source and a 403 `{error: "طلب غير مسموح"}` on save, **Then** the error
   is "طلب غير مسموح".

### Edge Cases

- **Empty saved network**: `{cities: [], routes: []}` loads fine. The current city is
  then none, and screens must handle the absence (as in the original, the routes area is
  hidden).
- **First route belongs to another city**: after loading, the selected route is the first
  route overall even if it is in another city. The current route is then none until the admin
  picks one, exactly like the original.
- **Deleting the current city**: removing a city that is current (possible only when it has no
  routes and is not the last) leaves the selection pointing to it. The current city then falls
  back to the first city.
- **Edits while saving** (clarified 2026-10-22): the network sent is the snapshot taken when
  the save started. On success the revision is updated, and the workspace stays dirty if the
  data changed during the request, so the edit is kept for the next save.

  This is an intentional deviation. Reason: the original marks it clean and the edit can be
  lost on leaving.
  - With no edit during the request, the behavior is identical to the original.
- **Reorder out of range**: moving the last point up or the first point down is ignored. In
  the UI these buttons are disabled, as in the original.
- **Number fields**: clamping uses the shared number-field rule from 001. A value that cannot
  be parsed never reaches the data.
- **Duplicate ids**: new ids are random UUIDs, as in the original. The server and the demo
  source reject duplicate city or route ids with "تحقق من المدن ونقاط المسارات النشطة".
- **A load response that is not JSON**: this gives the generic error "تعذر تحميل البيانات".
  The original would show the browser's parse message. This is a recorded deviation for a
  readable Arabic message.
- **Saving with an error but no message**: the original shows nothing, because its error is
  an empty string. Here the typed-failure fallback text is shown, for consistency with 001.
  This is recorded as a deviation.
- **Same toast twice**: setting the same message while it is visible does not restart its
  4 s, as in the original.
- **Transfer**: it is not clamped when edited, as in the original. An out-of-range value is
  rejected at save (400).
- **Modal inputs**: in the original, the creation modals validate their inputs with the
  browser form before submitting:
  - name required, at most 100 characters;
  - code required, at most 20;
  - city lat −85..85 and lng −180..180, required.

  That validation belongs to the modal screens (phases 006 and 008). The workspace creation
  actions receive already-valid values; they only trim the name and code and ignore an
  empty name, as the original handler does. A code made only of spaces passes the form,
  becomes empty after trimming, and is then rejected by the server at save, exactly as in
  the original.

## Requirements *(mandatory)*

### Functional Requirements

**Data & JSON**

- **FR-001**: The network data MUST be represented as follows:
  - **cities**: id, name, lat, lng;
  - **routes**: id, cityId, name, code, color `#rrggbb`, status `draft`|`active`, speed, and
    ordered nodes;
  - **points**: id, name, lat, lng, stop;
  - **transfer**: minutes.

  `nodes[0]` is the origin and the last node is the destination. The stored order is the
  travel order and is never reversed for display.
- **FR-002**: Reading `network.example.json` and writing it back MUST produce the same JSON
  value: same keys, same key order and same numbers. Integral numbers are written without a
  decimal part (`20`, not `20.0`), as JavaScript does.
- **FR-003**: The demo network MUST equal the `demo` constant of `page.tsx`, value for value:
  - cities: aleppo and damascus;
  - routes: a1 "دائري شمالي" (A/1, #34a853, speed 20, 7 points p0–p6) and a6 "باص القلعة"
    (A/6, #32ade6, speed 18, 4 points q0–q3);
  - every stop is 0.5 and transfer is 3.

**Calculations**

- **FR-004**: The route distance MUST be the Haversine sum with R = 6371 km over consecutive
  points. Route minutes MUST be `ceil(km / speed × 60 + Σ stop)`.
- **FR-005**: Display formatting MUST be provided as in the original: km with one decimal
  (`toFixed(1)` semantics). Minutes are integers.

**Validation (server parity)**

- **FR-006**: A validator MUST reproduce the server rules of `route.ts`, with the same order
  and the same messages:
  1. **Schema** (any failure gives 400 "تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة"):
     - revision: integer ≥ 0;
     - cities: at most 200; name 1–100 characters; lat −85..85; lng −180..180;
     - routes: at most 2000; name 1–100; code 1–20; color matching `^#[0-9a-f]{6}$` (case
       insensitive); status draft|active; speed 1..120; nodes: at most 1000;
     - points: name at most 100 characters (no minimum); lat −85..85; lng −180..180;
       stop 0..60;
     - transfer: 0..60.
  2. **Integrity** (gives 400 "تحقق من المدن ونقاط المسارات النشطة"):
     - city ids are unique, and route ids are unique;
     - every route's city exists;
     - every active route has at least 2 points.

**Data sources**

- **FR-007**: A network data source MUST offer two operations:
  - **load**: returns the optional saved network and its revision;
  - **save**: takes a network and a revision, and returns the new revision or a typed
    failure carrying the Arabic message.
- **FR-008**: The demo data source, registered by default, MUST:
  - start with no saved network (revision 0);
  - validate saves with FR-006;
  - accept a save when its revision is 0 and nothing is stored yet, or when its revision
    equals the stored one; the stored revision then becomes revision + 1;
  - answer 409 "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ." otherwise;
  - offer test and demo switches to simulate a conflict and a 401 or 403;
  - keep everything in memory, so a page reload starts empty again;
  - answer with a short artificial latency so that saving states are visible.
- **FR-009**: The HTTP data source MUST:
  - use `GET /api/network` and `PUT /api/network` with body `{data, revision}`;
  - map responses through the 001 typed failures (400, 401, 403, 409, 5xx, network errors);
  - keep the server's Arabic `error` message;
  - be marked for the backend team as the source to register when the server is ready.

**Workspace state (port of `Home()`)**

- **FR-010**: One app-wide workspace MUST hold:
  - the data (initially the demo network) and the revision (0);
  - loaded (false), error (empty), dirty (false) and saving (false);
  - tab (dashboard), cityId (`aleppo`) and selected route (`a1`);
  - search (empty), add mode (false), focus (0) and toast (empty).

  It lives for the whole session.
- **FR-011**: Loading MUST happen once at start, with the US1 rules. After loading data,
  the city becomes the first city and the selected route becomes the first route.
- **FR-012**: The derived values MUST be exposed: current city, current route and visible
  routes, using the US6 rules.
- **FR-013**: Each action of the original MUST be available with identical effects:

  | Action | Effect |
  |---|---|
  | select tab | tab = id |
  | open the edit screen | tab = edit, add off |
  | back to routes | tab = routes, add off |
  | change city in the toolbar | city = id, selected = that city's first route or none, add off |
  | set search | search = text |
  | select a route card | selected = id, add off |
  | toggle add mode | add = !add |
  | add a point from the map | only if a current route exists |
  | move a point from the map | only if a current route exists |
  | update a route field | name / code / color / speed (clamped 1..120) |
  | change status | activation guard with toast |
  | delete a route | with confirmation, then selected = none |
  | rename / delete a point | point deletion demotes the route below 2 points |
  | reorder points | up = index + 1 |
  | edit a point's lat / lng / stop | clamped |
  | create a route | US3-AS8 |
  | create a city | US3-AS9 |
  | rename a city | name = text |
  | set a city center | lat / lng clamped |
  | view a city's routes | US6-AS5 |
  | delete a city | guards + confirmation |
  | set transfer | not clamped |
  | save | US4 |
  | export | US5 |

  Every data change marks the workspace dirty. This includes a route-field update when no
  route is current: the original marks it dirty even though nothing changes.
- **FR-014**: Confirmations ("حذف هذا المسار وجميع نقاطه؟", "حذف المدينة؟") MUST be asked
  through the in-app confirmation dialog of 001. A decline leaves everything unchanged.
- **FR-015**: Toasts MUST behave as follows:
  - setting a toast shows it through the 001 toast;
  - it is cleared after 4 s;
  - a different message restarts the timer, and the same message does not.
- **FR-016**: Export MUST build the exact original text (US5) and hand it to the browser as a
  file download named `mekroo-network.json`. Nothing is sent to the server, and the dirty
  flag does not change.
- **FR-017**: The workspace and the data sources MUST be testable without a browser. Every
  action of FR-013 MUST have a unit test against the demo data source, and the expected
  values are derived from the original handlers.

### Key Entities

- **City**: a map center for routes.
  - Fields: id (unique), name (1–100), lat (−85..85), lng (−180..180).
- **Route point**: a stop on a route.
  - Fields: id, name (≤100), lat, lng, stop minutes (0..60, fractional allowed).
  - Its position in the route gives its role: origin (first), destination (last) or a stop
    in between.
- **Route line**: a transport line in one city.
  - Fields: id (unique), cityId (an existing city), name (1–100), code (1–20), color
    `#rrggbb`, status draft or active (active requires ≥2 points), speed km/h (1..120),
    ordered points (≤1000).
- **Network**: cities (≤200), routes (≤2000) and transfer minutes (0..60). It is saved as one
  snapshot with a revision.
- **Network snapshot**: the optional network plus its revision, as returned by load.
- **Workspace**: the session state of FR-010 plus the derived values of FR-012.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `network.example.json` round-trips with 100% identical JSON text (after
  formatting both with 2-space indentation).
- **SC-002**: Distance and minutes equal the original formulas for the demo routes (A/1:
  8.3 km and 29 min; A/6: 4.9 km and 19 min) and for at least 10 generated routes, within
  1e-9 km.
- **SC-003**: Every action in the FR-013 table has automated tests. The resulting data, selection,
  dirty flag and toast match the original handler for each.
- **SC-004**: The validator gives the server's verdict and message for at least 25 valid and
  invalid payloads, covering every rule in FR-006.
- **SC-005**: The demo data source passes the save sequence:
  1. the first save gives revision 1;
  2. a second save gives revision 2;
  3. a stale revision gives 409 with the Arabic message.
- **SC-006**: The exported text for the demo network is byte-identical to the original
  `JSON.stringify({version: 1, ...demo}, null, 2)` output.
- **SC-007**: Loading through the demo source completes and shows the data within 1 second.
  A save shows its saving state for at least one frame.

## Assumptions

- **Demo data source**: the source registered by default starts empty, like a fresh server.
  The demo network is therefore what the admin sees until the first save, which matches the
  first-run experience of the original. The docs flag this fallback as illustrative; it is
  kept and marked for the backend team.
- **No browser storage**: the demo source does not persist across reloads. The original
  stores nothing in the browser either.
- **Overlays stay in the UI**: the phone preview and the open/closed state of the modals are
  UI state and belong to the screens of phases 006–008. Every data effect of the modals is a
  workspace action (create a route, create a city).
- **Leave-page warning**: the browser warning when leaving with unsaved changes is wired in
  phase 003, from this workspace's dirty flag.
- **The tab is the source of truth for now**: phase 003 maps each tab to its own URL and keeps
  them in sync.
- **The focus counter**: it is kept for parity. The original never changes it after start,
  and the map re-centers on city changes.

## Out of Scope

- Any screen, banner, header or button: phases 003–008.
- Authentication flows: the sign-in link only appears in phase 003, and 401 handling is
  limited to showing the server message.

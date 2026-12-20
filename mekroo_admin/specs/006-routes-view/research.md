# Research: Routes Screen

Each item gives the decision, why it was chosen, and what was rejected.

## R1. Feature structure

**Decision**: the screen is built in two places.

**`features/routes/list/design/`** (the screen):
- `controller/routes_controller`, `routes_event`, `routes_state`;
- `page/routes_page.dart`;
- `page/views/`: toolbar, route list, route card, summary, new-route dialog.

**`features/routes/shared/design/views/`** (what phase 007 reuses):
- `route_map_area_view.dart`: the map in its `.map-area`, plus the `.map-bottom` bar;
- `route_bus_view.dart`: the tinted `.route-bus` box;
- `route_preview_view.dart`: the phone preview dialog;
- `route_map_scene.dart`: city + route → `AppMapScene`.

**Why**: the screen keeps Mekroo's `features/<f>/<sub>/design` layout. The map area and preview
are shared by both route screens, so they live once in a `shared` sub-feature, the same way
`network` holds the shared models.

**Rejected**: putting the shared views in `configs/layouts` (they depend on the route models);
duplicating them in phase 007.

## R2. Controller and state

**Decision**: `RoutesController(WorkspaceController, AppMapCameraService)`, following the Mekroo
regions.

`RoutesState` holds what the screen reads, derived from the workspace with the phase 002
getters:
- `city`, `cities`;
- `routes` (`visibleRoutes`);
- `route` (`currentRoute`);
- `search`.

A worker refreshes the state on every workspace change. Equatable makes unrelated changes (toast,
saving) a no-op for the views.

Events and what they send to the workspace:
- `cityChanged` → `cityChanged`;
- `searchChanged` → `searchChanged`;
- `routeSelected` → `routeSelected`;
- `routeCreated(name, code)` → `routeCreated`;
- `editPressed` → `editOpened`;
- `cameraChanged(center, zoom)` goes to the camera memory (R6).

**Why**: same pattern as the dashboard (phase 004). The rules stay in the tested workspace.

## R3. The three panes

**Decision**: the phase 004 `AppEqualHeightRowLayout` gains:
- **tracks**: `AppGridTrack.fixed(px)` and `AppGridTrack.fr(n, min:)`. The `fr` tracks share what
  the fixed tracks and gaps leave, and never go under their `min` (`minmax(280px, 1fr)`).
- **`minHeight`**: the `.editor` minimum, less its 2 px border, which the row reaches as in CSS
  grid stretch.

The dashboard moves to `tracks` (13fr / 10fr), which keeps the same result.

Layout per width:
- **Above 1000**: one row of 3 tracks.
- **≤1000**: a row of 2 tracks (list, map), then the summary full width.
- **≤650**: a column.

**Rejected**: `IntrinsicHeight`, which throws on the map and on the scrolling summary.

## R4. Map pane, bottom bar and summary height

- **Map pane**: the map must fill the pane above the bar. In the measuring pass (unbounded
  height) it must report its own minimum. A plain `Column` + `Expanded` throws under unbounded
  height. A new `AppFillColumnLayout` (body + footer) solves it:
  - with a bounded height, the body gets what is left after the footer;
  - without one, the body takes its natural size (the map's minimum).

  The map element stays the same between passes, so it never remounts.
- **Summary height**: the summary pane is `min(row height, 750)` with its own scroll, through a
  `LayoutBuilder` + `SizedBox` + `ConstrainedBox(maxHeight)`. This is CSS
  `align-self:stretch; max-height:750px; overflow-y:auto`.
- **≤650 map area** (deviation D4): `max(500, 440 + bar)` instead of a 500 px box with a small
  overflow.

## R5. Route cards

**Decision**: each card is an `AppPressableLayout` (pointer, focus ring, Enter / Space) around an
`AnimatedContainer`:
- the background and border animate between normal and `.selected` over `hoverDuration`;
- hover shows `#f3f8f4` on unselected cards (the shared button hover, deviation D5).

The code and status are `Positioned` in a `Stack`, as `.status` is absolute (and `.code` at
≤1200). The content `Row` follows the grid columns 33 px | 1fr | auto (or 26 px | 1fr at ≤1200).
The bus box is 32 px wide and overflows its 26 px column, as in CSS.

`Semantics(selected:)` on the button. Its texts are read because the card has no single label.

**Small screens**: the list becomes a horizontal strip. Each card is
`max(180, (W − (n − 1) × 8) / n)` wide, which is CSS `width:100%` shrinking to `min-width:180px`
in a flex row. Equal heights come from `IntrinsicHeight`.

**Entrance**: `AppFadeSlideIn(index)` keyed by the route id, so new matches of a search fade in.

## R6. Map camera memory (from phase 005, FR-022)

**Decision**: `AppMapCameraService` in `core/services/map/` (permanent):
- it keeps `{cityId, center, zoom}` from `onCameraChanged`;
- a worker on the workspace forgets it once the tab is neither routes nor edit.

The routes map (and the 007 editor) starts from the memory when its city matches. Otherwise it
starts at the city at zoom 14.

**Why**: the original keeps one `MapCanvas` mounted across routes ↔ edit, but remounts it when
coming from another tab.

## R7. Dialogs

**Decision**:
- **Shared dialog**: `configs/utils/show_app_dialog.dart` (`showAppDialog`) takes the
  backdrop + blur + fade + scale transition from the phase 001 confirm dialog. `showAlertDialog`
  is refactored onto it with no change. The barrier dismisses only when asked (the preview yes,
  the new-route modal no). Esc always closes (D3). Focus is trapped by the route, and Flutter
  restores it on close.
- **New-route dialog** (`NewRouteDialogView`): two `AppTextFieldLayout`s, with:
  - `maxLength` 100 / 20;
  - the code left to right;
  - Enter submitting;
  - autofocus on the name.
- **Required fields**: an empty one is focused and shows the D2 bubble (`fieldRequired`, a new key,
  "يُرجى ملء هذا الحقل.") under it, until the next edit.
- **Result**: the dialog returns `(name, code)`. The page dispatches `routeCreated`, and the
  workspace navigates.
- **Preview**: `RoutePreviewView`, with its size from `min(800, 0.9 × window height)` and
  `min(380, available width)`. It scrolls inside. Its map is the shared map with `isPreview`,
  330 px.

## R8. Found during implementation

- **Toolbar margin**: `.toolbar {margin:22px 0 16px}` collapses with the bottom margin of the block
  above it. That block is the page heading or the sample banner (20 px), or the error banner (15 px)
  when there is no sample banner. The shell already leaves that margin, so the toolbar adds only
  the rest: 2 px (7 px after the error banner). The first build added the full 22 px, which a
  screenshot showed as a 20 px gap too many.
- **Shared empty state**: the `.empty` message moves to `AppEmptyLayout` (`configs/layouts`). It
  has the `p` and `div` variants, and the dashboard, list and summary all use it.
- **Map tiles in tests**: `AppMapLayout` takes a `TileProvider` registered in DI. The shell harness
  registers an offline one, so screen tests never reach the network.
- **Card semantics**: the `selected` flag is set inside the card's button node, where screen
  readers read it.

## R9. Testing

- **Controller**: on the real workspace and the fake repository. It covers the state derivation
  and every event, plus the camera memory rules.
- **Widgets**: through `pumpShellAt('/routes')` at 650 / 1000 / 1200 / 1550 and 360:
  - the column widths per width;
  - equal pane heights, and the summary capped at 750 with scroll;
  - the card layout at ≤1200 and the strip at ≤650;
  - the toolbar layout;
  - the bottom bar visibility;
  - the summary order and roles;
  - the dialog sizes.
- **Flows**:
  - the city change re-centers the map;
  - search filters the list;
  - a card click selects the route;
  - "تعديل المسار" opens `/routes/edit`;
  - the modal handles required fields, max length, Enter and creation (the editor opens with add
    mode on, the search is cleared);
  - the preview opens and closes in each way.
- **Semantics**: the select label, the card selected state, and the dialog routes.
- **Browser**: screenshots at the 4 widths; dialogs open; no console errors.

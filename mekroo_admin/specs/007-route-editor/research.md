# Research: Route Editor

Each item gives the decision, why it was chosen, and what was rejected.

## R1. Feature structure

**Decision**: the screen lives in `features/routes/edit/design/`:
- `controller/route_edit_controller`, `route_edit_event`, `route_edit_state`;
- `page/route_edit_page.dart`;
- `page/views/`: toolbar, details form, points section, point card.

It reuses `features/routes/shared` (map area, bottom bar, preview, scene) and the camera memory.

**Why**: Mekroo's `features/<f>/<sub>/design` layout, next to `routes/list`.

## R2. Controller and state

**Decision**: `RouteEditController(WorkspaceController, AppMapCameraService, AppBrowserService)`,
following the Mekroo regions. `RouteEditState` holds `city`, `route`, `isAdding` and
`isAfterErrorBanner`, derived from the workspace getters. A worker refreshes it on every workspace
change; Equatable makes unrelated changes (toast, saving) a no-op.

Every edit event forwards to the matching workspace event (see [data-model.md](data-model.md)).
Two events do more:
- `colorPickRequested(rect)` asks the browser service for the picker and forwards each colour as
  `routeColorChanged`;
- `cameraChanged(center, zoom)` goes to the camera memory.

**Why**: same pattern as phases 004 and 006. The rules stay in the tested workspace.

**Rejected**: calling the workspace from the views (breaks the Mekroo controller boundary).

## R3. Shared pieces extracted from phase 006

**Decision**: three pieces of the routes screen are needed as-is by the editor, so they move to
`features/routes/shared/design/views/`:
- `RouteToolbarFrameView`: the `.toolbar` row / ≤650 column with the collapsed top margin;
- `RouteEditorFrameView`: the `.editor` box (border, radius, clip, 670 / 720 minimum);
- `RouteDetailsPaneView`: the `.details` pane (right border, 18 px padding, `min(row, cap)` with
  its own scroll above 1000; full width with a top border and no cap at ≤1000).

The routes screen uses them with its own values (cap 750 / 800), the editor with 850.

**Why**: one implementation of each CSS rule. The routes tests stay unchanged and prove the
extraction.

## R4. Editor map area

**Decision**: `RouteMapAreaView` gains `mapMinHeight` and `mobileMinHeight`:
- the editor passes 650 (450 at ≤650) and 520;
- the routes screen keeps the defaults (the map's own minimum, 500).

The map mode is `adding` while add mode is on, `editable` otherwise. `onAdd` and `onMove` send
`pointAdded` and `pointMoved`. At ≤650 the area is `max(520, 450 + bar)`, which equals 520 for the
real bar (about 68 px), so no deviation is needed.

## R5. Colour field and the browser picker (clarified)

**Decision**:
- **Field** (`AppColorFieldLayout` in `configs/layouts`): the label, then a 35 px box with the field
  border and radius, 4 px padding and Chrome's swatch wrapper (4 × 2 px) around a swatch of the
  colour with a 1 px `#777777` border. It is an `AppPressableLayout` (pointer, focus ring, Enter /
  Space, no press scale), named by its label.
- **Picker**: on press, the field gives its global rectangle to `onPick`. The controller calls
  `AppBrowserService.pickColor(color, rect, onChanged)`. The web service keeps one hidden
  `<input type="color">` (fixed position, opacity 0, no pointer events, out of the tab order,
  `aria-hidden`), moves it over the rectangle, sets its value and calls `showPicker()` (falling back
  to `click()`). Each `input` event sends the value (lowercase `#rrggbb`), exactly like React's
  `onChange` on a colour input. The press is a user activation (pointer up or key down), which
  `showPicker()` requires.
- **Tests**: the fake browser service records the requests and lets tests emit colours. The VM stub
  does nothing.

**Why**: the clarified choice: the browser's own picker, so picking is identical to the original.

**Rejected**: a Flutter picker (a new design), an always-visible native input over the canvas
(platform view cost and focus issues).

## R6. Disclosure (`<details>` / `<summary>`)

**Decision**: `AppDisclosureLayout(summary, child)` in `configs/layouts`, closed by default:
- the summary is a pressable row: a small filled triangle marker and the text, 4 px apart;
- the marker points to the inline end when closed (left in RTL) and down when open, and turns
  between them;
- the body grows and fades with `AppAnimatedSizeFade`;
- semantics: a button with its expanded state.

The open state is the card's own state, so it survives reorders (the card is keyed by the point
id) and resets when the point or route changes, like the DOM element in the original.

## R7. Animated point list

**Decision**: `AppAnimatedListLayout(children)` in `configs/animations`. Every child has a key.
- **Enter**: a child with a new key grows and fades in (`AppSizeFade` driven by its own
  controller). The children present at the first build stagger in with `AppFadeSlideIn`.
- **Exit**: a removed key keeps its last widget, shrinks and fades out, then leaves.
- **Move**: when the key order changes, each child slides from where it was drawn to its new place
  (FLIP). A small render box records the child's last painted position relative to the list; on the
  first paint after an order change it starts from the old position, so there is no flash. Size
  changes alone (a disclosure opening, a card entering) do not slide anything.
- Children are wrapped in `KeyedSubtree`s with the same keys, so moves keep their state (focus,
  open disclosure, field text).
- Reduced motion: instant moves and size changes, short fades.

The editor keys the list by the route id, so another route starts a fresh list (with the stagger)
instead of animating every card out and in.

**Rejected**: `AnimatedList` (no moves), `ReorderableListView` (drag reorder, not the original's
arrows), a package (not in the stack).

## R8. Layout of the editor frame

**Decision**:
- **Above 1000**: `AppEqualHeightRowLayout` with `fr(1, min: 350)` and `fixed(360)` (`280` /
  `300` at ≤1200), and the frame minimum less its border.
- **≤1000**: a column: the map area, then the details pane with its top border.

Inside the details pane, the CSS margins are reproduced as they resolve:
- the label of the name: 14 px below (and 10 px above at ≤650);
- the `.two-col` rows: their 10 px margins collapse with the label (14) and each other (10);
- the second row's 10 px collapses into the points heading's 19 px;
- the points: each card has 8 px above and below that do not collapse (flex), so cards are 16 px
  apart and the list has 8 px at each end; the hint's 15 px and the note's 17 px add to them;
- the note's 17 px stays inside the scrolling pane.

## R9. Testing

- **Controller**: on the real workspace, the fake repository and the fake browser and messages
  services. It covers the state derivation, every event, the picker forwarding, and the camera.
- **Layouts**: the colour field (size, swatch insets, press → rectangle, keyboard), the disclosure
  (closed, open, marker, semantics, reduced motion), the animated list (enter, exit, move without
  flash, kept state, no slide on resize).
- **Widgets**: through `pumpShellAt('/routes/edit')` at 650 / 1000 / 1200 / 1550 and 360: columns,
  map minimums, the 850 cap with scroll, the toolbar, the form rows, the point card geometry and
  spacing, one column at ≤1000.
- **Flows**: every field, the activation guard and toast, delete with confirm and cancel, back,
  add mode toggle and map clicks, pin drag, point rename / reorder / delete / coordinates / stop,
  the preview.
- **Semantics**: field names, disabled arrows, the disclosure state, the colour field.
- **Browser**: screenshots at the 4 widths, a reorder, an open disclosure, and the picker wiring
  (the hidden input moves over the swatch and its `input` events recolour the route).

## R10. Found during implementation

A reference render settled the field sizes: the original markup and `globals.css` with the bundled
fonts, measured in headless Chrome (`getBoundingClientRect`), against the Flutter build measured
through its semantics DOM. It found differences in the shared controls of phase 001, fixed there so
every screen gains them:

| Control | Chrome | Before | Fix |
|---|---|---|---|
| Outlined input | border + padding + line (dense: 33 px) | 31 px | the content is inset by the 1 px border (`box-sizing:border-box`) |
| Input inside a `<label>` | 11 px text (`font:inherit` from `label`) | 13 px | a labelled, non-dense field uses 11 px (the new-route modal) |
| Select | inner line 15 px (10 px text), 18 px (13 px text) | 24 px (Flutter's dense minimum) | the dropdown is sized to Chrome's line: dense 35 px, the toolbar city select 40 px |
| Routes toolbar | 42 px | 46 px | follows from the select fix |

Other findings:
- **Point arrows**: plain inline `<button>`s, so the 13 px line box makes the meta row 22 px tall.
- **Estimate note**: its `<p>` keeps the browser's 1em (8 px) bottom margin inside the flex row.
- **Field names**: a `<label>` wrapping an input names it. Labelled fields now carry their label as
  the field's accessible name, and the visible label is not read a second time.
- **Animated list**: the size-fade loosens its child's width, so each child gets the full width; a
  child drawn away from its layout position is hit-tested where it is drawn.
- **Colour inventory**: `#777777` comes from Chrome's own stylesheet (the swatch border); the
  colour test allows it as a browser default.
- **Browser checks**: the headless window's viewport is smaller than `--window-size` (1534 × 1305
  for 1550 × 1400). The validation script now pins the exact viewport, so ≥1550 is really checked
  in the browser. Earlier "1550" screenshots were at 1534 px (the >1200 band); the ≥1550 rules
  were covered by the widget tests.
- **Remaining 1 px**: the modal input is 39 px against 38, and a closed point card 83 against 82
  (Alexandria line rounding).

# Research: Dashboard

Each item gives the decision, why it was chosen, and what was rejected.

## R1. Where the numbers are computed

**Decision**: a pure, immutable `NetworkStatsModel.fromNetwork(NetworkModel)` in
`features/dashboard/data/models/`. It holds:
- every value of the screen (counts, per-city counts, the active share and percentage, the top-6
  durations, total km, average points, routes needing points);
- the two "largest" values used to scale the bars (`max(1, …)`).

It uses the phase 002 getters `RouteLineModel.distanceKm` and `minutes`. Formatting (one decimal,
"0" when there are no routes) lives in small getters of the same model, so the unit tests cover
the exact strings.

**Why**: Constitution II and VII. The original formulas sit in one testable place, and the
widgets only read values.

**Rejected**: computing in the widgets (untestable without pumping, and duplicated between the
aria labels and the visible text); adding the getters to `NetworkModel` (they are dashboard-only).

## R2. Stable ordering of the durations

**Decision**: sort `(index, minutes)` pairs by minutes descending, then by index ascending, and
keep the first 6.

**Why**: the original uses `Array.prototype.sort`, which is stable in V8, so equal minutes keep
the data order. Dart's `List.sort` is not guaranteed to be stable. The index tie-break makes the
order exact.

**Rejected**: plain `sort` (the order of equal minutes could change).

## R3. Rounding and number text

**Decision**:
- **Percentage**: `(share * 100).round()`. For positive values, Dart's half-away-from-zero is
  the same as `Math.round`.
- **One-decimal values**: `toStringAsFixed(1)`. V8 and Dart share the same double-conversion
  code, as already verified for km in phase 002.
- **Average with no routes**: the literal `0` (the original's `total ? … : 0`).
- **Total km**: summed in route order, like the `reduce`, so the floating-point result is the
  same.

## R4. Controller and reactivity

**Decision**:
- `DashboardController(WorkspaceController)` follows the Mekroo regions.
- `DashboardState` holds `stats`.
- `onInit` dispatches `DashboardEvent.started()`, which:
  - computes the stats;
  - registers an `ever` worker on the workspace state;
  - the worker recomputes only when `data` is a different object (`identical`). The workspace
    replaces the immutable `NetworkModel` on every edit, load or save, so identity is the cheap
    and exact change test.
- `DashboardEvent.routesPressed()` dispatches `WorkspaceEvent.tabSelected(routes)`, the same event
  as the sidebar. The phase 003 shell worker then pushes `/routes` with one history entry.
- The page is a `GetView<DashboardController>` + `AutoRouteWrapper` with
  `AppControllerScopeLayout`. Because the controller is deleted when the dashboard is left and
  recreated on return, every visit starts fresh.

**Rejected**: an `Obx` computing the stats on every rebuild (repeats Haversine on unrelated
changes such as toasts); navigating from the dashboard directly (would bypass the single
workspace → URL sync of phase 003).

## R5. Equal-height grid rows (`display:grid` with stretch)

**Decision**: a new layout, `AppEqualHeightRowLayout` in `configs/layouts/`, that lays children
out in two passes:
1. Each child gets its column width (flex weights, gap) and an unbounded height. Their tallest
   height becomes the row height.
2. Each child is laid out again at exactly its width × the row height.

The first child goes on the start side (the right in RTL).

It is used for:
- the stats grid: 4 × 1fr, gap 16 (10 at ≤1000); at ≤650, two rows of 2;
- the charts grid: 1.3fr / 1fr, gap 20, two rows; at ≤1000, a column.

Column widths are `(W − gaps) × weight / Σ weights`. As in CSS `fr` tracks with no `minmax`,
a column can only grow past this if its content's minimum width exceeds it. At every width ≥
360 px, the computed widths are wider than the content minimums (see the contract), so plain
proportional widths are exact.

**Why**: CSS grid gives every item of a row the row height. `IntrinsicHeight` + `Row(stretch)`
cannot be used, because the bar list is a scroll view and viewports throw on intrinsic
measurement. Two layout passes cost little for four children.

**Rejected**: `IntrinsicHeight` (throws with the scrolling bar list); `Table` with `fill` cells
(the fill cells cannot define the row height); fixed heights (break with content or empty
messages).

## R6. Bars

**Decision**: a track (`Container` 17 px, `#f2f6f3`, radius 4, `clipBehavior`) holding a
`FractionallySizedBox(widthFactor: f, alignment: AlignmentDirectional.centerStart)`. The fill
grows from the right edge in RTL.
- **City bars**: `LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight)`
  from `#79c78d` to `#34a853`. These are physical alignments, because CSS `90deg` means "to
  right" whatever the direction.
- **Duration bars**: the route color, parsed from its `#rrggbb` string by a new
  `String.hexColor` extension.
- **Animation**: `f` comes from `TweenAnimationBuilder<double>` (R8).

## R7. Donut

**Decision**: a `CustomPainter` paints the 170 px (145) disc:
- the full `#e7ede9` circle;
- then a filled `#34a853` sector from −90° (the top), clockwise, over `share × 360°`.

A centered white 128 px (109) circle holds the texts. This is the same picture as
`conic-gradient(#34a853 0 X%, #e7ede9 X% 100%)` under the white inner disc, with the same hard
color stop. The painter repaints only when the animated share changes.

**Rejected**: `CircularProgressIndicator` (round caps, fixed stroke, no hard sector edge);
`fl_chart` (a new dependency for one disc).

## R8. Count-up, growth and sweep (deviation D1)

**Decision**:
- **Values**: one generic `AppAnimatedValue` builder in `configs/animations/`, wrapping
  `TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: value))`.
  - On the first build it animates from 0 to the value: the entrance.
  - When `value` changes, it animates from the current value to the new one, with no re-entrance.
  - Duration: `context.motion(AppConstants.valueAnimationDuration)` (800 ms, `easeOutCubic`). It
    is zero with reduced motion, so the final value shows on the first frame.
- **Count-up text**: `AppCountUpText` displays `format(animatedValue)`. For assistive technology
  it exposes `format(value)` (the final text) and excludes the changing text (FR-018,
  User Story 4 scenario 4).
- **Formats**: whole values are rounded; one-decimal values use `toStringAsFixed(1)`. The last
  frame equals the final text exactly.
- **Bars and donut**: they use the same builder for their fraction and share.
- **Stagger**:
  - cards use `AppFadeSlideIn` indices 0–3, panels 4–7 and the note 8 (capped by
    `listStaggerMaxItems`);
  - panels pass a smaller slide offset (`AppConstants.panelSlideOffset`, 6% of their height), so
    tall panels do not jump. This needs a new optional `offset` on `AppFadeSlideIn`, defaulting to
    the current 0.2;
  - the last panel starts at 280 ms. Values start at mount and end at 800 ms, so everything is
    exact within one second (SC-003).

**Rejected**: an `AnimationController` per widget (more code, same result); re-keying on data
change (would replay the entrance, against FR-023).

## R9. Text layout details

- **Bar names**: they wrap inside the 80 / 100 px column, as the original span does (it has
  `overflow:hidden` but no `nowrap`). Flutter's `TextOverflow.ellipsis` without `maxLines` would
  end the text after its first line (verified in a test), so no ellipsis is used. A single word
  wider than the column breaks onto the next line instead of being clipped with "…" (deviation D2,
  about 12+ Arabic letters with no space).
- **Duration names** also carry a `Tooltip(message: name)` for the original `title`. The route
  code (Arial 10 px) is its own line, with `maxLines: 1` and an ellipsis.
- **Bar values** (`text-align:left` in a fixed 28 / 30 px column): when the value fits, it sits
  at the left of the column. When it is wider, CSS starts it at the inline start (the right) and
  overflows to the left. This is reproduced with an `OverflowBox` that is start-aligned and at
  least as wide as the column.
- **`p.empty`**: it keeps the paragraph margin of 1em = 11 px below it.
  - In the readiness panel, those 11 px stay at the panel bottom.
  - In the durations panel, they collapse into the caption's 20 px top margin.
- **Line heights**: CSS `normal` maps to the font's own metrics, with no `height` set, as in
  phases 001–003. Paragraphs, captions, the note and empty messages use their CSS line heights
  (1.9, 1.8, 1.8 and 2).

## R10. Scrolling bar list

**Decision**: `ConstrainedBox(minHeight: 160 (130 at ≤1000), maxHeight: 400)` around a
`SingleChildScrollView` with 10 px vertical padding (`box-sizing:border-box`, so the padding
counts in the limits).
- **Scrollbar**: on desktop web, the app scroll behavior already shows one.
- **Wheel**: the innermost scroll view takes the wheel only while it can still move, then the
  page scrolls, which is browser scroll chaining.

## R11. Chart semantics

**Decision**: `Semantics(container: true, image: true, label: aria, excludeSemantics: true)` around the bar list
and around the donut disc only, as in the original.
- **Excluded**: the parts inside, matching `role="img"`.
- **Outside the image**: the legend, the captions and the empty messages stay normal text.
- **Headings**: panel titles are `Semantics(header: true)` (`h2`).

The aria strings are built from the final stats with the existing `chartCitiesAria`,
`chartDurationsAria`, `donutAria` and `chartAriaSeparator` keys.

## R12. Semantics groups (found during implementation)

**Problem**: Flutter merges plain texts into the nearest semantics node. The shared
`AppPressableLayout` (phase 001) set `button: true` without `container: true`, so each button
merged with the texts around it. The whole main area became one node flagged as a button, and
each button label was read twice: the label, then the same visible text.

**Decision**:
- `AppPressableLayout` is a container; when it has a label, its visible content is excluded. A
  button is read once, on its own.
- Headings (`h1`, panel `h2`), each stat card, each chart panel and each chart image
  (`role="img"`) are containers, like the separate elements of the original document.

## R13. Testing approach

- **Unit**: `NetworkStatsModel` against hand-computed values for the demo network and prepared
  networks:
  - no routes;
  - no cities;
  - fewer than 2 points;
  - more than 6 routes;
  - ties;
  - decimal averages;
  - percentage rounding.
- **Controller**: the stats are recomputed on a data change and not on other workspace changes;
  `routesPressed` selects the routes tab.
- **Widgets at 650 / 1000 / 1200 / 1550**: column count and widths, card padding, caption
  visibility, panel paddings, equal row heights, donut sizes, legend widths, bar widths,
  semantics labels and empty states.
- **Motion**:
  - mid-entrance values lie between 0 and the final value;
  - the end values are exact;
  - reduced motion is exact on the first frame;
  - a data change animates without a new entrance (the `AppFadeSlideIn` opacity stays 1).
- **Navigation**: the button opens `/routes` with one history entry (shell harness).
- **Browser**: release build screenshots at the four widths, plus a frame-timing probe during the
  entrance.

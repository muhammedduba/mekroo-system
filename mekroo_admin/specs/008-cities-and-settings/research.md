# Research: Cities and Settings

Each item gives the decision, why it was chosen, and what was rejected. The measurements come from
a render of the original markup with `globals.css` and the bundled fonts in headless Chrome
(`--lang=ar`), at viewports 1550, 1250, 1200, 1000, 650 and 360 (2026-10-22).

## R1. Features, controllers and states

**Decision**:
- `features/cities/design/`:
  - `CitiesController(WorkspaceController)` with `CitiesState(cities, routeCounts)`;
  - events: `started`, `cityCreated(name, lat, lng)`, `cityRenamed`, `cityLatChanged`,
    `cityLngChanged`, `routesViewed(cityId)`, `deletePressed(cityId)`;
  - the page opens the city modal (it needs a `BuildContext`, like the routes page of phase 006)
    and sends `cityCreated` with the result.
- `features/settings/design/`:
  - `SettingsController(WorkspaceController)` with `SettingsState(transfer)`;
  - events: `started`, `transferChanged`, `exportPressed`.

Each event forwards to the matching workspace event (see [data-model.md](data-model.md)). A worker
refreshes the state on every workspace change; Equatable makes unrelated changes a no-op.

**Why**: same pattern as phases 004, 006 and 007. The rules stay in the tested workspace.

## R2. Table column widths (Chrome's automatic table layout)

**Decision**: `AppAutoTableUtil.columnWidths(mins, maxes, available)`, with each column's
narrowest (`min`) and widest (`max`) content width including its 30 px horizontal padding:
1. `available ≤ Σmin`: every column gets its `min`; the table is `Σmin` wide and the panel scrolls.
2. `Σmin < available < Σmax`: each column gets `min + (max − min) × (available − Σmin) / (Σmax − Σmin)`.
3. `available ≥ Σmax`: each column gets `max × available / Σmax`.

Checked against the reference (content widths after padding):

| Width | Available | Case | Columns (المدينة / عدد المسارات / مركز الخريطة / إدارة) |
|---|---|---|---|
| 1550 | 1201 | 3 | 262.38 / 120.73 / 579.73 / 238.16 |
| 1250 | 901 | 2 | 194.30 / 94.28 / 424.64 / 187.78 |
| 1200 | 914 | 2 | 201.48 / 95.36 / 442.67 / 174.48 |
| 1000 | 825 | 2 | 178.30 / 91.89 / 384.53 / 170.28 |
| 650 | 579 | 2 | 114.20 / 82.28 / 223.84 / 158.67 |
| 360 | 289 | 1 | 66.44 / 75.14 / 104.09 / 150.00 (table 395.67) |

The column contents (R4) give, at >1200 (11 px button) / ≤1200 (10 px button):
- **المدينة**: min 30 + 36.44 ("المدينة", 10 px bold), max 30 + 180 (the 13 px field: Chrome's
  default 184 px, capped at 180);
- **عدد المسارات**: min 30 + 45.14 ("المسارات"), max 30 + 66.64;
- **مركز الخريطة**: min 30 + 2 × 33.23 + 10 (the longest word, "العرض", 11 px), max 30 + 2 × (53 + 159) + 10
  (the label text and Chrome's default 159 px width of an 11 px number field, on one line);
- **إدارة**: min 30 + button + 10, max 30 + button + 10 + 26 (button 124.59 / 110).

**Why**: Flutter's `Table` gives the extra room to flex columns, not in proportion to content, so
widths would differ by tens of pixels.

**Rejected**: fixed proportions (wrong at every other width), `Table` with
`IntrinsicColumnWidth` (no sharing of extra room), measuring offstage (two layout passes per frame).

## R3. Table rows, borders and vertical alignment

**Decision**: `AppAutoTableLayout` is a render object laying out rows of cells with the widths of
R2:
- **Collapsed borders**: each 1 px row border is split between the two rows it separates (0.5 px
  each). A header row is `15 + content + 15 + 0.5`; a body row is `0.5 + 18 + content + 18 + 0.5`;
  the table adds the last 0.5 px. The border is painted on the row boundary.
  - 1550: header 43.5 (one 13 px line), rows 102, table 248;
  - ≤1200: header 56.5 ("عدد المسارات" on two lines), rows 116; 360: rows 130.
- **Middle alignment**: each cell's content is centred in the row's content box:
  `0.5 + padding + (rowContent − cellContent) / 2` (for example the count "2" at 1550:
  `0.5 + 18 + (65 − 16) / 2 = 43`, measured 43).
- **Header cells**: 10 px bold `#98a49b`, wrapping between words; announced as column headers.
- The table is `max(available, Σmin)` wide; in a narrow panel the whole panel content scrolls
  sideways, starting from the right (`overflow:auto`).

**Why**: these are the measured positions (to 0.5 px) at every width.

## R4. Inline content in cells

**Decision**: `AppInlineFlowLayout` lays out children like inline boxes in RTL lines:
- each child goes on the current line if it fits, else on a new line (the first child of a line
  always stays);
- a **fill** child (an input with `width:100%; max-width:180px`) is `min(container, 180)` wide; it
  adds 0 to the narrowest width and its default width (capped) to the widest;
- children of a line share a baseline; a child without text gives its own baseline (the icon
  button: the bottom of its 16 px icon, 21 px from its top);
- intrinsic widths: narrowest = the largest child minimum (plus its end margin); widest = the sum
  of the children's widest widths and margins.

Uses:
- **Coordinate label** (`<label>خط العرض<input>`, no space between): the text, then the field with
  its 7 px top margin. On one line (1550: label 269.86 ≥ 53 + 180) the text sits 19 px below the
  label top, on the field's text line, and the label is 45 tall; otherwise the field drops under
  the text (59 tall: 14 + 7 + 38), and at 360 the text itself wraps (73 tall).
- **Manage cell**: the button with a 10 px end margin, then the icon button. On one line (1550)
  the icon's top is 2 px below the button's top; otherwise the icon drops under the button,
  aligned right (≤1200 and 1250).
- **Name cell**: one fill field (`min(cell, 180)`, 40 tall).

**Why**: the same CSS rule produces different arrangements at each width; a fixed column or row
would be wrong at half of them.

**Rejected**: `Wrap` (no baseline alignment, no fill children, intrinsic widths that ignore the
field's default width), `LayoutBuilder` (no intrinsic widths, which the table needs).

## R5. City modal

**Decision**:
- **Frame**: the `.modal` of phase 006 moves to `AppModalLayout(title, onClose, children)`; the
  required bubble moves to `AppFieldBubbleLayout(message, child)`. The route modal uses both and
  keeps its tests.
- **Fields**: name (required, 100), latitude and longitude as text fields that accept the
  characters a number input accepts (`0-9 . + - e E`, Arabic-Indic digits converted), starting at
  "34.73" and "36.71".
- **Validation** (`AppHtmlNumberUtil`), checked in order name → latitude → longitude, stopping at
  the first invalid field:
  1. a non-empty text that is not a valid number (HTML: `-?(\d+(\.\d+)?|\.\d+)([eE][-+]?\d+)?`,
     so "1e", "-", "5." and "+5" fail) → "يُرجى إدخال عدد." (Chrome's bad-input message, which wins
     over "required");
  2. empty → "يُرجى ملء هذا الحقل.";
  3. above the maximum → "يجب أن تكون القيمة أقل من أو تساوي ٨٥." (١٨٠ for the longitude);
  4. below the minimum → "يجب أن تكون القيمة أكبر من أو تساوي -٨٥." (-١٨٠).

  Valid forms: ".5", "05", "1E1", "1e+1", "-.5". The limits are written with Arabic-Indic digits
  and an ASCII minus, exactly as Chrome writes them.
- **Submit**: when all fields are valid, a name empty once trimmed keeps the modal open with no
  message; otherwise the modal returns `(name.trim(), lat, lng)` and the page sends `cityCreated`.

**Why**: Chrome's own behavior, measured (`validationMessage` and typed text in headless Chrome
with `--lang=ar`).

## R6. Row motion

**Decision**: `AppAutoTableLayout` takes keyed rows:
- a new key grows (row height × factor) and fades in; a removed key keeps its last cells, shrinks
  and fades out, then leaves (`listPresenceDuration`);
- the rows present at the first build fade and slide in with the list stagger (`AppFadeSlideIn` on
  the cells of each row, same index);
- column widths include the rows that are leaving, so nothing jumps while they shrink;
- reduced motion: instant sizes, short fades.

**Why**: Constitution IV; same timings as the point list of phase 007.

## R7. Fields in cells and settings

**Decision**:
- `AppTextFieldLayout` / `AppNumberFieldLayout` gain `fontSize`: the table's coordinate fields
  inherit the label's 11 px but draw their own label (inline flow), so they pass 11 directly;
  the name field keeps 13 px.
- `AppNumberFieldLayout` gains `clampsTyping` (default true). The transfer field passes false:
  typed values are sent as they are (empty → 0), and the arrow keys stay within 0..60, like
  `min="0" max="60"` in Chrome.
- The table's coordinate fields keep the clamp on every change, step 0.0001 for the arrows.

## R8. Settings panel

**Decision**: a column inside the panel (max 800, on the right), with the CSS margins resolved
(they do not collapse through the panel's padding):

| Block | Top (from the panel top, 1550) | Height |
|---|---|---|
| h2 "وقت التبديل بين الخطوط" (19 px, margin-bottom 0.83 em = 15.77) | 25 | 23 |
| p (12 px, line 1.9; margin-bottom 12) | 63.77 | 22.8 |
| label (max 280; margins 25, collapsing with the p's 12) | 111.56 | 59 (14 + 7 + 38) |
| `.info-box` (margins 28; padding 20) | 198.56 | 141.59 |
| — h3 14 px (margin-bottom 14), p, p (margin-bottom 12 each) | 218.56 / 250.56 / 285.36 | 18 / 22.8 / 22.8 |
| h3 "الربط مع تطبيق الموبايل" (1.17 em = 15.21 px, margin-bottom 15.21) | 368.16 | 19 |
| p | 402.36 | 22.8 (45.6 at 650) |
| button (Download 17; 41, 39 at ≤1200) | 437.16 | 41 |
| panel bottom (padding 25 counted from the button) | 503.16 | — |

At ≤650 the padding is 15 (16 with the border).

## R9. Checks

- **Pure**: column widths (the 3 cases and the 6 measured rows), number parsing and messages.
- **Controllers**: state from the workspace, every event, the guards and confirm, the current city
  after create, the transfer without clamp, export.
- **Layouts**: auto table (widths, row heights, middle alignment, borders, scroll, presence),
  inline flow (same line / wrapped / baselines / intrinsics), modal frame.
- **Widgets**: through `pumpShellAt('/cities' | '/settings')` at 650 / 1000 / 1200 / 1550 and 360,
  against the measured values in [contracts/cities-settings-ui.md](contracts/cities-settings-ui.md).
- **Browser**: screenshots at the 4 widths, the export download, the leave-page warning (deferred
  from phase 003), console errors.

## R10. Found during implementation

- **Field heights on every screen (fixed in the shared controls).** Pixel scans of 1:1 screenshots showed every text
  field shorter than Chrome's in the browser build: the editor's dense fields 25 px instead of 33, 13px fields 36
  instead of 40. Two causes:
  - Flutter's adaptive `VisualDensity` is `compact` on desktop platforms, and the browser on a computer is one: it
    takes 8 px off every field. Widget tests run as Android, so they never saw it. The theme now uses
    `VisualDensity.standard`.
  - Flutter's own line for Alexandria is taller than Chrome's `line-height:normal`, which rounds the `hhea` ascent
    (0.968 em) and descent (0.251 em) separately: 10px → 13, 11px → 14, 13px → 16, 19px → 23.
    `AppTextStyle.normalLine` gives that line; fields, labels, this phase's headings and table texts use it.

  Result, by pixels: fields 40 / 38 / 33, selects 35, colour field 35, the routes toolbar still 42. Phase 007's
  "inputs 33" came from semantics rectangles, which do not follow the drawn box; those values are superseded.
  Other texts keep Flutter's line until phase 009 (the planned even-leading pass).
- **Browser measurements**: the semantics DOM is not reliable for geometry (text inputs are placed off-screen,
  horizontal positions are shifted); screenshots at 1:1, scanned for border colours, are.
- **Test fonts**: a weight not loaded yet is measured with the test font, and its stale intrinsic widths skew table
  columns; the screen tests preload the bundled fonts like `main.dart` (`preloadAppFonts`).
- **Overflow scrolling**: `overflow:auto` scrolls the panel padding with the table and clips at the border, so the
  cities panel puts its padding inside the sideways scroll view.
- **Chrome's number input**: "+5" and "5." are bad input, "1e5" is a valid overflow, letters other than `e` cannot be
  typed, Arabic-Indic digits are converted, and the bad-input message wins over "required".

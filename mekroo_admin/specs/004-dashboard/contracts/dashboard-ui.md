# UI Contract: Dashboard

Values come from `reference/web/app/globals.css`, read top to bottom. Each band applies on top of
the wider ones (the ≤ rules cascade). The texts are the existing `AppStrings` keys.

## Stats (`.stats`)

| Property | Default | ≤1200 | ≤1000 | ≤650 |
|---|---|---|---|---|
| columns | 4 | 4 | 4 | 2 |
| gap (both axes) | 16 | 16 | 10 | 10 |
| margin below | 25 | 25 | 25 | 25 |
| card padding | 20 | 14 | 14 | 14 |
| card gap (icon ↔ text) | 14 | 9 | 9 | 9 |
| label (`small`) | 10 `#8e9992` | 10 | 9 | 9 |
| number (`strong`) | 25 / w500, 9 above | 25 | 23 | 23 |
| caption (`em`) | 9 / w400 `#a0aaa3`, 10 after the number | hidden | hidden | hidden |

The rest of each card:
- border 1 `#e4eae6`, radius 12, white, content vertically centered;
- icon square 43 × 43, radius 11, icon 21.

| # | Icon | Tint background / color | Label key | Caption key |
|---|---|---|---|---|
| 1 | `LucideIcons.route` | `#edf7ef` / `#35a259` | `statRoutesLabel` | `statRoutesCaption` |
| 2 | `LucideIcons.building2` | `#edf6fb` / `#479dc4` | `statCitiesLabel` | `statCitiesCaption` |
| 3 | `LucideIcons.mapPin` | `#f3effa` / `#8b73c0` | `statPointsLabel` | `statPointsCaption` |
| 4 | `LucideIcons.check` | `#fcf6e9` / `#c49c47` | `statActiveLabel` | `statActiveCaption` |

## Charts grid (`.dashboard-grid`)

| Property | Default | ≤1200 | ≤1000 | ≤650 |
|---|---|---|---|---|
| columns | 1.3fr / 1fr (first on the right) | same | 1 | 1 |
| gap (both axes) | 20 | 20 | 20 | 20 |
| panel padding | 24 | 20 | 20 | 20 |

Panel order: cities bars, readiness, durations, overview.

Each panel:
- white, border 1 `#e1e8e3`, radius 13, min height 310;
- in a row, both panels take the row height.

Minimum content widths:
- donut + gap + legend: 315 by default, 250 at ≤1200, 280 at ≤1000;
- these fit the narrowest computed column at every width ≥ 360 (1201 → 342, 1001 → 290,
  360 → 296).

### Heading (`.chart-heading`)

- Layout: a row, space-between, top-aligned, 28 below.
- Title: 15 bold, 8 below, `Semantics(header)`.
- Subtitle: 10, paragraph color `#84918b`, line height 1.9, margin 0.
- Icon: 20, `#91a499`, on the left.

| Panel | Title / subtitle keys | Icon |
|---|---|---|
| Cities | `chartCitiesTitle` / `chartCitiesSubtitle` | `building2` |
| Readiness | `chartReadinessTitle` / `chartReadinessSubtitle` | `check` |
| Durations | `chartDurationsTitle` / `chartDurationsSubtitle` | `clock` |
| Overview | `overviewTitle` / `overviewSubtitle` | `layers` |

### Bar list (`.bar-chart`, `.bar-row`)

**List**:
- rows in a column, gap 25, padding 10 top and bottom;
- min height 160 (130 at ≤1000), max 400, scrolls inside;
- one image in the semantics tree (`chartCitiesAria` / `chartDurationsAria` joined by
  `chartAriaSeparator`).

**Row**: name column | track | value column, gap 15, centered vertically, text 11.

| | Cities | Durations |
|---|---|---|
| name column | 80 | 100 |
| value column | 28 | 30 |
| name | wraps; one word wider than the column breaks (D2) | same, plus a tooltip with the name |
| under the name | — | code, Arial 10 `#99a69d`, 6 above, 1 line |
| fill | gradient left `#79c78d` → right `#34a853` | route color |

- Value: Alexandria w600 13, aligned left; a wider value overflows to the left (R9).
- Track: 17 high, `#f2f6f3`, radius 4, clipped.
- Fill: radius 4, anchored at the right, width = `fraction` × track.

### Caption (`.chart-caption`)

9 `#96a49a`, line height 1.8, 20 above, top border 1 `#edf1ee`, 15 padding above the text.
- Cities: `chartCitiesCaption` with `@count`.
- Durations: `chartDurationsCaption`.

### Donut (`.donut-wrap`, `.donut`, `.chart-legend`)

| Property | Default | ≤1200 | ≤1000 |
|---|---|---|---|
| donut ↔ legend gap | 35 | 15 | 45 |
| disc | 170 | 145 | 145 |
| ring (padding) | 21 | 18 | 18 |
| center | 128 | 109 | 109 |
| legend min width | 110 | 90 | 90 |

**Disc**:
- `#e7ede9`, with a `#34a853` sector from the top, clockwise, over `activeShare`;
- a single image in the semantics tree (`donutAria`).

**Center** (white circle), a centered column with gap 10:
- `activePercent` at 28 w500, followed by `percent` ("%") at 13;
- under it, `donutLabel` at 9 `#8a9a8e`.

**Legend**:
- rows in a column, gap 20; each row is a 9 × 9 square (radius 3), the label at 11, and the bold
  count pushed to the left;
- the rows are active (`#34a853`, `statusActive`, `activeCount`) and draft (`#e7ede9`,
  `statusDraft`, `draftCount`).

**Empty** (`!hasRoutes`): `chartReadinessEmpty` under the wrap.

### Empty message (`.empty`)

Centered, 11 `#97a69c`, line height 2, padding 35 / 15, 11 below (paragraph margin).
- Readiness: `chartReadinessEmpty`.
- Durations: `chartDurationsEmpty`, between the list and the caption (the 11 below collapses
  into the caption's 20).

### Overview (`.overview-metric`)

**Row**: label on the right, value on the left, padding 15 top and bottom, bottom border 1
`#edf1ee`, label 11 `#819388`.
- Value: 21 w500 `#264e37`, a space, then the unit at 10 w400 `#98a69c`.

| Label key | Value | Unit key |
|---|---|---|
| `overviewTotalLength` | `totalKmText` | `unitKm` |
| `overviewAveragePoints` | `averagePointsText` | `unitPoint` |
| `overviewNeedPoints` | `needPointsCount` | `unitRoute` |

**Button**: primary `openRoutes` with a trailing `chevronLeft` 16, full width, 22 above.
- Action: `DashboardEvent.routesPressed()`.

## Note (`.dashboard-note`)

A row with gap 8: the live dot (6, `#39aa65`), then `dashboardNote` at 10 `#92a096`, line height
1.8, 20 above the note.

## Motion (deviation D1)

| Element | Entrance | On data change | Reduced motion |
|---|---|---|---|
| stat cards | `AppFadeSlideIn` index 0–3 | — | fade only |
| panels | `AppFadeSlideIn` index 4–7, offset `panelSlideOffset` | — | fade only |
| note | `AppFadeSlideIn` index 8 | — | fade only |
| every number | count from 0 | from old to new | final at once |
| bars | grow from 0 | from old to new | final at once |
| donut sector | sweep from 0 | from old to new | final at once |

Values use `valueAnimationDuration` (800 ms) with `easeOutCubic`. The semantics always expose the
final text.

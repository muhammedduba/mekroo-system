# UI Contract: Routes Screen

All values come from `reference/web/app/globals.css`. The spec gives each one with its selector:
FR-001–FR-017. This contract adds the per-width matrix and the checks the tests make.

## Panes per width

| Width | Columns (right → left) | Frame min height | Summary |
|---|---|---|---|
| ≥1550 | 220 · minmax(280, 1fr) · 286 | 720 | max 800, scroll |
| 1201–1549 | 220 · minmax(280, 1fr) · 286 | 670 | max 750, scroll |
| 1001–1200 | 180 · minmax(240, 1fr) · 250 | 670 | max 750, scroll |
| 651–1000 | 170 · 1fr, then the summary full width | 670 | no max, top border |
| ≤650 | 1 column: card strip, map area (≥ 500), summary | 670 | no max |

## Parts per width

| Part | > 1200 | ≤1200 | ≤1000 | ≤650 |
|---|---|---|---|---|
| Toolbar | row | row | row | column; search 65% |
| Actions gap | 10 | 6 | 6 | 6, spread apart |
| Card grid | 33 · 1fr · auto, gap 8 | 26 · 1fr, gap 6; code at bottom-left 8 / 8; status at right 10 | same | same; cards ≥ 180 in a strip |
| Card name | 10 (12 at ≥1550) | 10 | 10 | 10 |
| List heading and footer | shown | shown | shown | hidden |
| Bottom bar time / km | shown | hidden | hidden | hidden |
| Button text | 11 | 10 | 10 | 10 |
| Modal padding | 30 | 30 | 30 | 22 |
| Phone max height | 90% | 90% | 90% | 85% |
| Map min height | 450 | 450 | 500 | 440 |

## Texts (existing keys)

| Key | Where |
|---|---|
| `chooseCity` | the select's accessible name |
| `routesCount` | the toolbar chip |
| `searchPlaceholder` | the search field |
| `newRoute` | the toolbar button |
| `listHeading`, `listFooter`, `routesEmpty` | the route list |
| `pointsCount`, `minutesApprox`, `statusActive`, `statusDraft` | the route cards |
| `mapBottomMeta`, `minutes`, `km`, `preview` | the bottom bar |
| `summaryTitle`, `summaryCode`, `summaryTime`, `summaryDistance`, `summaryPoints`, `editRoute`, `pointsSequence`, `pointsSequenceHint`, `roleOrigin`, `roleDestination`, `roleStop`, `noPointsYet`, `selectRouteEmpty` | the summary |
| `addRouteTitle`, `routeName`, `routeNamePlaceholder`, `routeCode`, `routeCodePlaceholder`, `createRoute`, `confirmCancel` | the new-route modal |
| `phoneClock`, `previewSummary`, `previewOrigin`, `previewDestination`, `previewNote` | the phone preview |

New key: `fieldRequired` = "يُرجى ملء هذا الحقل." (D2).

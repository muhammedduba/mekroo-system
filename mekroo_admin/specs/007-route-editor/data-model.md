# Data Model: Route Editor

Nothing new is stored. The phase 002 workspace is the single source of truth.

## RouteEditState (Equatable)

| Field | Type | From the workspace |
|---|---|---|
| `city` | CityModel? | `currentCity` |
| `route` | RouteLineModel? | `currentRoute` (selected and in the current city) |
| `isAdding` | bool | `isAdding` |
| `isAfterErrorBanner` | bool | `hasError && !isSample` |

The views derive the rest:
- minutes and km for the bottom bar (`route.minutes`, `AppGeoUtil.formatKm(route.distanceKm)`);
- the visual order of the points: `nodes` reversed (`nodes[0]` at the bottom);
- per point `i` of `n`: the badge `i + 1`, the role, and the arrows' enabled state.

## RouteEditEvent (sealed)

| Event | Effect |
|---|---|
| `started()` | Derives the state and starts the workspace worker (once). |
| `backPressed()` | `WorkspaceEvent.backToRoutes`: tab = routes, adding off. |
| `nameChanged(name)` | `routeNameChanged` |
| `codeChanged(code)` | `routeCodeChanged` |
| `colorPickRequested(rect)` | `AppBrowserService.pickColor(route.color, rect)`; each picked colour → `routeColorChanged`. Nothing without a route. |
| `statusChanged(status)` | `routeStatusChanged`: active with < 2 points → the toast, no change. |
| `speedChanged(speed)` | `routeSpeedChanged` (clamped 1–120 by the workspace and the field). |
| `deletePressed()` | `routeDeleteRequested`: confirm, then remove and clear the selection. |
| `addModeToggled()` | `addModeToggled` |
| `pointAdded(latLng)` | `pointAdded`: "نقطة {n + 1}", stop 0.5, appended. |
| `pointMoved(pointId, latLng)` | `pointMoved` |
| `pointRenamed(pointId, name)` | `pointRenamed` |
| `pointDeleted(pointId)` | `pointDeleted`: ≤ 2 points before → draft. |
| `pointReordered(index, step)` | `pointsReordered`: +1 = up (towards the destination), −1 = down. |
| `pointLatChanged(pointId, lat)` | `pointLatChanged` (−85..85) |
| `pointLngChanged(pointId, lng)` | `pointLngChanged` (−180..180) |
| `pointStopChanged(pointId, stop)` | `pointStopChanged` (0..60) |
| `cameraChanged(center, zoom)` | `AppMapCameraService.remember(city.id, center, zoom)` |

## Point card rules (FR-012 – FR-015)

For travel index `i` of `n` points (`nodes[i]`):

```text
badge        = i + 1
role         = i == 0     ? origin ("نقطة الانطلاق")      // checked first: one point is the origin
             : i == n − 1 ? destination ("نقطة الوصول")
             :              stop ("نقطة مرور")
up enabled   = i != n − 1      // up → step +1
down enabled = i != 0          // down → step −1
visual order = nodes reversed (column-reverse)
```

## AppBrowserService.pickColor

| Argument | Meaning |
|---|---|
| `color` | The starting `#rrggbb` value. |
| `rect` | The swatch field's rectangle in page coordinates, where the picker opens. |
| `onChanged` | Called with each picked `#rrggbb` (the `input` events). |

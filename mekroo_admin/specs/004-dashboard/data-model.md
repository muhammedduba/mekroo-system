# Data Model: Dashboard

Nothing new is stored. Everything below is derived from the phase 002 `NetworkModel`
(`cities`, `routes`, each route with `status`, `speed`, `color`, `code` and `nodes`).

## NetworkStatsModel (Equatable, immutable)

`NetworkStatsModel.fromNetwork(NetworkModel data)`. Each field below gives its formula, with the
original expression from `page.tsx` after the "/".

| Field | Type | Formula / original |
|---|---|---|
| `routesCount` | int | `routes.length` / `data.routes.length` |
| `citiesCount` | int | `cities.length` / `data.cities.length` |
| `pointsCount` | int | `Σ route.nodes.length` / `reduce((s, r) => s + r.nodes.length, 0)` |
| `activeCount` | int | routes with `status == active` / `filter(r => r.status === 'active').length` |
| `draftCount` | int | `routesCount − activeCount` / `total - active` |
| `activeShare` | double | `routesCount > 0 ? activeCount / routesCount : 0` / `ratio` |
| `activePercent` | int | `(activeShare × 100).round()` / `Math.round(ratio * 100)` |
| `cityCounts` | `List<CityRouteCount>` | per city in data order: routes with `cityId == city.id` / `counts` |
| `maxCityCount` | int | `max(1, max of counts)` / `max` |
| `durations` | `List<RouteDuration>` | top 6 by `minutes` desc, ties in data order (R2) / `durations` |
| `maxMinutes` | int | `max(1, max of durations' minutes)` / `maxTime` |
| `totalKm` | double | `Σ route.distanceKm`, in route order / `reduce((s, r) => s + km(r.nodes), 0)` |
| `averagePoints` | double | `routesCount > 0 ? pointsCount / routesCount : 0` |
| `needPointsCount` | int | routes with `nodes.length < 2` (`AppConstants.minActivePoints`) / `filter(r => r.nodes.length < 2).length` |

Derived text, so the tests check the exact strings:

| Getter | Value |
|---|---|
| `hasRoutes` | `routesCount > 0` (shows or hides the readiness and durations empty messages) |
| `totalKmText` | `AppGeoUtil.formatKm(totalKm)`, i.e. `toFixed(1)` |
| `averagePointsDecimals` | `hasRoutes ? 1 : 0` (`0` alone when there are no routes) |
| `averagePointsText` | `hasRoutes ? averagePoints.toStringAsFixed(1) : '0'` |

## CityRouteCount (Equatable)

| Field | Type | Notes |
|---|---|---|
| `cityId` | String | `CityModel.id` |
| `name` | String | `CityModel.name` |
| `count` | int | routes of this city, every status |
| `fraction` | double (getter) | `count / maxCityCount`, set at build time (0…1) |

## RouteDuration (Equatable)

| Field | Type | Notes |
|---|---|---|
| `routeId` | String | |
| `name` | String | |
| `code` | String | |
| `color` | String | `#rrggbb`, converted to a color only in the view |
| `minutes` | int | `RouteLineModel.minutes`: `ceil(km / speed × 60 + Σ stop)` |
| `fraction` | double (getter) | `minutes / maxMinutes` (0…1) |

## DashboardState (Equatable)

| Field | Type | Default |
|---|---|---|
| `stats` | NetworkStatsModel | `NetworkStatsModel.fromNetwork(NetworkDemoData.network)` in `defaultObj()`; replaced by the workspace data at `started` |

`copyWith({NetworkStatsModel? stats})`.

## DashboardEvent (sealed)

| Event | Effect |
|---|---|
| `started()` | Computes the stats from the workspace data and starts the data worker (once). |
| `routesPressed()` | `WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes)` |

## State transitions

```text
open dashboard ── started ──▶ stats(data₀)
workspace data replaced (identity changed) ──▶ stats(data₁)   (view animates old → new)
other workspace change (toast, saving, tab…) ──▶ no change
"استعراض المسارات" ── routesPressed ──▶ workspace.tab = routes ──▶ shell pushes /routes
leave dashboard ──▶ controller deleted (worker disposed)
```

# Data Model: Routes Screen

Nothing new is stored. The phase 002 workspace is the single source of truth.

## RoutesState (Equatable)

| Field | Type | From the workspace |
|---|---|---|
| `city` | CityModel? | `currentCity` (`find(c => c.id === cityId) \|\| cities[0]`) |
| `cities` | `List<CityModel>` | `data.cities` (the select options) |
| `routes` | `List<RouteLineModel>` | `visibleRoutes` (city + `"{name} {code}".contains(search)`) |
| `route` | RouteLineModel? | `currentRoute` (selected and in the current city, ignoring the search) |
| `search` | String | `search` |

The views derive the rest:
- minutes: `route.minutes`;
- km: `AppGeoUtil.formatKm(route.distanceKm)`;
- point count: `nodes.length`;
- the reversed points with their roles.

## RoutesEvent (sealed)

| Event | Effect |
|---|---|
| `started()` | Derives the state and starts the workspace worker (once). |
| `cityChanged(cityId)` | `WorkspaceEvent.cityChanged`: its first route is selected, add mode goes off, the search is kept. |
| `searchChanged(text)` | `WorkspaceEvent.searchChanged` |
| `routeSelected(routeId)` | `WorkspaceEvent.routeSelected`: add mode goes off. |
| `routeCreated(name, code)` | `WorkspaceEvent.routeCreated`: create, select, clear the search, adding on, tab = edit. |
| `editPressed()` | `WorkspaceEvent.editOpened`: tab = edit, adding off. |
| `cameraChanged(center, zoom)` | `AppMapCameraService.remember(city.id, center, zoom)` |

## Read-point role (FR-012)

For reversed row `index` of `n` points:

```text
number = n − index
role   = index == n − 1 ? origin ("نقطة الانطلاق")
       : index == 0     ? destination ("نقطة الوصول")
       :                  stop ("نقطة مرور")
```

Preview tags: "الانطلاق" if `index == n − 1`, then "الوصول" if `index == 0`. Both apply to a
single point.

## AppMapCameraService

| Member | Meaning |
|---|---|
| `cameraOf(cityId)` | The kept `(center, zoom)` if it belongs to `cityId`, else null. |
| `remember(cityId, center, zoom)` | Called on each camera change of the route map. |
| worker | Forgets everything when the workspace tab leaves {routes, edit}. |

## AppGridTrack

| Constructor | CSS |
|---|---|
| `AppGridTrack.fixed(220)` | `220px` |
| `AppGridTrack.fr(1, min: 280)` | `minmax(280px, 1fr)` |
| `AppGridTrack.fr(13)` | `1.3fr` (dashboard, with 10) |

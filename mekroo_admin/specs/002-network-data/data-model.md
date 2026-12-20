# Data Model: Network Data & Workspace State

## CityModel

| Field | Type | Rules (server) | JSON |
|---|---|---|---|
| id | String | unique among cities | `"id"` |
| name | String | 1–100 | `"name"` |
| lat | double | −85..85 | `"lat"` |
| lng | double | −180..180 | `"lng"` |

## RoutePointModel

| Field | Type | Rules | JSON |
|---|---|---|---|
| id | String | — | `"id"` |
| name | String | ≤100 | `"name"` |
| lat | double | −85..85 | `"lat"` |
| lng | double | −180..180 | `"lng"` |
| stop | double | 0..60 (minutes, fractional) | `"stop"` |

## RouteLineModel

| Field | Type | Rules | JSON |
|---|---|---|---|
| id | String | unique among routes | `"id"` |
| cityId | String | must exist in cities | `"cityId"` |
| name | String | 1–100 | `"name"` |
| code | String | 1–20 | `"code"` |
| color | String | `^#[0-9a-f]{6}$` (case insensitive) | `"color"` |
| status | RouteStatusEnum | draft / active; active ⇒ ≥2 nodes | `"status"` |
| speed | double | 1..120 km/h | `"speed"` |
| nodes | List<RoutePointModel> | ≤1000, travel order (`nodes[0]` = origin) | `"nodes"` |

**Derived**:
- `distanceKm`: the Haversine sum over consecutive nodes.
- `minutes`: `ceil(distanceKm / speed × 60 + Σ stop)`.

## NetworkModel

| Field | Type | Rules | JSON |
|---|---|---|---|
| cities | List<CityModel> | ≤200 | `"cities"` |
| routes | List<RouteLineModel> | ≤2000 | `"routes"` |
| transfer | double | 0..60 | `"transfer"` |

- **Demo**: `NetworkDemoData.network` equals `page.tsx` `demo` (and
  `network.example.json.data`).
- **Export**: `{"version": 1, ...toJson()}`, pretty-printed with 2 spaces.

## NetworkSnapshotModel

| Field | Type | Meaning |
|---|---|---|
| data | NetworkModel? | null when nothing is saved yet |
| revision | int | 0 when nothing is saved; incremented by every successful save |

## WorkspaceState (Equatable, `.obs` in WorkspaceController)

| Field | Type | Initial (`defaultObj`) | Original |
|---|---|---|---|
| data | NetworkModel | demo | `data` |
| revision | int | 0 | `revision` |
| loaded | bool | false | `loaded` |
| error | String | '' | `error` |
| dirty | bool | false | `dirty` |
| saving | bool | false | `saving` |
| tab | WorkspaceTabEnum | dashboard | `tab` |
| cityId | String? | 'aleppo' | `cityId` |
| selectedRouteId | String? | 'a1' | `selected` ('' ⇒ null) |
| search | String | '' | `search` |
| isAdding | bool | false | `add` |
| focus | int | 0 | `focus` |
| toast | String | '' | `toast` |

**Derived getters**:
- `currentCity`: the city with `cityId`, or the first city, or null.
- `currentRoute`: the route with `selectedRouteId` and `cityId == currentCity.id`, or null.
- `visibleRoutes`: `currentCity`'s routes where `'$name $code'.contains(search)`.
- `canSave`: `loaded && !saving`.
- `isSample`: `revision == 0`.

## Enums

- `RouteStatusEnum { draft, active }`: `fromJson('draft' | 'active')`.
- `WorkspaceTabEnum { dashboard, routes, edit, cities, settings }`.
- `NetworkValidationEnum { valid, invalidFields, invalidIntegrity }`.

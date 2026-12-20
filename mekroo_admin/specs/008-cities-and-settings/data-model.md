# Data Model: Cities and Settings

No new stored data: the network (`CityModel`, `RouteLineModel`, `transfer`) and its rules come
from phase 002. This phase adds view states and events.

## CitiesState (`features/cities/design/controller/cities_state.dart`)

| Field | Type | Source |
|---|---|---|
| `cities` | `List<CityModel>` | `workspace.data.cities`, in order |
| `routeCounts` | `Map<String, int>` | number of routes per city id (`routes.filter(r => r.cityId === c.id).length`) |

- `defaultObj()`: no cities, no counts.
- `of(WorkspaceState)`: derives both fields.
- `routeCountOf(cityId)`: the count, 0 when absent.

## CitiesEvent (sealed, `cities_event.dart`)

| Event | Workspace event | Rule (phase 002) |
|---|---|---|
| `started()` | — | starts the worker |
| `cityCreated(name, lat, lng)` | `cityCreated` | trims the name; empty → nothing; appends; becomes current |
| `cityRenamed(cityId, name)` | `cityRenamed` | as typed |
| `cityLatChanged(cityId, lat)` | `cityLatChanged` | clamped −85..85 |
| `cityLngChanged(cityId, lng)` | `cityLngChanged` | clamped −180..180 |
| `routesViewed(cityId)` | `cityRoutesViewed` | current city, first route, tab routes |
| `deletePressed(cityId)` | `cityDeleteRequested` | toast (has routes) → toast (last) → confirm → remove |

## SettingsState (`features/settings/design/controller/settings_state.dart`)

| Field | Type | Source |
|---|---|---|
| `transfer` | `double` | `workspace.data.transfer` |

## SettingsEvent (sealed, `settings_event.dart`)

| Event | Workspace event | Rule |
|---|---|---|
| `started()` | — | starts the worker |
| `transferChanged(minutes)` | `transferChanged` | stored as given (not clamped) |
| `exportPressed()` | `exportRequested` | downloads `mekroo-network.json` |

## City form (modal-local, `new_city_dialog_view.dart`)

| Field | Initial | Rule |
|---|---|---|
| name text | "" | required, 100 characters at most |
| latitude text | "34.73" | number characters only; valid number; −85..85 |
| longitude text | "36.71" | number characters only; valid number; −180..180 |
| invalid field + message | none | the first invalid field in order, with its message (R5) |

Result: `({String name, double lat, double lng})` with the trimmed name, or null when closed.

## AppHtmlNumberUtil (`configs/utils/app_html_number_util.dart`)

- `parse(String text) → double?`: the HTML valid floating-point number, null otherwise.
- `validationKey(text, {required, min, max}) → (String key, String? limit)?`: the first failing
  rule (bad input, required, overflow, underflow) or null.
- `localizedLimit(double limit) → String`: the limit with Arabic-Indic digits and an ASCII minus
  ("-٨٥").
- `normalizeDigits(String text) → String`: Arabic-Indic digits to Western ones.

## AppAutoTableUtil (`configs/utils/app_auto_table_util.dart`)

- `columnWidths({mins, maxes, available}) → List<double>`: the 3 cases of research R2.

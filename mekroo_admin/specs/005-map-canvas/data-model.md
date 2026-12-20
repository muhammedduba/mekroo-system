# Data Model: Route Map

Nothing is stored. The screens build the inputs from the phase 002 models.

## AppMapScene (Equatable)

| Field | Type | From (phase 006/007) | Notes |
|---|---|---|---|
| `cityId` | String | `CityModel.id` | Re-centering watches it (`[city.id, focus]`). |
| `cityName` | String | `CityModel.name` | The map label. |
| `cityCenter` | LatLng | `CityModel.lat/lng` | The re-center target. |
| `color` | Color? | `RouteLineModel.color.hexColor` | Null when no route is selected. |
| `points` | `List<AppMapPoint>` | `RouteLineModel.nodes` in order | Empty when no route is selected. |

## AppMapPoint (Equatable)

| Field | Type | Notes |
|---|---|---|
| `id` | String | Reported by `onMove`. |
| `name` | String | The tooltip, and the label on the first and last pin. |
| `point` | LatLng | |

## AppMapModeEnum

| Value | Pin drag | Click adds | Hint key | Map cursor |
|---|---|---|---|---|
| `readOnly` | no | no | `mapNoteView` | grab |
| `editable` | yes | no | `mapNoteEdit` | grab |
| `adding` | yes | yes | `mapNoteAdd` | crosshair |

`adding` is the original `add && editable` (the editor passes `add` only on the edit screen).

## AppMapLayout inputs

| Input | Type | Default |
|---|---|---|
| `scene` | AppMapScene | required |
| `mode` | AppMapModeEnum | `readOnly` |
| `focus` | int | 0 |
| `isPreview` | bool | false (true hides the label and hint) |
| `minHeight` | double? | the `.map` rule per breakpoint (450 / 500 / 440) |
| `initialCenter`, `initialZoom` | LatLng?, double? | the city center and 14 |
| `onAdd` | `void Function(LatLng)?` | |
| `onMove` | `void Function(String id, LatLng)?` | |
| `onCameraChanged` | `void Function(LatLng, double)?` | |
| `tileProvider` | TileProvider? | the network provider |

## Map state (inside AppMapLayout)

| Field | Meaning |
|---|---|
| camera (flutter_map) | center and zoom (5–18) |
| `_glide` | the running camera animation and its target |
| `_targetZoom` | the zoom the tools compute from |
| `_hasTileError` | true once a tile failed (never reset while mounted) |
| `_press` | an `AppMapPressTracker` for the current pointer, if any |
| `_pressedPinId` | set by a pin's `onPointerDown` and read by the surface |

## AppMapPressTracker (pure)

```text
down(pos, pinId?)  → remembers start, pinId; moved = false
move(pos)          → moved |= |dx|+|dy| > 4
                     pinId != null: editable → movePin(pinId) ; read-only → none
                     pinId == null: moved → pan(pos − start) ; else none
up(pos)            → add  iff  pinId == null ∧ ¬moved ∧ mode == adding ; else none
cancel()           → none
```

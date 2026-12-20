# Research: Route Map

Each item gives the decision, why it was chosen, and what was rejected.

## R1. Where the map lives

**Decision**: under `lib/app/configs/layouts/map/`, which is where Mekroo keeps its own map
(`reference/mekroo/lib/app/configs/layouts/map`). The map is split into:
- `AppMapLayout`: the widget, which owns the camera and the pointer handling;
- `AppMapScene`: what to draw, given by the screens (city, color, points);
- `AppMapPinLayout`: the pin and its name label;
- `AppMapOverlaysLayout`: the label, tools, hint, error banner and attribution;
- `AppMapPressTracker`: the original pointer rules as plain, unit-testable Dart.

Screens convert their `CityModel` / `RouteLineModel` into a scene. The map knows nothing about
the network models, as in Mekroo, where features describe *what* to draw.

**Rejected**:
- a `features/map` feature with a GetX controller: the map state (camera, error) is local to
  each map, and the three places use several maps at once (the screen and the phone preview);
- passing the network models into `configs`: it would make configs depend on a feature.

## R2. flutter_map as a renderer only

**Decision**: `FlutterMap` with:
- `InteractionOptions(flags: InteractiveFlag.none)` and `KeyboardOptions.disabled()`, so it never
  zooms on the wheel (the page scrolls, FR-018) and never moves on its own;
- a `TileLayer` wrapped in `ColorFiltered` for the CSS filter;
- one `PolylineLayer` with two polylines: white 9 px, then the route color at 5 px, with
  `StrokeJoin.round`, `StrokeCap.butt` and `simplificationTolerance: 0`, so no point is dropped;
- one `MarkerLayer`.

All pointer handling is ours (R3), so the 4 px rule, pin drags and add clicks are exactly the
original's.

**Rejected**: flutter_map's own drag and tap. Its slop differs (18 px touch), it cannot tell a pin
press apart, and its tap fires on a different event than the original's `pointerup`.

## R3. Pointer handling (`MapCanvas` handlers)

**Decision**: a `Listener` covers the map surface, with the label, hint and error banner inside
it, because in the original they pan too. The tools and the attribution sit above the surface,
as siblings, so presses on them never reach it (`closest('button,a')`).

Each pin has its own `Listener`. Its `onPointerDown` runs before the surface's, because pointer
events go from the deepest hit to the root. It records the pin id first, like
`closest('[data-node]')`.

`AppMapPressTracker` holds the original rules:
- **down(position, pinId)**;
- **move(position)**: it returns the action:
  - `movePin(id)`: every move, when the press is on a pin in editable mode;
  - `pan(delta)`: once `|dx| + |dy| > 4`, when the press is off a pin;
  - `none`: otherwise;
- **up(position)**: it returns `add` only for a press that is not on a pin, is not a drag, and
  happens in add mode;
- **cancel()**.

Only the primary mouse button counts. Touch and pen count fully.

**Touch inside the scrolling page**: an `EagerGestureRecognizer` on the surface wins the gesture
arena, so the page scroll view never takes a drag that starts on the map (the CSS
`touch-action:none`). Mouse drags don't scroll pages on the web anyway.

**Pan math**: the screen point under the pointer at the press stays under it. At the press we keep
`start = camera.projectAtZoom(center)`. On each move, the center becomes
`unprojectAtZoom(start − (pointer − pressPointer))`. This is the original
`unproject(cx − dx, cy − dy, z)`.

**Pointer → map position**: `camera.screenOffsetToLatLng(localPosition)`, which is the original
`toPoint`.

## R4. Camera glides (deviation D1)

**Decision**: one `AnimationController` in the map state, with a duration of
`AppConstants.mapCameraDuration` (300 ms) and `Curves.easeInOutCubic`.
- It interpolates the center (latitude and longitude) and the zoom, and calls
  `mapController.move` on each tick. The last tick lands exactly on the target.
- A target farther than `AppConstants.mapFarJumpViewports` (2) map sizes, in pixels at the
  current zoom, jumps instead. With reduced motion (`context.motion`), every move jumps.
- The zoom tools compute from the target zoom of a running glide, so quick double clicks add up.
  The target is clamped to 5–18.
- A press on the map stops the glide.

**Rejected**: the `flutter_map_animations` package (a new dependency for about 30 lines).
Animating the whole way to another city (it would load hundreds of tiles).

## R5. Tiles

**Decision**: `TileLayer` with:
- `urlTemplate: AppUrls.mapTiles`;
- `userAgentPackageName` set to the app package;
- `errorTileCallback`, which sets the "failed" flag once (the original's `onError={() => F(true)}`
  never resets);
- the default fade-in, as part of D1.

The tile provider can be injected (`tileProvider`). Tests pass a memory provider and a failing
one, so they make no network calls.

The filter `saturate(.35) brightness(1.03)` is the W3C saturate matrix with s = 0.35, multiplied
by 1.03 on R, G and B. It lives in `AppColorFilters.tiles`, built from the existing
`AppDimensions.tilesSaturation` and `tilesBrightness`.

## R6. Pins and labels

**Decision**: each marker is 24 × 24, centered on its point:
- a `DecoratedBox`: white circle, 3 px border in the route color, `AppShadows` `0 1px 5px #0002`;
- the number in `AppTextStyle.pin600_10`, in the route color;
- `MouseRegion(cursor: move)`;
- a `Tooltip` (FR-019).

The name label is a `Positioned(left: 12, bottom: 33)` holding a `FractionalTranslation(-0.5, 0)`,
inside a `Stack(clipBehavior: none)`, wrapped in `IgnorePointer`. That puts its bottom at
center − 21 and centers it horizontally:
- the 18 px padding box ends 9 px below the center;
- `bottom:30px` lifts the label 30 px above that line.

Markers keep the point order, so later pins paint and hit-test on top.

## R7. Size, camera hand-off, and rebuilds

- **Size**: the layout fills its parent, with `ConstrainedBox(minHeight: minHeight ?? the .map
  rule)`.
- **Hand-off (FR-022)**: optional `initialCenter` and `initialZoom`, and
  `onCameraChanged(center, zoom)` (from `MapOptions.onPositionChanged`).
- **Rebuilds (FR-023)**: the tile layer is built once per map state and kept as a widget field, so
  scene changes only rebuild the line and markers.

## R8. Testing

- **Unit**: every sequence of SC-002 for `AppMapPressTracker`: three modes × on or off a pin ×
  below or above 4 px × release or cancel.
- **Widgets**, in a 800 × 600 host:
  - **pins**: positions against the original `project()` formula;
  - **sizes and colors**: line widths and colors, pin and label sizes and colors, and all overlay
    positions;
  - **modes**: hints and cursors per mode;
  - **gestures**: real drags and taps, checking the `onAdd` / `onMove` calls and the camera after a
    pan;
  - **tools**: zoom clamps, glides that end exactly on target, re-center on a city change, the far
    jump, reduced motion;
  - **page interaction**: the wheel scrolls a parent scroll view, and a touch drag doesn't;
  - **errors and links**: the error banner from a failing tile provider, the attribution through
    the fake browser service;
  - **phone preview**: the label and hint are hidden.
- **Browser**: a temporary preview entry with real OSM tiles, giving a screenshot and the frame
  timing while dragging a pin and panning. The entry is removed before the commit.

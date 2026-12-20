# UI Contract: Route Map

Values come from `reference/web/app/globals.css`. Positions are physical (`.map` is
`direction:ltr`).

| Element | Contract |
|---|---|
| `.map` | Fills its parent. Min height 450 (500 at ≤1000, 440 at ≤650; a screen can override). Background `#e8ede5`, clipped. Cursor grab, or crosshair when adding. |
| `.tiles` | OSM 256 px tiles at an integer zoom 5–18, with the `saturate(.35) brightness(1.03)` matrix. They catch no pointer. |
| `.route-svg` | Polyline: white 9, then the route color 5. Round joins, butt caps. Not drawn under 2 points. |
| `.pin` | 24 × 24 circle centered on the point. White fill, 3 px route-color border, shadow `0 1px 5px #0002`. Number `i + 1` in Arial bold 10, route color. Cursor move. Tooltip: `pinDragHint` (editable) or the name. |
| `.pin span` | First and last pin only. Bottom 21 above the pin center, centered. White, padding 7 / 10, radius 6, shadow `0 2px 8px #0001`, Alexandria 9 `#385441`, one line, no pointer. |
| `.map-label` | Top 18, right 17. White, border 1 `#e0e6e0`, radius 7, padding 10 / 13, shadow `0 2px 4px #0001`. 10 px text: live dot · city · "/" (`#abb4ad`) · `mapTitle`, gap 8. Hidden in the preview. |
| `.map-tools` | Left 16, top 18. A column of 3 buttons (36 × 37, white, bottom border 1 `#edf0ec`), radius 7, shadow `0 2px 5px #0001`, clipped. Icons 19: `plus` (`zoomIn`), `minus` (`zoomOut`), `locateFixed` (`centerCity`). Each has a tooltip and an accessible name. |
| `.map-note` | Bottom 30, centered horizontally. Background `#fffef9ed`, radius 6, padding 10 / 13, shadow `0 2px 6px #0001`. `mousePointer2` 15, then the text at 9, gap 8, one line. No pointer. Hidden in the preview. |
| `.attribution` | Bottom 0, right 0. `attribution` in Arial 9 on `#ffffffbd`, padding 3. A link to `AppUrls.mapAttribution` in a new tab. |
| `.map-error` | Top 70, left and right 15. `#fff3d9`, padding 10, 10 px centered text `mapTilesError`. Shown after any tile error. |

## Callbacks

| Callback | When |
|---|---|
| `onMove(id, latLng)` | Every pointer move of a press that started on pin `id`, in `editable` / `adding`. |
| `onAdd(latLng)` | The release of a press off a pin, without a drag (≤ 4 px), in `adding`. |
| `onCameraChanged(center, zoom)` | Each camera change (pan, glide tick, jump). |

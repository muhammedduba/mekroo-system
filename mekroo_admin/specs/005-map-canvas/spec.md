# Feature Specification: Route Map

**Feature Branch**: `005-map-canvas`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Shared route map widget replacing MapCanvas from page.tsx, built on flutter_map with OpenStreetMap raster tiles and the same filter (saturate .35, brightness 1.03): route polyline (white 9px casing under 5px route color, round joins), numbered pins (24px white circle, 3px border in route color, 600 10px Arial) with name labels on the first and last pin, map label "<city> / خريطة المسار" with live dot, zoom in/out and center-city tools (zoom 5..18, default 14, re-center when city or focus changes, animated camera), hint note that depends on add/editable mode, tile error banner, OSM attribution link. Editable mode: drag pins to move them (move cursor) via onMove(id, lat, lng); add mode: crosshair cursor and a tap (not a drag) adds a point via onAdd(lat, lng). Read-only mode: pan only. Light, smooth panning and 60fps dragging."

## Context

The original draws its route map with the `MapCanvas` component of
`reference/web/app/page.tsx`, styled by the `.map`, `.tiles`, `.route-svg`, `.pin`,
`.map-label`, `.map-tools`, `.map-note`, `.attribution` and `.map-error` rules of
`reference/web/app/globals.css`. It is used in three places:

| Place | Mode | Phase |
|---|---|---|
| The routes screen | read only | 006 |
| The route editor | editable, and add mode when "إضافة نقطة" is on | 007 |
| The phone preview | read only, without the map label and the hint | 006 |

This phase builds that map once, as a shared piece the later screens drop in. It shows exactly
what the original shows and reacts to the pointer exactly like it, with smoother camera moves
(Constitution IV). The original's data rules (adding a point named "نقطة N", moving a point)
already live in the workspace (phase 002). The map only reports where the admin clicked or
dragged.

User: the network administrator, with a mouse on desktop and touch on tablets and phones.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See a route on its city map (Priority: P1)

The admin sees an OpenStreetMap map of the current city, centered on the city at zoom 14, in the
original's muted colors. From bottom to top it shows:
- **Route line**: the selected route's points joined in order by a 5 px line in the route color
  over a 9 px white casing, with round joins.
- **Pins**: each point is a 24 px white circle with a 3 px border and its number (1 = origin) in
  the route color. The first and last pins also show the point name in a small white label
  above them.
- **Overlays**:
  - the map label "● {city} / خريطة المسار" at the top right;
  - the zoom in / zoom out / center tools at the top left;
  - the hint note at the bottom center;
  - "© OpenStreetMap contributors" at the bottom right.

**Why this priority**: every route screen is built around this picture.

**Independent Test**: show the demo route "دائري شمالي" in حلب and compare it with the original
at the same size: line, pins, labels, overlays, colors, sizes.

**Acceptance Scenarios**:

1. **Given** the demo route, **When** the map appears, **Then**:
   - 7 numbered pins (1–7) sit on the route line;
   - "ساحة الجامعة" labels pin 1 and "مشفى الرازي" labels pin 7;
   - the map label reads "حلب / خريطة المسار".
2. **Given** no selected route, **When** the map appears, **Then** only the city map and the
   overlays show.
3. **Given** a route with one point, **When** the map appears, **Then** one pin numbered 1 with
   its name label shows, and no line.
4. **Given** the phone preview, **When** the map appears, **Then** the map label and the hint are
   hidden, and the tools and attribution stay.

---

### User Story 2 - Move around the map (Priority: P1)

The admin drags the map to pan and uses the tools to zoom in, zoom out and re-center. Zoom stays
between 5 and 18. "توسيط المدينة" returns to the city center at zoom 14. Camera moves from the
tools and from re-centering glide smoothly. Panning follows the pointer exactly, frame by frame.
The mouse wheel keeps scrolling the page, as in the original.

**Why this priority**: without moving, the admin cannot see a route outside the first view.

**Independent Test**: drag the map, click each tool, change the city, scroll the wheel over the
map; check the center, zoom and page scroll.

**Acceptance Scenarios**:

1. **Given** the map at zoom 14, **When** the admin drags it 100 px left, **Then** the map content
   follows the pointer 100 px left, and no point is added or moved.
2. **Given** zoom 18, **When** the admin clicks "تكبير", **Then** the zoom stays 18. Likewise, zoom
   5 stays 5 on "تصغير".
3. **Given** the map panned away, **When** the admin clicks "توسيط المدينة", **Then** the camera
   glides back to the city center at zoom 14.
4. **Given** the city changes (or the screen asks to re-center), **When** the map receives it,
   **Then** it shows the new city center at zoom 14.
5. **Given** the pointer over the map, **When** the admin scrolls the mouse wheel, **Then** the
   page scrolls and the map does not zoom.
6. **Given** a touch screen inside the scrolling page, **When** the admin drags on the map,
   **Then** the map pans and the page does not scroll (the original's `touch-action:none`).

---

### User Story 3 - Edit points on the map (Priority: P1)

In editable mode, the admin drags a pin to move its point. In add mode, a click that is not a drag
adds a point where the pointer was. In read-only mode, pins cannot be moved and clicks add
nothing. The cursor tells which mode is on:
- **grab**: on the map;
- **crosshair**: in add mode;
- **move**: on pins.

**Why this priority**: the route editor (phase 007) depends on it.

**Independent Test**: in each mode, drag a pin, click the map, and drag the map; record the
reported moves and additions.

**Acceptance Scenarios**:

1. **Given** editable mode, **When** the admin drags pin 3, **Then**:
   - the map reports point 3's new position at the pointer on every pointer move, so the pin and
     line follow at 60 fps;
   - the map itself does not pan.
2. **Given** add mode, **When** the admin clicks the map without moving more than 4 px, **Then**
   the map reports one addition at the clicked position.
3. **Given** add mode, **When** the admin drags the map more than 4 px, **Then** the map pans and
   nothing is added.
4. **Given** add mode, **When** the admin clicks a pin, a tool button or the attribution link,
   **Then** nothing is added.
5. **Given** read-only mode, **When** the admin drags a pin, **Then** nothing moves: neither the
   point nor the map.
6. **Given** editable mode, **When** the pointer rests on a pin, **Then** its tooltip reads
   "{name} — اسحب لتعديل الموقع". In read-only mode it reads just the name.

---

### User Story 4 - Know when the map has a problem (Priority: P2)

When map pieces fail to load (for example offline), a yellow banner "تعذر تحميل بعض أجزاء
الخريطة. تحقق من الاتصال بالإنترنت." appears near the top. The hint note always says what the
pointer does in the current mode. The attribution link opens the OpenStreetMap copyright page in
a new tab.

**Why this priority**: helpful feedback, but the map works without it.

**Independent Test**: make tile loading fail; switch modes; click the attribution.

**Acceptance Scenarios**:

1. **Given** a tile fails to load, **When** the failure is reported, **Then** the error banner
   shows and stays while the map is shown.
2. **Given** add mode / editable / read-only, **When** the map shows, **Then** the hint reads:
   - "انقر على الخريطة لإضافة نقطة جديدة";
   - "اسحب الخريطة للتنقل • اسحب النقاط لتعديلها";
   - "اسحب الخريطة للتنقل واستعراض المسار".
3. **Given** the attribution link, **When** the admin activates it, **Then**
   `https://www.openstreetmap.org/copyright` opens in a new tab.

---

### Edge Cases

- **No route, or a route with no points**: no line and no pins. Clicks in add mode are still
  reported; the screen decides (the original ignores them without a route).
- **One point**: one pin with its label and no line. When the first and last pin are the same,
  the label appears once.
- **Two pins at the same place**: the later pin is drawn above the earlier one, and a pointer press
  takes the topmost pin, as in the original document order.
- **Pins outside the view**: they are not drawn, and they reappear when panned into view.
- **Long point names**: the labels stay on one line (`white-space:nowrap`) and may extend beyond
  the map edge, where they are clipped.
- **A drag that leaves the map**: the drag keeps following the pointer until it is released, like
  the original pointer capture. A cancelled pointer ends the drag without adding anything.
- **City change during a camera move**: the latest target wins.
- **Map size changes** (window resize): the center stays put and more or less map is shown.
- **Re-centering far away** (another city): the camera jumps instead of gliding across hundreds of
  kilometres of tiles. Nearby targets glide.
- **Reduced motion**: every camera change is instant.
- **Zoom limits during a glide**: the target zoom is always clamped to 5–18.

## Requirements *(mandatory)*

### Functional Requirements

**Map and tiles**

- **FR-001**: The map MUST show OpenStreetMap raster tiles (`tile.openstreetmap.org`, 256 px, in
  CSS pixels) with the `.tiles` filter `saturate(.35) brightness(1.03)`, over the `.map`
  background `#e8ede5`.
- **FR-002**: The map MUST open centered on the given city at zoom 14 and keep the zoom between 5
  and 18.
- **FR-003**: The map MUST fill the space its screen gives it, with a minimum height that a screen
  can set:
  - by default, the `.map` rule: 450 px, 500 px at ≤1000, 440 px at ≤650;
  - the editor and phone preview set their own heights in phases 006–007.

**Route drawing**

- **FR-004**: For the given route, the map MUST draw:
  - the points in order as a polyline: a white 9 px stroke, then a 5 px stroke in the route
    color, both with round joins and flat ends (the SVG defaults);
  - a single point draws no line.
- **FR-005**: Each point MUST have a pin (`.pin`) centered on its position, numbered from 1 for
  the origin:
  - a 24 px white circle with a 3 px border in the route color;
  - a `0 1px 5px #0002` shadow;
  - the number in bold 10 px Arial in the route color.

  Later pins are drawn above earlier ones.
- **FR-006**: The first and the last pin MUST carry a name label (`.pin span`):
  - one line, white, with 7 × 10 px padding and a 6 px radius;
  - 9 px text in `#385441`, with a `0 2px 8px #0001` shadow;
  - centered over the pin, its bottom 21 px above the pin center.

  The labels never catch the pointer.

**Overlays**

- **FR-007**: Unless hidden for the phone preview, the map label (`.map-label`) MUST sit 18 px
  from the top and 17 px from the right:
  - white, with a 1 px `#e0e6e0` border, a 7 px radius, 10 × 13 px padding and a
    `0 2px 4px #0001` shadow;
  - in 10 px text: the live dot, the city name, "/" in `#abb4ad`, and "خريطة المسار", 8 px apart.
- **FR-008**: The tools (`.map-tools`) MUST sit 16 px from the left and 18 px from the top:
  - a column of three white 36 × 37 px buttons, each with a 1 px `#edf0ec` bottom border;
  - a 7 px radius and a `0 2px 5px #0001` shadow on the column;
  - 19 px Lucide icons: Plus "تكبير", Minus "تصغير", LocateFixed "توسيط المدينة";
  - each button is a focusable button with that title as tooltip and accessible name, and
    changes the zoom by exactly one step or re-centers.
- **FR-009**: Unless hidden for the phone preview, the hint (`.map-note`) MUST sit 30 px above the
  bottom, centered:
  - `#fffef9ed` background, with a 6 px radius, 10 × 13 px padding and a `0 2px 6px #0001`
    shadow;
  - a 15 px MousePointer2 icon, then the text of User Story 4 at 9 px, on one line, 8 px apart;
  - it never catches the pointer.
- **FR-010**: The attribution (`.attribution`) MUST sit in the bottom-right corner:
  - "© OpenStreetMap contributors" in 9 px Arial, on `#ffffffbd`, with 3 px padding;
  - it is a link that opens `https://www.openstreetmap.org/copyright` in a new tab.
- **FR-011**: When any tile fails to load, the error banner (`.map-error`) MUST appear and stay
  for as long as the map is shown:
  - 70 px from the top and 15 px from both sides;
  - `#fff3d9`, 10 px padding, 10 px centered text.

**Pointer behavior** (the `MapCanvas` handlers, value for value)

- **FR-012**: Pressing on a tool button or the attribution MUST NOT start anything on the map.
  Pressing anywhere else (the label, the hint, the error banner, or the map itself) starts a
  press.
- **FR-013**: A press becomes a drag once the pointer has moved more than 4 px in total
  (`|dx| + |dy| > 4`).
- **FR-014**: A press that started on a pin:
  - **editable mode**: MUST report `onMove(pointId, lat, lng)` with the pointer's map position on
    every pointer move, from the first move;
  - **read-only mode**: MUST do nothing.

  It never pans the map.
- **FR-015**: A press that started off a pin MUST pan the map once it is a drag. The point under
  the pointer at the press stays under the pointer.
- **FR-016**: Releasing a press that started off a pin, was not a drag, and happened in add mode
  MUST report `onAdd(lat, lng)` with the release position. Any other release adds nothing. A
  cancelled press does nothing.
- **FR-017**: The cursor MUST be:
  - grab on the map;
  - crosshair in add mode;
  - move on any pin (as `.pin {cursor:move}`, also in read-only mode);
  - pointer on the tools and the attribution.
- **FR-018**: The mouse wheel over the map MUST scroll the page and never zoom the map. Touch drags
  on the map MUST pan the map and not scroll the page. Keyboard arrows MUST NOT move the map.
  Map navigation stays reachable from the keyboard through the tool buttons.
- **FR-019**: Each pin MUST show a hover tooltip with its name, followed by " — اسحب لتعديل
  الموقع" in editable mode.

**Camera**

- **FR-020**: The map MUST re-center on the city at zoom 14 when the city or the screen's
  re-center counter (`focus`) changes, and when "توسيط المدينة" is pressed.
- **FR-021**: Re-centering and the zoom tools MUST animate smoothly (deviation D1):
  - targets within about two map sizes glide;
  - farther targets jump;
  - with reduced motion everything is instant;
  - a new target interrupts a running glide;
  - a press on the map stops it.
- **FR-022**: Screens MAY give the map a starting camera and receive camera changes, so the view
  can be kept when the admin switches between the routes screen and the editor (where the
  original keeps one map instance).

**Quality**

- **FR-023**: Panning and pin dragging MUST stay at 60 fps with the demo route. The map MUST NOT
  rebuild its tiles when only pins or the line change.
- **FR-024**: All texts MUST come from the existing Arabic text catalogue, and all URLs from the
  existing URL constants.

### Key Entities

- **Map scene**: what a screen asks the map to draw:
  - the city (id, name, center);
  - the optional route color;
  - its points in order (id, name, position).

  The city id is what re-centering watches.
- **Map mode**: read only, editable, or adding (adding implies editable). Plus whether the label
  and hint are shown (hidden in the phone preview).
- **Camera**: center and zoom (5–18), owned by the map and optionally reported to the screen.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At the same map size, the demo route drawn by the port matches the original:
  - the pin centers are within 1 px of the original positions at zoom 14;
  - the line, pin, label and overlay sizes and colors equal the CSS values.
- **SC-002**: For every pointer sequence in User Story 3 (press/move/release on a pin, on the map,
  on the controls, below and above the 4 px threshold, in each of the three modes), the reported
  `onAdd` / `onMove` calls are exactly those of the original handlers.
- **SC-003**: Panning and dragging a pin run at 60 fps in a typical laptop browser: at most 1 long
  frame per second of continuous dragging.
- **SC-004**: Tool and re-center glides finish within 400 ms, and end exactly at the target center
  and integer zoom.
- **SC-005**: Over the map, the wheel scrolls the page 100% of the time, and the map zoom never
  changes from the wheel.
- **SC-006**: A failed tile shows the error banner within one frame of the failure.

## Assumptions

- **Tiles and network**: the original uses the public OpenStreetMap tile server. Production use is
  a backend and policy decision, so the URL stays in one constant with a `TODO(backend)` note. On
  the web the browser sets the request's user agent.
- **Inputs from the screens**: the screens (phases 006–007) supply the city, route, mode, focus and
  heights, and turn `onAdd` / `onMove` into workspace events. This phase validates the map in a
  test host only.
- **Primary pointer only**: the map reacts to the primary mouse button and to touch and pen. A
  right-button drag in the original also pans; here it does nothing, and the browser's context
  menu is unaffected.
- **Tile coverage**: the original requests tiles even outside the world (it may then show the
  error banner near the antimeridian). The port requests only valid tiles. For the cities used,
  both show the same.
- **Camera after a screen change**: in the original, one map instance stays mounted between the
  routes screen and the editor, so the view survives that switch. Here each screen has its own
  map. FR-022 lets the screens keep the view, and phase 006–007 decide how.

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | Zoom tools and re-centering glide (about 300 ms) instead of jumping. Tiles fade in as they load. | Constitution IV (motion). Far jumps and reduced motion stay instant. The final view is identical. |
| D2 | Tool buttons get the shared hover color and focus ring. The original's plain buttons have neither. | Constitution V (hover and visible focus on every control). |

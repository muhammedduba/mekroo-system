# Feature Specification: Route Editor

**Feature Branch**: `007-route-editor`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Route edit screen exactly as page.tsx (tab "edit"): back button to routes (exits add mode), draft indicator text, layout map | details (1fr/360, 300 at ≤1200, single column at ≤1000); details form: delete route with confirmation, name, code (LTR), color picker shown as a swatch field, status select (activating with fewer than 2 points is refused with the toast "أضف نقطتين على الأقل لتفعيل المسار"), speed clamped 1–120; points section with count and add-point toggle ("إضافة نقطة" / "إنهاء الإضافة") and its hint; points shown bottom-up (origin at the bottom) with index badge in route color, inline name, delete (demotes to draft when it leaves fewer than 2), role label, up/down arrows (up disabled on the last, down on the first; up increases the index), expandable "الإحداثيات ومدة التوقف" with lat (−85..85), lng (−180..180) and stop (0..60 step 0.5); 2-column points grid at ≤1000; estimate note. The map is editable: drag pins, add points at the end named "نقطة n" with stop 0.5. Animated reorder, expand/collapse and add/remove."

## Context

The "تعديل المسار" screen (address `/routes/edit`) is the `tab === 'edit'` part of `Home()` in
`reference/web/app/page.tsx`:
- the toolbar with the back button and the draft indicator;
- the `.editor.edit-screen` grid of two panes: the map area and the details form.

It is styled by the `.toolbar`, `.edit-indicator`, `.editor`, `.edit-screen`, `.map-area`,
`.map-bottom`, `.details`, `.details-heading`, `.two-col`, `.points-heading`, `.hint`, `.points`,
`.point*` and `.estimate-note` rules of `reference/web/app/globals.css`.

This phase ports it with no visual or behavioral change (Constitution I and II), on top of:
- the workspace of phase 002, which already holds every editing rule: field changes and clamps,
  the activation guard, the confirmed delete, point add / move / rename / delete / reorder, and
  the coordinate and stop clamps;
- the frame and addresses of phase 003;
- the shared map of phase 005;
- the map area, bottom bar, phone preview and camera memory of phase 006.

It adds motion for the point list (reorder, add, remove) and the coordinates disclosure
(Constitution IV).

User: the network administrator, on any width from phone (≤650) to wide desktop (≥1550).

## Clarifications

### Session 2026-10-22

- Q: How should the route colour field open its picker? → A: The browser's own colour picker,
  opened from a swatch field that looks like Chrome's `<input type="color">`, with live updates.
- Q: The phase prompt asks for a 2-column points grid at ≤1000, but the CSS cascade keeps one
  column (`.points.bottom-up {display:flex}` beats the ≤1000 `.points {display:grid}`). Which wins?
  → A: The CSS: one column at every width.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Edit a route's details (Priority: P1)

The admin opens "تعديل المسار" (from "تعديل المسار" on the routes screen, or right after creating a
route) and sees, under the page heading:
- **Toolbar**: the button "العودة إلى عرض المسارات" (ArrowUpRight) on the right, and the text
  "التعديلات تبقى مسودة حتى الضغط على حفظ التغييرات" on the left.
- **Panes**, in one white bordered frame, right to left:
  - **map area**: the editable map of the selected route, and the bottom bar of phase 006;
  - **details**: "تفاصيل المسار" with a delete icon, then the form and the points.

The form shows:
- "اسم المسار": the route name;
- "رمز المسار" (left to right) and "لون الخط" (a colour swatch), side by side;
- "الحالة" (a select: "مسودة" / "نشط") and "السرعة (كم/س)" (a number), side by side.

Every change applies at once everywhere (map, bottom bar, the routes screen, the dashboard) and
marks the workspace unsaved.

**Why this priority**: editing routes is the purpose of the admin.

**Independent Test**: open `/routes/edit` on "دائري شمالي", change each field, and compare the
network and the screen with the original.

**Acceptance Scenarios**:

1. **Given** "دائري شمالي", **When** the admin types a new name, **Then** the bottom bar and the
   map label follow on each key, and the save state reads "تغييرات غير محفوظة".
2. **Given** the code field, **When** the admin types, **Then** the text runs left to right and
   the code updates on each key.
3. **Given** the colour swatch, **When** the admin clicks it (or presses Enter / Space on it),
   **Then** the browser's colour picker opens at the swatch, and every colour picked recolours the
   swatch, the line, the pins, the bus icon and the point badges live.
4. **Given** a route with fewer than 2 points, **When** the admin chooses "نشط", **Then** the
   status stays "مسودة" and the toast "أضف نقطتين على الأقل لتفعيل المسار" appears. With 2 or
   more points, it becomes "نشط".
5. **Given** the speed field, **When** the admin types 500, **Then** it shows and keeps 120; an
   empty field or 0 gives 1; Arrow Up / Down step by 1 within 1–120.
6. **Given** the delete icon "حذف المسار", **When** pressed, **Then** the confirmation
   "حذف هذا المسار وجميع نقاطه؟" opens. Confirming removes the route and leaves no selection (the
   empty state, the city map without a bar). Cancelling changes nothing.
7. **Given** the back button, **When** pressed, **Then** the routes screen opens at `/routes`,
   add mode turns off, and the edits stay (unsaved).

---

### User Story 2 - Manage the points (Priority: P1)

Under the form, the points section shows:
- **Heading**: "نقاط المسار" with the count, and the small toggle "إضافة نقطة" (Plus), which
  becomes the primary "إنهاء الإضافة" (Check) while add mode is on.
- **Hint**: "الانطلاق في الأسفل. حرّك النقاط بالأسهم لتغيير ترتيب الرحلة.", or
  "انقر على الخريطة بالترتيب المطلوب." while adding.
- **Points**, bottom-up: the origin (`nodes[0]`) at the bottom, the destination at the top. Each
  point card shows:
  - a ringed index badge (`i + 1`) in the route colour;
  - the inline name field (labelled "اسم النقطة" for assistive technology);
  - the delete X "حذف النقطة";
  - the role: "نقطة الانطلاق" (first in travel order, checked first), "نقطة الوصول" (last), or
    "نقطة مرور";
  - the arrows "تحريك لأعلى" (disabled on the last point) and "تحريك لأسفل" (disabled on the
    first point);
  - the closed disclosure "الإحداثيات ومدة التوقف", which opens to "خط العرض", "خط الطول" and
    "التوقف (دقيقة)".
- **Estimate note**: a clock and "التقدير يعتمد على المسافة بين النقاط والسرعة والتوقفات. أضف
  نقاطًا عند المنعطفات لمطابقة الشوارع.".

**Why this priority**: the points are the route.

**Independent Test**: on "دائري شمالي" (7 points), rename, reorder, open the coordinates, edit
them, and delete points; check the order, roles, badges, map and minutes after each step.

**Acceptance Scenarios**:

1. **Given** "دائري شمالي", **When** the editor shows, **Then** the top card is "7 مشفى الرازي —
   نقطة الوصول" and the bottom card is "1 ساحة الجامعة — نقطة الانطلاق"; the top card's up arrow
   and the bottom card's down arrow are disabled.
2. **Given** point 3, **When** the admin presses "تحريك لأعلى", **Then** it becomes point 4 (it
   swaps with its upper neighbour), the cards animate to their new places, the map line follows,
   and the focus stays on the moved card's arrow.
3. **Given** a point card, **When** the admin types in its name, **Then** the name updates on the
   map label (first and last pins) and in the preview.
4. **Given** "الإحداثيات ومدة التوقف", **When** clicked, **Then** it expands smoothly to the three
   fields and the marker turns; clicking again collapses it. Each card keeps its own open state
   while the points are reordered.
5. **Given** the coordinate fields, **When** the admin types 100 in "خط العرض", **Then** it keeps
   85 (−85..85); "خط الطول" keeps −180..180; "التوقف (دقيقة)" keeps 0..60 and steps by 0.5 with
   the arrows. The pin and the minutes follow each change.
6. **Given** an active route with 2 points, **When** the admin deletes one, **Then** the route goes
   back to "مسودة". A route of 3 or more points keeps its status.
7. **Given** the point toggle, **When** the admin presses "إضافة نقطة", **Then** add mode turns on:
   the button becomes "إنهاء الإضافة", the hint changes, and the map shows the crosshair and the
   note "انقر على الخريطة لإضافة نقطة جديدة".

---

### User Story 3 - Draw on the map (Priority: P1)

The map of the editor is editable:
- dragging a pin moves that point live (the coordinates fields follow);
- dragging the map pans it;
- in add mode, a click (a press that moves 4 px or less) appends a point at that place, named
  "نقطة {n}" (`n` = the new count) with a 0.5 minute stop.

The map note reads "اسحب الخريطة للتنقل • اسحب النقاط لتعديلها" out of add mode, as in phase 005.
The camera is kept when going back and forth with the routes screen.

**Why this priority**: drawing on the map is the fastest way to build a route.

**Independent Test**: turn on add mode, click 3 places, drag one pin, and check the new points,
their names, stops, order and the coordinates fields.

**Acceptance Scenarios**:

1. **Given** a new route (no points) opened with add mode on, **When** the admin clicks the map
   three times, **Then** "نقطة 1", "نقطة 2" and "نقطة 3" appear (each with a 0.5 stop), in that
   travel order, the newest at the top of the list, each card entering with motion.
2. **Given** a pin, **When** the admin drags it, **Then** the point follows the pointer, and its
   open coordinates fields show the new values.
3. **Given** add mode, **When** the admin drags the map, **Then** it pans and no point is added.
4. **Given** "معاينة" in the bottom bar, **When** pressed, **Then** the phone preview of phase 006
   opens with the edited route.

---

### User Story 4 - Same screen at every width (Priority: P1)

| Width | Columns | Notes |
|---|---|---|
| > 1200 (including ≥1550) | map (at least 350), details 360 | the details stop at 850 px and scroll; the map at least 650 px |
| ≤1200 | map (at least 280), details 300 | the bottom bar hides time and km |
| ≤1000 | one column | the details move under the map, full width, with a top border and no height limit |
| ≤650 | one column | the toolbar stacks (the back button full width, the indicator 9 px); the map area is 520 px tall with the map at least 450 px; the name label gets 10 px above it |

At ≥1550 the editor keeps map | 360: the more specific `.editor.edit-screen` rule wins over the
`@media(min-width:1550px) .editor` columns, and `.edit-screen .details` keeps 850 over the ≥1550
`.details` 800. Only the frame's minimum height grows, from 670 to 720.

The points stay in one column at every width: `.points.bottom-up` wins over the ≤1000
`.points {display:grid}` rule (clarified, against the phase prompt).

**Why this priority**: the screen must work at every width the original supports.

**Independent Test**: measure the panes, form and point cards at 650, 1000, 1200, 1550 and 360 px.

**Acceptance Scenarios**:

1. **Given** each width, **When** the screen shows, **Then** the column widths and visible parts
   match the table.
2. **Given** many points, **When** above 1000 px, **Then** the details pane stops at 850 px and
   scrolls inside, and both panes share the row height.

---

### Edge Cases

- **No route selected** (the city has none, or it was just deleted): the details show the map-pin
  empty state "اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم."; the map shows the city alone,
  editable but with nothing to drag, and a click in add mode adds nothing; no bottom bar.
- **No points**: the list is empty between the hint and the estimate note; the arrows, badges and
  roles are absent; the map has no pins and no line.
- **One point**: it is the origin ("نقطة الانطلاق"), and both of its arrows are disabled.
- **Two points**: the bottom one is the origin and the top one the destination.
- **Opening `/routes/edit` directly** (address bar, reload): the editor shows the selected route
  of the current city, with add mode off.
- **Reorder with an open disclosure or a focused field**: the card keeps its open state and its
  focus while it moves.
- **Fast typing in number fields**: a text the browser cannot parse yet ("-", "1e") is kept and
  not committed, as in phase 001.
- **Picker while the route changes**: colours picked after the route was deleted or changed apply
  to the current route only, like the original `update()`; with no route they change nothing but
  still mark the workspace unsaved (the original behavior of `update`).
- **Long names**: the name field scrolls inside; the point name field is bare and scrolls inside.
- **Leaving with unsaved edits**: the leave-page warning of phase 003 applies.

## Requirements *(mandatory)*

### Functional Requirements

**Toolbar**

- **FR-001**: The toolbar MUST follow `.toolbar` as in phase 006 (space between, centered, 15 px
  gap, 22 px above with the collapsed margin, 16 px below; a stretched column at ≤650), with:
  - the `.button` "العودة إلى عرض المسارات" with ArrowUpRight 17, full width at ≤650;
  - the `.edit-indicator` text (10 px `#91a095`, 9 px at ≤650).
- **FR-002**: The back button MUST open the routes screen and turn add mode off (the workspace
  `backToRoutes` event). Edits are kept.

**Panes**

- **FR-003**: The panes MUST sit in the `.editor` frame of phase 006 (white, 1 px `#e1e7e3`
  border, 12 px radius, clipped, at least 670 px tall, 720 at ≥1550), with the columns of User
  Story 4. Both panes in a row take the row height.
- **FR-004**: The map area MUST be the shared map area of phase 006:
  - the map in editable mode, or adding mode while add mode is on;
  - at least 650 px tall (450 at ≤650);
  - the bottom bar with the preview button (only with a route);
  - at ≤650 a 520 px area;
  - the camera kept from the routes screen for the same city.
- **FR-005**: The details pane (`.details`) MUST have a 1 px `#e4eae5` right border, 0 × 18 px
  padding, and an 850 px height limit with its own scroll; at ≤1000 it spans the full width below
  with a top border and no limit.

**Details form**

- **FR-006**: The heading (`.details-heading`, 18 px vertical padding, 12 px) MUST show
  "تفاصيل المسار" in bold and the danger icon button "حذف المسار" (Trash2 16). Pressing it MUST
  ask "حذف هذا المسار وجميع نقاطه؟" and, once confirmed, remove the route and clear the selection
  (the workspace `routeDeleteRequested` event).
- **FR-007**: "اسم المسار" MUST be a labelled dense field (`.details>label`: 14 px below, plus
  10 px above at ≤650) bound to the name, with no length limit, as in the original.
- **FR-008**: The two `.two-col` rows (2 equal columns, 10 px gap, 10 px vertical margin) MUST hold:
  - "رمز المسار": a dense field, left to right;
  - "لون الخط": the colour swatch field: 35 px tall, the field border and radius, 4 px padding,
    and inside a 4 × 2 px inset swatch of the route colour with a 1 px `#777777` border. Pressing
    it (pointer, Enter or Space) MUST open the browser's own colour picker at the swatch and send
    every picked colour (`#rrggbb`) to the workspace as it changes;
  - "الحالة": a dense select of "مسودة" and "نشط"; choosing "نشط" with fewer than 2 points MUST
    keep "مسودة" and show the toast "أضف نقطتين على الأقل لتفعيل المسار";
  - "السرعة (كم/س)": a dense number field clamped to 1–120 on each change.
- **FR-009**: All form fields MUST use the dense style (`.details input, .details select`: 10 px,
  9 px padding) with 11 px `#687970` labels 7 px above.

**Points**

- **FR-010**: The points heading (`.points-heading`: 1 px `#e7ece7` top border, 19 px margin and
  padding, 11 px) MUST show "نقاط المسار" in bold with the count (9 px `#9aaba0`, 5 px after a
  space), and the `.button.small` toggle: "إضافة نقطة" with Plus 15, or the primary
  "إنهاء الإضافة" with Check 15 while adding. The toggle MUST flip add mode.
- **FR-011**: The hint (`.hint`, 8 px, 10 px above, 15 px below) MUST read the add hint while
  adding and the reorder hint otherwise.
- **FR-012**: The points MUST be listed bottom-up (`nodes[0]` at the bottom), one column at every
  width. Each card (`.point`: 1 px `#e4eae5` border, 8 px radius, 8 px padding, 8 px vertical
  margins that do not collapse) MUST show:
  - **top row** (7 px gap): the 20 px ring badge (`.point-index`: 1 px `#d9e8dd` border, Arial 11,
    route colour) with `i + 1`; the bare name field (10 px, 4 px vertical padding, transparent,
    no border) labelled "اسم النقطة"; the icon button "حذف النقطة" (X 14);
  - **meta row** (27 px start padding, 3 px gap): the role (8 px `#9ba79e`) at the start, then the
    "تحريك لأعلى" (ArrowUp 13) and "تحريك لأسفل" (ArrowDown 13) buttons (3 px padding,
    `#84998a`, 40% opacity and a not-allowed cursor when disabled);
  - **disclosure** (`.point details`: 9 px `#9ba99f`, 8 × 2 px padding above): the summary
    "الإحداثيات ومدة التوقف" (8 px, pointer) with its triangle marker, closed by default; open, a
    `.two-col` of "خط العرض" and "خط الطول", then "التوقف (دقيقة)".
- **FR-013**: The roles MUST be "نقطة الانطلاق" for index 0 (checked first), "نقطة الوصول" for the
  last index, and "نقطة مرور" otherwise.
- **FR-014**: "تحريك لأعلى" MUST swap the point with the next index (`step +1`), and MUST be
  disabled on the last point; "تحريك لأسفل" MUST swap with the previous index (`step −1`), and
  MUST be disabled on the first.
- **FR-015**: "حذف النقطة" MUST remove the point; when the route had 2 points or fewer, its status
  MUST become draft.
- **FR-016**: The point fields MUST send each change to the workspace: the name as typed; the
  latitude clamped to −85..85 and the longitude to −180..180 (arrow step 0.00001); the stop
  clamped to 0..60 (arrow step 0.5).
- **FR-017**: The estimate note (`.estimate-note`: 8 px gap, 17 px vertical margin, `#9bac9f`)
  MUST show Clock 15 and the note text (8 px, line height 1.9).
- **FR-018**: Without a selected route, the pane MUST show the `.empty` box with MapPin and
  "اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم.".

**Map**

- **FR-019**: In add mode, a map click MUST append a point at the clicked place named
  "نقطة {count + 1}" with a 0.5 minute stop (the workspace `pointAdded` event). A pin drag MUST
  move its point (the workspace `pointMoved` event). Both apply only with a selected route.

**Motion and web feel**

- **FR-020**: Reordering MUST slide the swapped cards to their new places; a new point MUST grow
  and fade in; a deleted point MUST shrink and fade out; the disclosure MUST expand and collapse
  smoothly with a turning marker. All within 300 ms, at 60 fps, and instant with reduced motion
  (short fades only).
- **FR-021**: Every control MUST have a pointer cursor (not-allowed when disabled), hover feedback,
  a visible focus ring, and a name for assistive technology: the delete buttons, arrows and the
  colour field by their titles, the point name by "اسم النقطة", the disclosure as an expandable
  button with its state.
- **FR-022**: All texts MUST come from the existing Arabic text catalogue.

### Key Entities

- **Editor view state** (derived from the workspace):
  - the current city;
  - the selected route of that city (or none) with its points, minutes and km;
  - add mode;
  - whether the error banner is the last block above the toolbar.
- **Map camera memory** (phase 006): shared with the routes screen.
- **Disclosure state**: per point card, closed by default, kept while the card exists.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At 650, 1000, 1200 and 1550 px, the column widths, paddings, form layout, point card
  layout and minimum heights match `globals.css`, verified by automated layout tests. There is no
  overflow from 360 px to 2560 px.
- **SC-002**: For the demo network and prepared routes (no points, one point, two points, 20
  points, long names), every index, role, disabled arrow, clamp, status change and minute equals
  the original rules.
- **SC-003**: Each edit reaches its result in one action, by mouse or keyboard: renaming, recoding,
  recolouring, changing status or speed, deleting the route, toggling add mode, adding a point by
  click, dragging a pin, renaming / reordering / deleting a point, and editing its coordinates or
  stop.
- **SC-004**: Reorder, add, remove and disclosure animations finish within 300 ms at 60 fps.
  Reduced motion leaves only short fades.
- **SC-005**: Screen readers announce every control of the editor with its Arabic name, the
  disabled arrows as disabled, and the disclosure with its expanded state.

## Assumptions

- **Rules**: all of them already live in the phase 002 workspace (`backToRoutes`,
  `routeNameChanged`, `routeCodeChanged`, `routeColorChanged`, `routeStatusChanged`,
  `routeSpeedChanged`, `routeDeleteRequested`, `addModeToggled`, `pointAdded`, `pointMoved`,
  `pointRenamed`, `pointDeleted`, `pointsReordered`, `pointLatChanged`, `pointLngChanged`,
  `pointStopChanged`), with their tests. This phase renders them and sends the events.
- **Confirm dialog**: the in-app confirmation of phase 001 replaces `window.confirm` (approved
  deviation).
- **Colours**: route colours are `#rrggbb` (data contract), which is what the browser picker
  returns.
- **Shared pieces**: the map area, bottom bar, preview and camera memory come from phase 006 and
  gain only the editor options (editable mode, the editor heights).

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | Point cards slide when reordered, grow and fade in when added, shrink and fade out when deleted; the disclosure expands and collapses with a turning marker. The original changes instantly. | Constitution IV. The final states are identical. |
| D2 | The colour field draws Chrome's colour input (field box and inset swatch) in Flutter, and opens the browser's own picker through a hidden colour input placed over it. It has a pointer cursor and a focus ring. | Flutter draws no native inputs. The picker itself is the browser's (clarified), so picking behaves exactly as in the original. |
| D3 | The point arrows and the disclosure summary get hover feedback and pointer cursors. | Constitution V (hover states on every control). |

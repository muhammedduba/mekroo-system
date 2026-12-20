# Feature Specification: Routes Screen

**Feature Branch**: `006-routes-view`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Routes browsing screen exactly as page.tsx (tab "routes"): toolbar with city select (changing city selects its first route and exits add mode), route count chip, search by name or code, "مسار جديد" button; three-pane layout (route list | map area | summary) with column widths per breakpoint from globals.css (220/1fr/286, 250/1fr/320 at ≥1550, 180/1fr/250 at ≤1200, 170/1fr with summary below at ≤1000, horizontal card strip at ≤650); route cards (tinted bus icon, name, points count and estimated minutes, code in route color, status dot, animated selected state), empty state and list footer; map area using the shared map in read-only mode plus bottom bar (name, code, points, minutes, km, preview button); summary pane (status chip, title, code/time/distance/points grid, "تعديل المسار" button, reversed point list with dashed connectors and origin/destination/stop labels). New-route modal (blurred overlay, name required ≤100, code LTR required ≤20; on create: select it, clear search, enable add mode, open the edit screen). Phone preview overlay (380×800 frame, read-only map, sheet with reversed points). Animated modal/overlay and list transitions."

## Context

The "المسارات" screen (address `/routes`) is the `tab === 'routes'` part of `Home()` in
`reference/web/app/page.tsx`:
- the toolbar;
- the `.editor.view-screen` grid of three panes;
- the new-route modal;
- the phone preview.

It is styled by the `.toolbar`, `.city-select`, `.search`, `.editor`, `.route-list`,
`.route-card`, `.map-area`, `.map-bottom`, `.details`, `.route-summary`, `.read-point`,
`.overlay`, `.modal` and `.phone*` rules of `reference/web/app/globals.css`.

This phase ports it with no visual or behavioral change (Constitution I and II), on top of:
- the workspace of phase 002, which already holds every rule used here: city change, search,
  selection, route creation;
- the frame and addresses of phase 003;
- the shared map of phase 005.

It adds motion for the list, the selection, the summary and the dialogs (Constitution IV).

The editor screen (`/routes/edit`) is phase 007. Its map area, bottom bar and phone preview are the
same as here, so this phase builds them as shared pieces.

User: the network administrator, on any width from phone (≤650) to wide desktop (≥1550).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Browse a city's routes (Priority: P1)

The admin opens "المسارات" and sees, under the page heading:
- **Toolbar**:
  - on the right: the city select (Building2 icon, the city name in bold, a chevron) and a chip
    "{n} مسارات";
  - on the left: the search field "ابحث عن اسم أو رمز المسار…" and the primary button
    "مسار جديد".
- **Panes**, in one white bordered frame, right to left:
  - **route list**: "مسارات {city}" with the count, the route cards, and the footer
    "ألوان مطابقة لخطوط التطبيق";
  - **map area**: the city map with the selected route, and the bottom bar;
  - **summary** of the selected route.

Each route card shows:
- a tinted bus icon in the route color;
- the name;
- "{n} نقاط • {m} دقيقة تقريبًا";
- the code in the route color (Arial);
- the status "● نشط" or "● مسودة" in the bottom corner.

The selected card has a light green background and border. Choosing another card selects that
route everywhere: the map, the bottom bar and the summary.

**Why this priority**: this is the screen the admin uses to look at the network.

**Independent Test**: open `/routes` with the demo network at 650, 1000, 1200 and 1550 px and
compare with the original: toolbar, panes, cards, selection, map and summary.

**Acceptance Scenarios**:

1. **Given** the demo network, **When** `/routes` opens, **Then**:
   - the toolbar reads "حلب" and "2 مسارات";
   - the list shows "دائري شمالي" (selected) and "باص القلعة", with their points and minutes;
   - the map shows "دائري شمالي";
   - the summary shows its details.
2. **Given** the list, **When** the admin clicks "باص القلعة", **Then** that card becomes
   selected, and the map, bottom bar and summary switch to it.
3. **Given** the city select, **When** the admin picks "دمشق", **Then**:
   - its first route becomes the selection (none in the demo);
   - add mode turns off;
   - the map re-centers on دمشق;
   - the list shows "لا توجد مسارات. أضف مسارًا جديدًا أو غيّر البحث.".
4. **Given** the search field, **When** the admin types "A/6", **Then**:
   - only routes whose "name code" contains the text stay;
   - the chip and the list count follow;
   - the selection does not change (the summary may show a route that is filtered out of the
     list, as in the original).
5. **Given** keyboard use, **When** the admin tabs to a card and presses Enter, **Then** the card
   is selected, and the focus ring is visible.

---

### User Story 2 - Read a route's summary and points (Priority: P1)

The summary pane shows:
- "ملخص المسار" with a status chip ("نشط" green, or "مسودة" sand);
- the route name as a title;
- a two-by-two grid: "رمز الخط" (in the route color), "الوقت المتوقع" "{m} دقيقة", "المسافة
  التقريبية" "{km} كم", "عدد النقاط" "{n}";
- the primary button "تعديل المسار";
- "تسلسل نقاط المسار" with an up arrow, and the hint "الانطلاق من الأسفل، والوصول في الأعلى.";
- the points from the destination (top) to the origin (bottom):
  - each one is a ringed number in the route color, its name, and its role;
  - the roles are "نقطة الوصول", "نقطة مرور" and "نقطة الانطلاق";
  - dashed connectors join consecutive points.

With no points, the pane shows "لم تضف نقاطًا لهذا المسار بعد.". With no selected route, it shows
the map-pin empty state "اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم.".

Under the map, the bottom bar shows:
- the tinted bus icon, the name, and "{code} · {n} نقاط";
- the time "{m} دقيقة" with a clock icon, and "{km} كم" (both hidden at ≤1200);
- the button "معاينة".

**Why this priority**: it is the reason to select a route.

**Independent Test**: select each demo route and compare the summary, the point order, the roles,
the numbers and the bottom bar with the original formulas.

**Acceptance Scenarios**:

1. **Given** "دائري شمالي" (7 points), **When** the summary shows, **Then**:
   - the first row is "7 مشفى الرازي — نقطة الوصول" and the last is "1 ساحة الجامعة — نقطة
     الانطلاق";
   - the five in between read "نقطة مرور", with dashed connectors between rows except after the
     last.
2. **Given** a route with one point, **When** the summary shows, **Then** its single row reads
   "1 … نقطة الانطلاق".
3. **Given** a route, **When** the summary shows, **Then** the minutes and km equal the shared
   formulas, and the km has one decimal.
4. **Given** "تعديل المسار", **When** pressed, **Then** the edit screen opens at `/routes/edit`
   with add mode off.

---

### User Story 3 - Create a route (Priority: P1)

"مسار جديد" opens a modal over a dark blurred backdrop:
- the title "إضافة مسار جديد", with a close X;
- "اسم المسار": required, at most 100 characters, placeholder "مثال: دائري جنوبي", focused
  first;
- "رمز المسار": required, at most 20 characters, left to right, placeholder "A/2";
- the primary button "إنشاء المسار".

Submitting, by the button or Enter:
1. creates the route in the current city: draft, green, 20 km/h, no points, with the trimmed
   name and code;
2. selects it;
3. clears the search;
4. turns on add mode;
5. opens the edit screen.

An empty field blocks the submit and points the admin at it. A name of only spaces does nothing
and keeps the modal open, as in the original.

**Why this priority**: it is the only way to add routes.

**Independent Test**: open the modal, try empty fields, then create a route; check the network,
the selection, the search, add mode and the address.

**Acceptance Scenarios**:

1. **Given** the modal, **When** the admin submits with an empty name, **Then** nothing is
   created, the name field is focused, and the message "يُرجى ملء هذا الحقل." appears next to it.
2. **Given** a name and code, **When** the admin presses Enter or "إنشاء المسار", **Then**:
   - the route is created and selected;
   - the search is empty;
   - add mode is on;
   - the address is `/routes/edit`;
   - the workspace is unsaved.
3. **Given** the modal, **When** the admin presses the X (or Esc), **Then** it closes with no
   change. A click on the backdrop does nothing, as in the original.
4. **Given** 120 typed characters in the name, **When** typing, **Then** only the first 100 are
   kept. The code keeps 20.

---

### User Story 4 - Preview the route on a phone (Priority: P2)

"معاينة" opens a phone frame over the backdrop:
- **Frame**: 380 × 800 at most 90% of the window height (85% at ≤650), with a 7 px dark border
  and a 40 px radius.
- **Top bar**: "9:41" and a close X, left to right.
- **Map**: the read-only route map, 330 px tall, without its label and hint.
- **Sheet**:
  - the title in the route color: bus icon, name, and the code at the far end;
  - "{m} دقيقة تقريبًا · {km} كم";
  - the points from the destination down to the origin: a colored dot and the name, with
    "الوصول" and "الانطلاق" tags at the far end;
  - the note "معاينة بيانات المسار — ليست رحلة محسوبة بين وجهتين".

A click outside the phone, the X, or Esc closes it. The frame scrolls when its content is taller.

**Why this priority**: a helpful check, but no data changes.

**Independent Test**: open the preview for both demo routes and for a one-point route; close it
in each way.

**Acceptance Scenarios**:

1. **Given** "دائري شمالي", **When** the preview opens, **Then**:
   - the sheet lists "مشفى الرازي — الوصول" first and "ساحة الجامعة — الانطلاق" last;
   - the map shows the route;
   - the summary line matches the bottom bar values.
2. **Given** a one-point route, **When** the preview opens, **Then** its row carries both
   "الانطلاق" and "الوصول", as in the original.
3. **Given** the preview, **When** the admin clicks outside the phone, **Then** it closes. A
   click inside does not close it.

---

### User Story 5 - Same screen at every width (Priority: P1)

| Width | Columns | Notes |
|---|---|---|
| > 1200 (including ≥1550) | list 220, map, summary 286 | the map at least 280 |
| ≤1200 | list 180, map, summary 250 | the map at least 240; the cards keep only the icon column, with the code and status in the bottom corners; the bottom bar hides time and km |
| ≤1000 | list 170, map | the summary moves below both, full width, with a top border and no height limit |
| ≤650 | one column | the toolbar stacks; search 65%; the list becomes a horizontal strip of cards of at least 180 px, without heading or footer; the map area is 500 px tall |

At ≥1550 the routes screen keeps 220 / 1fr / 286: the more specific `.editor.view-screen` rule wins
over the `@media(min-width:1550px) .editor` columns. Only the frame's minimum height grows, from
670 to 720.

**Why this priority**: the screen must work at every width the original supports.

**Independent Test**: measure the panes, cards and toolbar at 650, 1000, 1200, 1550 and 360 px.

**Acceptance Scenarios**:

1. **Given** each width, **When** the screen shows, **Then** the column widths and the visible
   parts match the table.
2. **Given** a tall summary, **When** above 1000 px, **Then** the summary pane stops at 750 px
   (800 at ≥1550) and scrolls inside. All panes share the row height, which is at least the frame
   minimum.

---

### Edge Cases

- **No route selected** (empty city, or the selection deleted): the bottom bar and preview are
  hidden, the map shows the city alone, and the summary shows its empty state.
- **The selection filtered out by the search**: it stays selected and shown, as in the original
  (`line` ignores the search).
- **Many routes**: the list grows the pane row. At ≤650 the strip scrolls sideways.
- **Long names and codes**:
  - cards wrap the name;
  - the code and status stay readable;
  - the summary title wraps;
  - the bottom bar keeps the button visible.
- **Changing the city with the preview open**: impossible, because the preview covers the screen.
- **Unsaved edits**: they show everywhere at once (the same workspace). A new route marks the
  workspace dirty.
- **Leaving and returning**: the camera of the map is kept when switching between the routes
  screen and the editor, as the original keeps one map. It resets to the city when coming from
  another screen or on a city change.

## Requirements *(mandatory)*

### Functional Requirements

**Toolbar**

- **FR-001**: The toolbar MUST follow `.toolbar`:
  - a row with space between, centered, 15 px gap, 22 px above and 16 px below;
  - at ≤650 a column, stretched, with the actions spread apart.
- **FR-002**: The city select (`.city-select`) MUST show:
  - the Building2 18 px icon;
  - the bare select (90 px, transparent, semi-bold), labelled "اختر المدينة" for assistive
    technology, listing every city;
  - the chip "{visible routes} مسارات" (5 × 9 px padding, 5 px radius, `#eaf0ec`, 9 px
    `#85958a`).

  Choosing a city MUST:
  - select its first route (or none);
  - turn add mode off;
  - keep the search.
- **FR-003**: The search (`.search`) MUST be:
  - white, with a 1 px `#e2e8e4` border, a 7 px radius and 0 × 12 px padding;
  - 260 px wide (65% at ≤650);
  - the Search 16 px icon, and a bare 10 px input with 12 × 8 px padding and the original
    placeholder.

  Typing MUST filter the list live: the route matches when "{name} {code}" contains the text,
  case-sensitively (`String.includes`).
- **FR-004**: "مسار جديد" MUST be a primary button with Plus 18, 10 px from the search (6 px at
  ≤1200), and MUST open the new-route modal.

**Panes**

- **FR-005**: The panes MUST sit in one frame (`.editor`):
  - white, with a 1 px `#e1e7e3` border and a 12 px radius, clipped;
  - at least 670 px tall (720 at ≥1550);
  - columns per User Story 5;
  - every pane in a row takes the row height.
- **FR-006**: The route list (`.route-list`) MUST have a 1 px `#e5eae7` left border and
  0 × 12 × 50 px padding, with:
  - the heading "مسارات {city}" (11 px, w500) and the count (9 px `#8da094`), space between, with
    20 × 4 px padding;
  - the cards;
  - the empty message (`.empty`) when no route matches;
  - the footer (live dot and "ألوان مطابقة لخطوط التطبيق", 8 px `#a0ada3`, 17 px from the
    bottom and right).
- **FR-007**: Each route card (`.route-card`) MUST be:
  - a 3-column grid (33 px, 1fr, auto) with an 8 px gap;
  - padding 14 / 8 / 30 px, an 8 px radius, a transparent 1 px border, and 8 px below;
  - its content:
    - the tinted bus box (`.route-bus`): 32 × 34, 8 px radius, the route color at alpha 0x15,
      BusFront 22;
    - the name: 10 px, w500 (12 px at ≥1550);
    - the line "{n} نقاط", a 2 px dot, "{m} دقيقة تقريبًا": 8 px `#8f9f92`, 8 px above, one line;
    - the code: Arial bold 10, left to right, in the route color;
  - the status (`.status`) at bottom 8, left 12: 8 px, `#a09a7e`, or `#31964f` when active; a
    4 px dot first;
  - when selected: `#f1f8f2` with a `#b9dbc2` border;
  - at ≤1200: columns 26 px and 1fr with a 6 px gap; the code at bottom 8, left 8; the status at
    right 10.

  Pressing a card MUST select the route and turn add mode off.
- **FR-008**: The map area (`.map-area`) MUST be:
  - a column on `#eef0eb`;
  - the shared map, read only, re-centering on the city, filling the pane above the bottom bar,
    with its own minimum height;
  - 500 px tall at ≤650.
- **FR-009**: The bottom bar (`.map-bottom`) MUST be shown only with a selected route:
  - white, 15 px padding, a 1 px `#e5ebe5` top border, items centered with space between, 8 px gap;
  - the first group (9 px gap): the bus box (alpha 0x16, BusFront 21), then the name (11 px bold)
    with "{code} · {n} نقاط" under it (9 px `#a0aaa3`, 6 px above);
  - the second group (hidden at ≤1200): Clock 16 + "{m} دقيقة", and "{km} كم", 9 px `#819088`,
    5 px gaps;
  - the button "معاينة" with Eye 16, which opens the preview.

**Summary**

- **FR-010**: The summary pane (`.details`) MUST:
  - have a 1 px `#e4eae5` right border, 0 × 18 px padding, and a 750 px height limit (800 at
    ≥1550) with its own scroll;
  - at ≤1000: span the full width below, with no limit and a top border instead.
- **FR-011**: With a selected route, it MUST show in order:
  - **heading** (`.details-heading`, 18 px padding, 12 px): "ملخص المسار" in bold, and the
    `.read-status` chip (9 px, 5 × 8 px padding, 5 px radius; `#9b9477` on `#f5f3ea`, active
    `#2e9d52` on `#eaf5ec`);
  - **title** (`.route-title`): 20 px bold, 8 px above, 23 px below;
  - **grid** (`.route-summary`): 2 columns, gaps 20 / 12 px, 23 px below; labels 9 px `#94a398`,
    values 12 px w500 `#2e4b38`, 9 px above (the code in the route color);
  - **edit button** (`.edit-route-button`): full width, primary, Pencil 16, 10 px below;
  - **points heading** (`.points-heading`): a 1 px `#e7ece7` top border, 19 px margin and padding,
    11 px; the bold title and ArrowUp 16;
  - **hint** (`.hint`): 8 px paragraph, 10 px above, 15 px below;
  - **points** (`.read-points`, 17 px above, 25 px below), in reverse travel order, each one:
    - at least 66 px tall with a 12 px gap;
    - a 26 px circle with a 2 px route-color border, white, the number in Arial 11 in the route
      color;
    - the name (11 px);
    - the role (8 px `#97a79c`, 7 px above);
    - except after the last row, a 24 px dashed `#c8dacd` line at top 45, right 12.
- **FR-012**: The point numbers MUST be the travel position (`n − index`). The roles MUST be:
  - "نقطة الانطلاق" for the last row (the origin), checked first;
  - "نقطة الوصول" for the first row;
  - "نقطة مرور" otherwise.
- **FR-013**: With a route and no points, the pane MUST show "لم تضف نقاطًا لهذا المسار بعد."
  (`.empty`). Without a route, it MUST show the `.empty` box with a 24 px MapPin and "اختر
  مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم.".
- **FR-014**: "تعديل المسار" MUST open the edit screen with add mode off, the same as the
  workspace `editOpened` event.

**Dialogs**

- **FR-015**: The new-route modal MUST:
  - use the `.overlay` backdrop (`#15291f88`, 4 px blur, 20 px padding);
  - use the `.modal` card (white, 18 px radius, 30 px padding, 22 at ≤650, 440 px wide, the
    `0 20px 80px #0002` shadow);
  - contain the heading row (h2 19 px and an X icon button), the two labelled fields (20 px
    margins), and the full-width primary submit (20 px above).
- **FR-016**: Submitting MUST:
  - require both fields to be non-empty;
  - cap the name at 100 and the code at 20 characters;
  - then send the trimmed name and code to the workspace `routeCreated` event, which creates,
    selects, clears the search, turns on adding and opens the editor;
  - do nothing (and keep the modal) when the trimmed name is empty;
  - close the modal once created.
- **FR-017**: The phone preview MUST follow `.phone`:
  - 380 × 800, at most 90vh (85vh at ≤650), white, a 7 px `#20352b` border, a 40 px radius, the
    `0 20px 70px #0004` shadow, scrolling inside;
  - **top bar** (15 × 22 px padding, left to right): "9:41" in bold, and the X;
  - **map**: 330 px, read only, preview variant;
  - **sheet** (25 px padding, top radius 25):
    - the h2 (16 px bold, route color, 8 px gap): BusFront, the name, and the code in Arial 14
      pushed to the far end;
    - the summary line (10 px);
    - the points reversed (12 px vertical padding, 11 px, 10 px gap): an 8 px dot in the route
      color, the name, and the tags (`#a2afa5`, pushed to the far end) "الانطلاق" on the last
      row and "الوصول" on the first;
    - the note (9 px `#9aaa9e`, 22 px above).

  A click on the backdrop, the X, or Esc MUST close it.
- **FR-018**: Both dialogs MUST trap the keyboard focus inside while open, and return it to the
  button that opened them.

**Motion and web feel**

- **FR-019**: The dialogs MUST fade and scale in over the blurring backdrop, like the phase 001
  confirm dialog.
- **FR-020**: Route cards MUST enter with the shared list stagger. The selected state MUST animate
  its background and border. The summary MUST cross-fade when the selection changes.
- **FR-021**: Cards and buttons MUST have pointer cursors, hover feedback and focus rings. Cards
  MUST expose their texts and their selected state to assistive technology.
- **FR-022**: All texts MUST come from the existing Arabic text catalogue, plus the browser's
  required-field message (deviation D2).

### Key Entities

- **Routes view state** (derived from the workspace):
  - the current city and the list of cities;
  - the visible routes, in data order, each with its point count and minutes;
  - the selected route with its minutes, km and points;
  - the search text.
- **Map camera memory**: the last camera of the route map for the current city. It is kept only
  while the admin moves between the routes screen and the editor.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At 650, 1000, 1200 and 1550 px, the column widths, paddings, card layout, summary
  layout and dialog sizes match `globals.css`, verified by automated layout tests. There is no
  overflow from 360 px to 2560 px.
- **SC-002**: For the demo network and prepared networks (an empty city, a one-point route, more
  than 10 routes, long names), every count, minute, km, order and role equals the original
  formulas.
- **SC-003**: The workflows reach their result in one action each, by mouse or keyboard:
  - choosing a city;
  - searching;
  - selecting a route;
  - opening the editor;
  - creating a route, where the editor opens with add mode on.
- **SC-004**: Dialogs open and close within 250 ms, and the list and summary animations finish
  within 400 ms, at 60 fps. Reduced motion leaves only short fades.
- **SC-005**: Screen readers announce the city select as "اختر المدينة", each card with its texts
  and selected state, and both dialogs as dialogs with their titles.

## Assumptions

- **Rules**: all of them already live in the phase 002 workspace (`cityChanged`, `searchChanged`,
  `routeSelected`, `routeCreated`, `editOpened`), with its tests. This phase only renders them and
  sends the events.
- **Editor screen**: `/routes/edit` exists since phase 003 (empty body). Its body is phase 007,
  which reuses the map area, bottom bar and preview built here.
- **Formulas**: minutes and km use the shared formulas of phase 002.
- **Search**: the search is case-sensitive and exact, like `String.includes`.

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | Cards stagger in, the selection animates, the summary cross-fades, and the dialogs fade and scale over a blurring backdrop. The original switches instantly. | Constitution IV. The final states are identical. |
| D2 | An empty required field shows an in-app bubble "يُرجى ملء هذا الحقل." under the field, in place of the browser's native validation bubble (the same text in Arabic Chrome). | Flutter has no native form validation. The behavior (submit blocked, field focused, message) is kept. |
| D3 | Esc closes the new-route modal and the phone preview. | Constitution V (web-native keyboard). The original's backdrop rule is kept: a click on the backdrop closes only the preview. |
| D4 | At ≤650, the map area grows to fit the map's 440 px minimum plus the bottom bar, instead of letting the bar overflow the 500 px box by a few pixels. | Avoids an overlap and overflow errors. Visually the same height. |
| D5 | Unselected route cards show the shared button hover color (`#f3f8f4`). The original card has no hover rule. | Constitution V (hover states on every control). |

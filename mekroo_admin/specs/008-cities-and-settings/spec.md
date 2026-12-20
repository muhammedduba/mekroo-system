# Feature Specification: Cities and Settings

**Feature Branch**: `008-cities-and-settings`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Cities and settings screens exactly as page.tsx. Cities: panel with "إضافة مدينة" (modal: name required ≤100, lat default 34.73 within −85..85, lng default 36.71 within −180..180; the new city becomes current), table with columns المدينة / عدد المسارات / مركز الخريطة / إدارة: inline name edit, route count, clamped lat/lng fields, "عرض المسارات" (select the city and its first route, open routes), delete with guards (toast "احذف مسارات المدينة أولًا" if it has routes, "يجب الإبقاء على مدينة واحدة" if it is the last, otherwise confirm). Horizontal scroll inside the panel on narrow widths. Settings: "وقت التبديل بين الخطوط" with transfer minutes 0–60, info box explaining the time formula, mobile integration text and export button. All edits mark the workspace dirty."

## Context

Two screens of `Home()` in `reference/web/app/page.tsx`:
- **"المدن"** (address `/cities`, `tab === 'cities'`): a `.panel` with the heading "المدن", the
  button "إضافة مدينة", and a table of the cities; plus the "إضافة مدينة" modal
  (`modal === 'city'`).
- **"إعدادات الرحلات"** (address `/settings`, `tab === 'settings'`): a `.panel.settings` with the
  transfer time, the info box, the mobile integration text and the export button.

They are styled by the `.panel`, `.panel-heading`, `table`, `th`, `td`, `td input`,
`td .button`, `.two-col`, `.settings`, `.settings>label`, `.settings p`, `.info-box`, `.modal`
and base element rules (`label`, `input`, `h2`, `h3`, `p`, `.button`, `.icon-button`, `.danger`)
of `reference/web/app/globals.css`.

This phase ports both screens with no visual or behavioral change (Constitution I and II), on top
of:
- the workspace of phase 002, which already holds every rule: city create / rename / clamped
  coordinates / view routes / guarded delete, the transfer time and the export;
- the frame, page headings, banners and addresses of phase 003;
- the modal frame, required-field bubble and controls of phases 001 and 006.

It adds motion for table rows entering and leaving (Constitution IV).

User: the network administrator, on any width from phone (≤650) to wide desktop (≥1550).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Manage the cities (Priority: P1)

The admin opens "المدن" and sees, under the page heading "مدن تربطها شبكة واحدة", one white panel:
- **Heading**: "المدن" (h2) on the right and the primary button "إضافة مدينة" (Plus 18) on the left.
- **Table** of four columns, right to left: "المدينة", "عدد المسارات", "مركز الخريطة", "إدارة".
  Each city row shows:
  - **المدينة**: the name field (named "اسم المدينة" for assistive technology);
  - **عدد المسارات**: the number of routes of that city;
  - **مركز الخريطة**: "خط العرض" and "خط الطول" number fields, side by side;
  - **إدارة**: the button "عرض المسارات" (ChevronLeft 14 after the text) and the danger icon
    button "حذف المدينة" (Trash2 16).

Every change applies at once everywhere (the routes toolbar, the dashboard, the maps) and marks the
workspace unsaved.

**Why this priority**: cities hold the routes; without them nothing else can be edited.

**Independent Test**: on the demo network (حلب with 2 routes, دمشق with none), rename a city, edit
its coordinates, view its routes and try every delete case; compare the network and the screen with
the original.

**Acceptance Scenarios**:

1. **Given** the demo network, **When** the screen shows, **Then** the rows read "حلب — 2 — 36.205 /
   37.138" and "دمشق — 0 — 33.5138 / 36.2765".
2. **Given** "حلب", **When** the admin types a new name, **Then** the routes toolbar select and the
   dashboard follow on each key, and the save state reads "تغييرات غير محفوظة". An empty name is
   kept as typed (the save validation reports it later).
3. **Given** "خط العرض", **When** the admin types 100, **Then** the field shows and keeps 85
   (−85..85); "خط الطول" keeps −180..180; an empty field gives 0; Arrow Up / Down step by 0.0001
   within the range.
4. **Given** "عرض المسارات" on "دمشق", **When** pressed, **Then** the routes screen opens at
   `/routes` with "دمشق" as the current city and its first route selected (none for دمشق).
5. **Given** "حذف المدينة" on "حلب" (it has routes), **When** pressed, **Then** nothing is deleted
   and the toast "احذف مسارات المدينة أولًا" appears.
6. **Given** a network with one city and no routes in it, **When** its delete is pressed, **Then**
   the toast "يجب الإبقاء على مدينة واحدة" appears and nothing is deleted.
7. **Given** "حذف المدينة" on "دمشق" (no routes, not the last), **When** pressed, **Then** the
   confirmation "حذف المدينة؟" opens; confirming removes the row with motion, cancelling changes
   nothing.

---

### User Story 2 - Add a city (Priority: P1)

"إضافة مدينة" opens the modal of phase 006 with:
- the heading "إضافة مدينة" and the close X;
- "اسم المدينة": required, at most 100 characters, placeholder "مثال: حمص", focused on open;
- a `.two-col` row: "خط العرض" (required, −85..85, default 34.73) and "خط الطول" (required,
  −180..180, default 36.71), any decimal;
- the full-width primary button "إنشاء المدينة".

**Why this priority**: adding a city is the only way to grow the network to a new place.

**Independent Test**: open the modal, try the invalid cases, then create "حمص" and check the table,
the current city and the routes toolbar.

**Acceptance Scenarios**:

1. **Given** the modal, **When** the admin types "حمص" and presses "إنشاء المدينة" (or Enter),
   **Then** the modal closes, the row "حمص — 0 — 34.73 / 36.71" enters the table at the end, "حمص"
   becomes the current city (the routes screen opens on it later), the screen stays on "المدن", and
   the workspace is unsaved.
2. **Given** an empty name, **When** submitted, **Then** the modal stays open, the name is focused
   and the bubble "يُرجى ملء هذا الحقل." shows under it.
3. **Given** a name of spaces only, **When** submitted, **Then** the modal stays open with no
   bubble (the original `if (!name) return`).
4. **Given** "خط العرض" 90, **When** submitted, **Then** the modal stays open, the field is focused,
   and the bubble reads "يجب أن تكون القيمة أقل من أو تساوي ٨٥."; for −90 it reads
   "يجب أن تكون القيمة أكبر من أو تساوي -٨٥."; "خط الطول" uses ١٨٠ / -١٨٠ the same way. An empty
   coordinate shows "يُرجى ملء هذا الحقل.", and a text that is not a number ("1e", "-") shows
   "يُرجى إدخال عدد.". Only the characters a number field accepts can be typed (digits, ".", "+",
   "-", "e"), and Arabic-Indic digits become Western ones.
5. **Given** several invalid fields, **When** submitted, **Then** only the first one in form order
   (name, latitude, longitude) is focused and shows its bubble.
6. **Given** the modal, **When** the admin presses the X or Esc, **Then** it closes and nothing is
   added; a click on the backdrop does not close it.

---

### User Story 3 - Trip settings and export (Priority: P2)

The admin opens "إعدادات الرحلات" and sees one panel (at most 800 px wide, on the right):
- "وقت التبديل بين الخطوط" (h2) and "قيمة افتراضية لتطبيق المسارات عند الانتقال من خط إلى آخر.";
- the labelled number field "مدة التبديل (بالدقائق)" (at most 280 px wide) bound to the transfer
  time;
- the info box: "كيف يُحسب الوقت؟" (h3), "وقت المسار = المسافة بين النقاط ÷ متوسط السرعة + مجموع
  أوقات التوقف." and "تُصدّر مدة التبديل مع البيانات، ولا تضاف إلى وقت الخط الواحد.";
- "الربط مع تطبيق الموبايل" (h3) and its paragraph;
- the button "تصدير شبكة المسارات" (Download 17).

**Why this priority**: the transfer time is one value, and export already exists in the header.

**Independent Test**: change the transfer time, export, and compare the downloaded file with the
original's export of the same network.

**Acceptance Scenarios**:

1. **Given** the demo network, **When** the screen shows, **Then** the field shows 3.
2. **Given** the field, **When** the admin types 10, **Then** the transfer becomes 10 and the
   workspace is unsaved; an empty field gives 0.
3. **Given** the field at 60, **When** the admin presses Arrow Up, **Then** it stays 60; at 0 Arrow
   Down stays 0 (the field's 0–60 range).
4. **Given** a typed 70, **When** the admin types it, **Then** it is kept as typed (as in the
   original), and saving reports the validation error of phase 002.
5. **Given** "تصدير شبكة المسارات", **When** pressed, **Then** the browser downloads
   `mekroo-network.json` with `version: 1` and the current (unsaved) network, identical to the
   header's "تصدير البيانات".

---

### User Story 4 - Same screens at every width (Priority: P1)

| Width | Cities | Settings |
|---|---|---|
| > 1200 (including ≥1550) | the table fills the panel; each coordinate field sits next to its label | 800 px panel |
| ≤1200, ≤1000 | narrower columns; the coordinate fields drop under their labels; the delete icon drops under "عرض المسارات"; "عدد المسارات" wraps | the panel fills the width when narrower than 800 |
| ≤650 | panel padding 15 px | panel padding 15 px; the mobile paragraph wraps |
| narrow phones (≈360) | the table is wider than the panel, and the panel scrolls sideways (the heading scrolls with it) | — |

The table follows the browser's automatic table layout (`width:100%`, `border-collapse:collapse`):
each column gets at least its narrowest content width; extra room is shared first up to each
column's widest content width, then in proportion to those widest widths.

**Why this priority**: the screens must work at every width the original supports.

**Independent Test**: measure the panel, column widths, row heights and field positions at 650,
1000, 1200, 1550 and 360 px against a render of the original markup.

**Acceptance Scenarios**:

1. **Given** each width, **When** the cities screen shows, **Then** the column widths, row heights
   and the placement of fields, buttons and icons match the original render within 1 px.
2. **Given** 360 px, **When** the admin drags or scrolls the panel sideways, **Then** the whole
   panel content scrolls, starting from the right edge.

---

### Edge Cases

- **City without routes**: the count is 0; "عرض المسارات" opens the routes screen on that city with
  no selection (the empty state of phase 006).
- **The current city deleted**: impossible while it has routes; a current city without routes can
  be deleted, and the current city falls back to the first city (workspace rule of phase 002).
- **One city with routes**: the "has routes" guard is checked first, so its toast wins.
- **Many cities** (up to 200): the table grows and the page scrolls; each row keeps its own field
  text while others change.
- **Long city names**: the name field scrolls inside; the column does not grow (the field takes at
  most 180 px and adds nothing to the column's narrowest width).
- **Fast typing in number fields**: a text the browser cannot parse yet ("-", "1e") is kept and not
  committed, as in phase 001.
- **Modal coordinates**: any decimal is accepted (`step="any"`); the values are stored as typed,
  without clamping, once they pass the range check.
- **Transfer out of 0–60 by typing**: kept, like the original; the save validation refuses it.
- **Leaving with unsaved edits**: the leave-page warning of phase 003 applies.

## Requirements *(mandatory)*

### Functional Requirements

**Cities panel**

- **FR-001**: The cities screen MUST show one `.panel`: white, 1 px `#e0e8e2` border, 12 px radius,
  24 px padding (15 px at ≤650), at least 300 px tall, with its own scroll (`overflow:auto`) when
  its content is wider.
- **FR-002**: The heading (`.panel-heading`: space between, centered, 20 px below) MUST show "المدن"
  (h2, 19 px bold, no margin) and the primary `.button` "إضافة مدينة" with Plus 18.
- **FR-003**: The table MUST fill the panel width with collapsed borders and right-aligned text,
  and lay out its columns with the browser's automatic table algorithm (User Story 4) from these
  content widths:
  - **المدينة**: the header word; the name field adds nothing to the narrowest width and 180 px
    (its maximum) to the widest;
  - **عدد المسارات**: the header ("عدد المسارات" may wrap between its words) and the count;
  - **مركز الخريطة**: two equal columns with a 10 px gap; each label's narrowest width is its
    longest word, its widest the label text, a space and the 180 px field on one line;
  - **إدارة**: the button with its 10 px left margin, then the 26 px icon button; the icon drops to
    a second line when both do not fit.
- **FR-004**: Header cells (`th`) MUST be 10 px bold `#98a49b`, 15 px padding, with a 1 px `#e6ece7`
  bottom border. Body cells (`td`) MUST have 18 × 15 px padding and a 1 px `#edf1ed` bottom border,
  with their content centered vertically.
- **FR-005**: The name cell MUST hold a regular field (13 px, 11 px padding, 40 px tall) taking the
  cell width up to 180 px, named "اسم المدينة", sending each change to the workspace as typed.
- **FR-006**: The count cell MUST show the number of routes whose city is that city (13 px).
- **FR-007**: The centre cell MUST hold a `.two-col` (two equal columns, 10 px gap, 10 px vertical
  margin) of the labels "خط العرض" and "خط الطول" (11 px `#687970`), each with a number field
  (11 px, 38 px tall, at most 180 px, 7 px above). The field MUST sit on the label's line when the
  label is wide enough for the text, a space and the field, and drop under the text otherwise
  (taking the label width up to 180 px). Each change MUST be clamped (latitude −85..85, longitude
  −180..180; empty gives 0) and sent to the workspace; the arrow keys step by 0.0001.
- **FR-008**: The manage cell MUST hold the `.button` "عرض المسارات" (ChevronLeft 14 after the
  text, 10 px left margin) and the danger icon button "حذف المدينة" (Trash2 16, 5 px padding,
  `#8f9c94`, `#c25555` on hover).
- **FR-009**: "عرض المسارات" MUST make that city current, select its first route (or none), and open
  the routes screen (the workspace `cityRoutesViewed` event; the address becomes `/routes`).
- **FR-010**: "حذف المدينة" MUST, in this order: show the toast "احذف مسارات المدينة أولًا" when the
  city has routes; show "يجب الإبقاء على مدينة واحدة" when it is the only city; otherwise ask
  "حذف المدينة؟" and remove the city once confirmed (the workspace `cityDeleteRequested` event).

**City modal**

- **FR-011**: "إضافة مدينة" MUST open the `.modal` of phase 006 (440 px, 30 px padding, 22 px at
  ≤650, 18 px radius, the overlay that ignores backdrop clicks; X and Esc close) with the heading
  "إضافة مدينة", the fields of User Story 2 and the button "إنشاء المدينة", spaced 20 px apart. The
  name field MUST be focused on open.
- **FR-012**: Submitting (button or Enter in any field) MUST check the fields in order and stop at
  the first invalid one: a coordinate text that is not a number ("1e", "-", "5.", "+5") →
  "يُرجى إدخال عدد."; empty → "يُرجى ملء هذا الحقل."; a coordinate above its maximum →
  "يجب أن تكون القيمة أقل من أو تساوي {max}."; below its minimum →
  "يجب أن تكون القيمة أكبر من أو تساوي {min}.", with the limits in Arabic-Indic digits (٨٥, -٨٥,
  ١٨٠, -١٨٠). That field MUST be focused and show the message in the bubble of phase 006.
- **FR-013**: When every field is valid, a name that is empty once trimmed MUST keep the modal open
  with no message. Otherwise the modal MUST close and the workspace `cityCreated` event MUST add the
  city (trimmed name, the typed coordinates) at the end and make it current, staying on "المدن".

**Settings panel**

- **FR-014**: The settings screen MUST show a `.panel.settings` (the panel of FR-001, at most 800 px
  wide, on the right) with, top to bottom and with the original margins:
  - "وقت التبديل بين الخطوط" (h2 19 px bold) and its paragraph (12 px, line height 1.9,
    `#84918b`);
  - the label "مدة التبديل (بالدقائق)" (at most 280 px, 25 px above and below) with its number field
    (11 px, 7 px above);
  - the `.info-box` (20 px padding, 10 px radius, `#f3f8f2`, 28 px above and below): "كيف يُحسب
    الوقت؟" (h3 14 px) and its two paragraphs;
  - "الربط مع تطبيق الموبايل" (h3) and its paragraph;
  - the `.button` "تصدير شبكة المسارات" with Download 17.
- **FR-015**: The transfer field MUST send each typed value to the workspace without clamping (empty
  gives 0), and the arrow keys MUST step by 1 within 0..60 (the workspace `transferChanged` event).
- **FR-016**: "تصدير شبكة المسارات" MUST download the export of phase 002 (the workspace
  `exportRequested` event), the same file as the header button.

**Motion and web feel**

- **FR-017**: A new city row MUST grow and fade in; a deleted row MUST shrink and fade out; the
  other rows keep their places and states. The first build of the table staggers in like other
  lists. All within 300 ms, at 60 fps, and instant with reduced motion (short fades only).
- **FR-018**: Every control MUST have a pointer cursor (text cursor for fields), hover feedback, a
  visible focus ring and a name for assistive technology; the table header cells MUST be announced
  as column headers; Tab MUST follow the RTL reading order (row by row, right to left).
- **FR-019**: All texts MUST come from the existing Arabic text catalogue; the bad-number and the
  two range messages are added to it.

### Key Entities

- **Cities view state** (derived from the workspace): the cities in order, each with its route
  count.
- **Settings view state** (derived from the workspace): the transfer time.
- **City form** (modal-local): name, latitude and longitude texts, and the field showing a
  validation message.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At 650, 1000, 1200 and 1550 px, the panels, column widths, row heights and control
  positions match a render of the original markup within 1 px, verified by automated layout tests;
  at 360 px the cities panel scrolls sideways and nothing overflows the page from 360 px to
  2560 px.
- **SC-002**: For the demo network and prepared networks (one city, a city without routes, 20
  cities, long names), every count, clamp, guard, toast, current-city change and export equals the
  original rules.
- **SC-003**: Each edit reaches its result in one action, by mouse or keyboard: renaming, editing a
  coordinate, viewing routes, deleting (each guard), adding a city, changing the transfer time and
  exporting.
- **SC-004**: Row enter and exit animations finish within 300 ms at 60 fps. Reduced motion leaves
  only short fades.
- **SC-005**: Screen readers announce every field, button and column header of both screens with
  its Arabic name.

## Assumptions

- **Rules**: all of them already live in the phase 002 workspace (`cityCreated`, `cityRenamed`,
  `cityLatChanged`, `cityLngChanged`, `cityRoutesViewed`, `cityDeleteRequested`,
  `transferChanged`, `exportRequested`), with their tests. This phase renders them and sends the
  events.
- **Transfer range**: the original field has `min="0" max="60"`, which bounds only the arrow keys;
  the typed value is stored as is (`Number(value)`), and the save validation enforces 0..60. The
  phase prompt's "0–60" is read this way (Constitution II).
- **Confirm dialog**: the in-app confirmation of phase 001 replaces `window.confirm` (approved
  deviation).
- **Validation bubble**: the in-app bubble of phase 006 (deviation D2 there) also shows the
  bad-number and range messages, with the texts of Arabic Chrome (measured).
- **Page headings and addresses**: "مدن تربطها شبكة واحدة" / "إعدادات تقدير الرحلات" and `/cities`
  / `/settings` already come from phase 003.

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | City rows grow and fade in when added, shrink and fade out when deleted, and stagger in on first build. The original changes instantly. | Constitution IV. The final states are identical. |
| D2 | The modal's bad-number and range messages show in the in-app bubble of phase 006 (deviation D2 there) instead of the browser's native bubble, with the same Arabic texts. | Flutter has no native form validation. The behavior (submit blocked, field focused, message) is kept. |

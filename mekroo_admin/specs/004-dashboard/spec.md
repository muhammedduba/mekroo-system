# Feature Specification: Dashboard

**Feature Branch**: `004-dashboard`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Dashboard screen exactly as page.tsx: four stat cards (إجمالي المسارات, المدن المضافة, نقاط المسارات, المسارات النشطة) with tinted icons green/blue/purple/amber, 4 columns and 2 at ≤650, captions hidden at ≤1200; NetworkCharts: routes-per-city bar chart (gradient bars), readiness donut (active vs draft percentage, legend), top-6 route durations (bars in route color with code), network overview metrics (total km, average points per route, routes with fewer than 2 points) and a button opening the routes screen; grid 1.3fr/1fr, single column at ≤1000; empty states, captions and dashboard note; semantics labels equal to the aria-labels. Add entrance animations: staggered cards, count-up numbers, bars growing from zero, donut sweep; values re-animate when data changes."

## Context

The dashboard is the body of the "الرئيسية" screen (address `/`), shown inside the frame of
phase 003. In the original it is the `tab === 'dashboard'` block of `Home()` plus the
`NetworkCharts` component in `reference/web/app/page.tsx`, styled by the `.stats`,
`.dashboard-grid`, `.chart-panel`, `.bar-chart`, `.donut`, `.chart-legend`, `.duration-chart`,
`.overview-metric` and `.dashboard-note` rules of `reference/web/app/globals.css`.

This phase ports that body with **no visual or numeric change** (Constitution I and II):
- every number is computed from the network currently being edited, unsaved edits included;
- the layout follows the original at every width.

It also adds the motion the original lacks (Constitution IV):
- the cards and panels enter one after another;
- numbers count up;
- bars grow and the donut sweeps;
- when the data changes, the values move to their new values.

The routes, cities, points and their rules already exist (phase 002), and the screen address and
frame already exist (phase 003). This phase only reads that data and offers one action: opening
the routes screen.

User: the network administrator, on any width from phone (≤650) to wide desktop (≥1550).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The network at a glance in four stat cards (Priority: P1)

When the admin opens the dashboard, four cards in one row summarize the network. Each card shows
a tinted square icon, then a small label, then a large number with a short caption beside it:

| # | Icon (tint) | Label | Number | Caption |
|---|---|---|---|---|
| 1 | Route (green) | إجمالي المسارات | number of routes | خطوط النقل |
| 2 | Building2 (blue) | المدن المضافة | number of cities | مدن ضمن الشبكة |
| 3 | MapPin (purple) | نقاط المسارات | total points of all routes | نقطة على الخريطة |
| 4 | Check (amber) | المسارات النشطة | number of active routes | جاهزة للاستخدام |

The numbers include unsaved edits. With the demo network they are 2, 2, 11 and 0 (see
Assumptions).

**Why this priority**: these four numbers are the first thing the admin sees and the reason the
screen exists.

**Independent Test**: open `/` with the demo network at 650, 1000, 1200 and 1550 px and compare
the cards with the original: values, texts, colors, sizes, columns, and the caption visibility.

**Acceptance Scenarios**:

1. **Given** the demo network at 1550 px, **When** the dashboard opens, **Then** the four cards
   appear in one row, right to left in the order above, with the original sizes and colors, and
   the captions are visible.
2. **Given** a width of 1200 px or less, **When** the dashboard is shown, **Then** the captions
   are hidden and the cards use the tighter ≤1200 padding and gap.
3. **Given** a width of 1000 px or less, **When** the dashboard is shown, **Then** the numbers
   and labels use the smaller ≤1000 sizes and the cards are closer together.
4. **Given** a width of 650 px or less, **When** the dashboard is shown, **Then** the cards form
   two columns and two rows.
5. **Given** the admin has added a point on another screen without saving, **When** they come
   back to the dashboard, **Then** "نقاط المسارات" already counts that point.

---

### User Story 2 - Charts explain how the network is built (Priority: P1)

Under the cards, four panels sit in a grid of two columns, the first column 1.3 times as wide as
the second. The first column is on the right. At 1000 px or less the grid becomes one column.
In reading order, the panels are:

1. **توزيع المسارات على المدن** ("عدد الخطوط المضافة لكل مدينة", Building2 icon):
   - one row per city, in the data order, cities without routes included;
   - each row shows the city name, a green gradient bar and the count;
   - each bar's length is the city's count divided by the largest count (at least 1);
   - under the rows: "إجمالي المدن: N • جميع حالات المسارات";
   - when the rows are too many for the panel, they scroll inside it, as in the original.
2. **جاهزية الشبكة** ("المسارات النشطة مقابل المسودات", Check icon):
   - a donut whose green arc is the share of active routes, starting at the top and going
     clockwise, with the light track for the rest;
   - in its center, the rounded percentage with a smaller "%", and "مسارات نشطة" under it;
   - beside it, a legend: a green square, "نشط" and the active count; then a light square,
     "مسودة" and the draft count;
   - with no routes at all, the ring is entirely light, the center shows 0%, and the empty
     message "أضف أول مسار لبدء متابعة الشبكة." appears under it.
3. **مدة المسارات التقديرية** ("أطول ٦ مسارات حسب وقت الرحلة بالدقائق", Clock icon):
   - the 6 longest routes by estimated trip minutes, longest first; routes with equal minutes keep
     the data order;
   - each row shows the route name with its code under it, a bar in the route's own color, and
     the minutes;
   - each bar's length is the route's minutes divided by the longest (at least 1);
   - hovering a name shows the full route name, like the original `title`;
   - with no routes, the message "لا توجد مسارات لعرض مددها بعد." appears instead of rows;
   - under it: "تقديرات تعتمد على النقاط والسرعة والتوقفات، وليست بيانات مرور مباشرة.".
4. **تفاصيل الشبكة** ("مؤشرات محسوبة من بياناتك الحالية", Layers icon), three metric rows:
   - "إجمالي أطوال المسارات": the sum of all route distances, with one decimal, then "كم";
   - "متوسط النقاط لكل مسار": total points divided by routes, with one decimal, then "نقطة";
     with no routes it shows "0";
   - "مسارات تحتاج إضافة نقاط": the number of routes with fewer than 2 points, then "مسار";
   - under them, a full-width primary button "استعراض المسارات" with a left chevron.

Under the grid, the dashboard note shows a live dot and "تعكس الإحصائيات البيانات الحالية، بما
فيها التعديلات التي لم تُحفظ بعد.".

**Why this priority**: the charts are the rest of the dashboard; without them the screen is
incomplete.

**Independent Test**: with the demo network and with prepared networks (none, one, many routes;
long names; many cities), compare every value, bar length, percentage and empty message with the
original formulas, at all four widths.

**Acceptance Scenarios**:

1. **Given** the demo network, **When** the dashboard is shown, **Then**:
   - Aleppo's bar (2) has full length and Damascus's bar (0) is empty;
   - every number matches the original formulas;
   - the donut shows 0% (both demo routes are drafts), with a legend of 0 active and 2 drafts.
2. **Given** a width of 1000 px or less, **When** the dashboard is shown, **Then** the four
   panels are stacked in one column in the order above.
3. **Given** a width of 1200 px or less, **When** the dashboard is shown, **Then** the donut, its
   center, the panel padding and the legend use the smaller ≤1200 sizes.
4. **Given** a network with no routes, **When** the dashboard is shown, **Then**:
   - the readiness and durations panels show their empty messages;
   - the donut shows 0% on a fully light ring;
   - the average points shows "0" and the total length "0.0".
5. **Given** eight routes, **When** the dashboard is shown, **Then** only the six longest appear
   in the durations panel.
6. **Given** more cities than fit in the bar panel, **When** the admin scrolls inside the panel,
   **Then** the remaining rows appear, and the page itself does not scroll while the pointer is
   over that list (unless the list is at its end).

---

### User Story 3 - Moving on to the routes screen (Priority: P2)

From the network details panel, the admin presses "استعراض المسارات" and lands on the routes
screen.

**Why this priority**: it is the only action of the dashboard, and it depends on the routes
screen arriving in phase 006.

**Independent Test**: press the button with the mouse and with the keyboard, then check the
address and the browser history.

**Acceptance Scenarios**:

1. **Given** the dashboard, **When** the admin presses "استعراض المسارات", **Then** the routes
   screen opens at `/routes`, "المسارات" is highlighted in the sidebar, and browser back
   returns to the dashboard.
2. **Given** keyboard use, **When** the admin tabs to the button, **Then** it shows the focus
   ring, and Enter or Space opens the routes screen.
3. **Given** a mouse, **When** the pointer is over the button, **Then** it shows the pointer
   cursor and the original hover color.

---

### User Story 4 - Motion makes the numbers feel alive (Priority: P2)

Each time the dashboard opens:
- the four cards, then the four panels, fade and slide in one after another;
- every number counts up from 0 to its value (stat numbers, bar values, the percentage, the
  legend counts and the overview metrics);
- the bars grow from zero length;
- the donut arc sweeps clockwise from the top.

While the dashboard is open, when the data changes (for example, the server data replaces the
demo data after loading), each number, bar and arc moves smoothly from its old value to its new
one, without replaying the entrance.

**Why this priority**: motion is the planned improvement over the original (Constitution IV),
but the screen is complete and correct without it.

**Independent Test**: open the dashboard and record the frames, with and without the "reduce
motion" setting; change the data while the dashboard is open and record again.

**Acceptance Scenarios**:

1. **Given** the dashboard opens, **When** the entrance runs, **Then** the cards and panels
   appear in order and every value reaches exactly its final value within about one second.
2. **Given** a value changes while the dashboard is open, **When** the new data arrives,
   **Then** that value moves from the old value to the new one, and the cards and panels do not
   enter again.
3. **Given** "reduce motion" is on, **When** the dashboard opens or the data changes, **Then**
   values, bars and the arc show their final state at once, and only short fades remain.
4. **Given** a screen reader, **When** it reads a stat or chart during the animation, **Then**
   it reads the final values, never the intermediate ones.

---

### Edge Cases

- **No routes**:
  - the stat cards show 0 routes, 0 points and 0 active;
  - the city bars all have zero length;
  - the readiness and durations panels show their empty messages;
  - the overview shows "0.0 كم", "0 نقطة" and "0 مسار".
- **No cities**: the bar panel has no rows, keeps its minimum height, and its caption shows
  "إجمالي المدن: 0".
- **Routes with fewer than 2 points**: their distance is 0, so their minutes are only the sum of
  their stop times. They are counted in "مسارات تحتاج إضافة نقاط".
- **Long city or route names**: they wrap inside the fixed name column, as in the original. A
  single word too long for the column breaks onto the next line (deviation D2). The name column
  never pushes the bar out of the panel.
- **Long route codes**: they stay on their own line under the name, cut with an ellipsis if
  needed.
- **Many cities**: the bar rows scroll inside the panel, whose list is limited to the original
  maximum height. There is no limit on the number of rows.
- **Large numbers** (up to the network limits of 200 cities, 2000 routes and 1000 points per
  route): they fit their cards and rows without overflow at every width.
- **Equal values**: several cities with the largest count all get full-length bars. Durations
  with equal minutes keep the data order.
- **Leaving during the entrance**: leaving the dashboard before the animation ends stops it
  cleanly. Returning starts a fresh entrance.
- **Narrow windows**: no overflow error at any width down to 360 px. Below the original's
  smallest fitting width, the donut legend may be cut rather than overlap.

## Requirements *(mandatory)*

### Functional Requirements

**Stat cards**

- **FR-001**: The dashboard MUST show the four stat cards of User Story 1, in that order, with
  the original Lucide icons, tints, label, number and caption texts.
- **FR-002**: The card values MUST be computed from the current network, unsaved edits included:
  - routes: the number of routes;
  - cities: the number of cities;
  - points: the sum of all routes' point counts;
  - active: the number of routes whose status is active.
- **FR-003**: The cards MUST follow the `.stats` rules at each width:
  - **default**: 4 equal columns with a 16 px gap and 25 px below the grid;
    - each card: 1 px `#e4eae6` border, 12 px radius, white background, 20 px padding, 14 px
      gap, centered content;
    - icon square: 43 × 43 px, 11 px radius, 21 px icon;
    - label: 10 px `#8e9992`;
    - number: 25 px, weight 500, 9 px below the label, with the caption 10 px after it
      (9 px, weight 400, `#a0aaa3`);
  - **≤1200**: card padding 14 px, gap 9 px, captions hidden;
  - **≤1000**: grid gap 10 px, number 23 px, label 9 px;
  - **≤650**: 2 columns, card padding 14 px.

**Charts grid**

- **FR-004**: Under the cards, the four panels MUST be laid out as in User Story 2:
  - two columns sized 1.3 : 1, with a 20 px gap;
  - the first column is on the right (RTL);
  - panels in the same row have equal heights;
  - at ≤1000, a single column in the same order.
- **FR-005**: Each panel MUST follow `.chart-panel`: white, 1 px `#e1e8e3` border, 13 px
  radius, 24 px padding (20 px at ≤1200), at least 310 px tall.
- **FR-006**: Each panel heading MUST follow `.chart-heading`, with 28 px below it:
  - on the right: the title (15 px, bold, 8 px below it) and the subtitle (10 px paragraph
    style);
  - on the left: the panel's 20 px icon in `#91a499`.

**Bar charts**

- **FR-007**: The routes-per-city bar chart MUST list every city in the data order:
  - each row: name, bar, count;
  - bar length: `count / max(1, largest count)` of the track;
  - caption: "إجمالي المدن: {cities count} • جميع حالات المسارات".
- **FR-008**: Bar rows MUST follow `.bar-chart`, `.bar-row`, `.bar-track` and `.bar-fill`:
  - the list: 25 px between rows, 10 px top and bottom padding, at least 160 px tall (130 px at
    ≤1000), at most 400 px tall, with the overflow scrolling inside;
  - each row: an 80 px name column, the track, and a 28 px value column, 15 px apart, 11 px
    text, vertically centered;
  - value: weight 600, 13 px, aligned to the left;
  - track: 17 px tall, `#f2f6f3`, 4 px radius;
  - city bars: a left-to-right gradient from `#79c78d` to `#34a853`, 4 px radius, starting from
    the right end of the track.
- **FR-009**: The durations chart MUST show the 6 routes with the most estimated minutes, longest
  first:
  - minutes per route: `ceil(km / speed × 60 + Σ stop)`, the same formula as everywhere else;
  - ties keep the data order;
  - bar length: `minutes / max(1, longest minutes)`;
  - bar color: the route's own color;
  - name column: 100 px; value column: 30 px;
  - the route code under the name: 10 px Arial `#99a69d`, 6 px below;
  - hovering the name shows the full route name;
  - when there are no routes: the empty message "لا توجد مسارات لعرض مددها بعد.";
  - then the caption "تقديرات تعتمد على النقاط والسرعة والتوقفات، وليست بيانات مرور مباشرة.".
- **FR-010**: Captions MUST follow `.chart-caption`: 9 px `#96a49a`, line height 1.8, 20 px
  above, a 1 px `#edf1ee` top border, and 15 px padding above the text.

**Readiness donut**

- **FR-011**: The readiness donut MUST:
  - show the active share `active / total` (0 when there are no routes) as a `#34a853` arc;
    - it starts at the top and goes clockwise;
    - the rest of the ring is `#e7ede9`;
  - show in its white center:
    - `round(share × 100)` in 28 px weight 500, followed by a 13 px "%";
    - under it, "مسارات نشطة" in 9 px `#8a9a8e`, 10 px apart;
  - be 170 px with a 21 px ring and a 128 px center; at ≤1200: 145 px, 18 px ring, 109 px
    center.
- **FR-012**: The legend MUST sit beside the donut:
  - in a column with 20 px between its rows, at least 110 px wide (90 px at ≤1200);
  - each row: a 9 × 9 px square with a 3 px radius, then the label "نشط" or "مسودة" at 11 px,
    then the bold count pushed to the left end;
  - the donut and the legend are centered together, 35 px apart (15 px at ≤1200, 45 px at
    ≤1000).
- **FR-013**: When there are no routes, the readiness panel MUST show the `.empty` message "أضف
  أول مسار لبدء متابعة الشبكة." under the donut: centered, 11 px `#97a69c`, line height 2, with
  35 px × 15 px padding. The durations empty message MUST use the same style.

**Network overview**

- **FR-014**: The network overview MUST show three metric rows:
  - "إجمالي أطوال المسارات": the total km of all routes, with one decimal, then "كم";
  - "متوسط النقاط لكل مسار": `total points / routes` with one decimal, then "نقطة"; exactly "0"
    when there are no routes;
  - "مسارات تحتاج إضافة نقاط": the number of routes with fewer than 2 points, then "مسار".
- **FR-015**: Metric rows MUST follow `.overview-metric`:
  - the label on the right (11 px `#819388`), the value on the left;
  - the value: 21 px weight 500 `#264e37`, a space, then the unit at 10 px weight 400 `#98a69c`;
  - 15 px top and bottom padding, with a 1 px `#edf1ee` bottom border.
- **FR-016**: Under the metrics, a full-width primary button "استعراض المسارات" with a 16 px left
  chevron after the text MUST sit 22 px below. Pressing it MUST open the routes screen like
  choosing "المسارات" in the sidebar: same address `/routes`, same history entry, same transition.

**Note, semantics and texts**

- **FR-017**: Under the grid, the dashboard note MUST show the live dot and the note text, with
  8 px between them: 10 px `#92a096`, line height 1.8, 20 px above.
- **FR-018**: Each chart MUST be announced to assistive technology as one image whose label
  equals the original `aria-label`, built from the final values:
  - bar chart: `"{city}: {count} مسارات"` per city, joined by `"، "`;
  - donut: `"{active} مسارات نشطة و{draft} مسودات"`;
  - durations: `"{route}: {minutes} دقيقة"` per shown route, joined by `"، "`.
  The parts inside an image are not announced separately.
- **FR-019**: All texts MUST come from the existing Arabic text catalogue, character for
  character as in `page.tsx`. Numbers MUST be written with Western digits, as in the original.

**Behavior**

- **FR-020**: Every value MUST update when the network changes while the dashboard is shown:
  - loading replaces the demo data;
  - a save keeps the edits;
  - an edit made elsewhere is reflected on return.
- **FR-021**: The dashboard MUST NOT change any data; its only action is opening the routes
  screen.

**Motion** (deviation D1)

- **FR-022**: On each opening of the dashboard:
  - the four cards, then the four panels, MUST fade and slide in one after another, with the
    shared list stagger;
  - every number of FR-002, FR-007, FR-009, FR-011, FR-012 and FR-014 MUST count up from 0 to its
    value, keeping its final format (whole numbers stay whole; one-decimal values keep one
    decimal);
  - bars MUST grow from zero length;
  - the donut arc MUST sweep clockwise from the top.
  Everything MUST end at exactly the final values within about one second.
- **FR-023**: When data changes while the dashboard is open, each number, bar and arc MUST
  animate from its current value to the new one, without replaying the entrance.
- **FR-024**: With "reduce motion" on, counts, bars and the arc MUST show their final values
  immediately; only fades, limited to the reduced duration, remain.
- **FR-025**: Animations MUST run smoothly (60 fps) and stop cleanly when the dashboard is left.

### Key Entities

- **Network statistics** (derived, never stored), computed from the current network:
  - route, city, point and active counts;
  - per-city route counts;
  - active share;
  - the top-6 durations;
  - total km;
  - average points per route;
  - the number of routes needing points.
  It holds the values only; formatting and labels are done by the screen.
- **Route line**, **City**, **Route point** (from phase 002): the inputs to these statistics.
  Status, speed, point stop times and color come from them.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At 650, 1000, 1200 and 1550 px, every dashboard measurement listed in FR-003 to
  FR-017 matches `globals.css`, verified by automated layout tests. Screenshots show no visible
  difference from the original once the entrance ends.
- **SC-002**: For the demo network and at least five prepared networks, every displayed number
  and every chart label equals the original formulas. This covers: no routes, no cities, routes
  under 2 points, more than 6 routes, ties, and decimal averages.
- **SC-003**: The entrance finishes, with every value exact, within 1 second of opening the
  dashboard. With "reduce motion" on, the final values show at once.
- **SC-004**: No frame drops below 60 fps during the entrance on a typical laptop browser with the
  demo network.
- **SC-005**: "استعراض المسارات" opens `/routes` in one action, by mouse or keyboard, with
  exactly one new history entry.
- **SC-006**: A screen reader reads the three chart labels exactly as the original `aria-label`
  texts, with final values.
- **SC-007**: No layout overflow at any width from 360 px to 2560 px, including with names of
  100 characters and 200 cities.

## Assumptions

- **Demo network values** (from phase 002):
  - 2 cities (حلب, دمشق) and 2 routes in حلب, both drafts;
  - 11 points in total (7 + 4);
  - so the cards read 2 / 2 / 11 / 0 and the donut 0%.
  The exact minutes and km are whatever the shared formulas give for that data. The tests compute
  them from the same data rather than hard-coding them.
- **Formulas**: distance and minutes are the phase 002 ones (Haversine with R = 6371 km,
  `ceil(km / speed × 60 + Σ stop)`). Speed is always between 1 and 120 (validated on load and
  clamped by the editors), so minutes are always finite.
- **Rounding**: one-decimal values follow the original `toFixed(1)` rounding, already matched in
  phase 002. The percentage rounds halves up, like `Math.round` for positive numbers.
- **When the entrance replays**: the entrance replays every time the dashboard screen opens. The
  screen is rebuilt on each visit, and every visit gets the same entrance as the phase 003
  screen fade-through.
- **Timing**: the count-up, bar and donut durations and curves are new motion constants. The card
  stagger reuses the shared list stagger of phase 001.
- **Routes screen**: the button's target exists as an address since phase 003. Its body arrives in
  phase 006.

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | Cards and panels enter in sequence; numbers count up; bars grow; the donut sweeps; values animate when data changes (the original shows final values instantly). | Constitution IV (motion). Once the motion ends, the screen is identical to the original. Reduced motion shows final values at once. |
| D2 | In a bar name, a single word wider than the name column breaks onto the next line. The original clips that word with "…" and continues on the next lines. | Flutter can only add an ellipsis by ending the whole text, which would hide the rest of normal multi-word names. The case needs one word of about 12+ Arabic letters, so it is rare. |

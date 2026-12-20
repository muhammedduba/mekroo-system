# Feature Specification: Polish and Parity

**Feature Branch**: `009-polish-and-parity`

**Created**: 2026-10-23

**Status**: Draft

**Input**: User description: "Polish and parity pass over the whole app: hover/press/focus states on every interactive element, reduced-motion support, keyboard (Enter submits modals, Esc closes overlays, RTL Tab order), golden tests of every screen at 650/1000/1200/1600 widths, a side-by-side parity checklist against the running original (reference/web/docs/01-SETUP.md), behavior checklist (A/1 minutes and km equal the original, reorder, delete-to-draft, activation guard, city guards, dirty pill, leave warning, save revision+1, 409 message, identical export file), web performance (release build, font loading, tile caching) and a README explaining how to switch from NetworkFakeRepository to NetworkApiRepository."

## Context

Phases 001–008 ported every screen of `reference/web/app/page.tsx`:
- the frame;
- the dashboard;
- the shared map;
- the routes view;
- the route editor;
- cities and settings.

Each phase verified its own screen. This last phase checks the whole app as one product and closes
what earlier phases left open:
- **Interaction states**: hover, press, keyboard focus, disabled look and mouse cursor on every
  control, decided once for the whole app. Phase 003 deferred the navigation hover to this phase.
- **Keyboard**: one consistent set of rules for the whole app: Tab order, Enter, Esc, and focus
  around overlays.
- **Reduced motion**: every animation added in phases 003–008 respects the setting.
- **Visual parity**: every screen at 650 / 1000 / 1200 / 1600 is compared with the original, then
  locked by golden images.
  - **Text lines**: phase 008 found that plain texts are drawn about 1 px per line taller than
    Chrome draws them. It fixed only the fields and its own screens' texts; the rest is fixed here.
  - **Buttons**: some button contents sit 1 px off; this phase fixes them too.
- **Behaviour parity**: the rules of `page.tsx` and `docs/03-DATA-AND-BEHAVIOR.md` are collected
  into one checklist. Each item is verified end to end.
- **Web performance**: the release build, font loading and map tile caching.
- **Developer hand-off**: a README that explains how to move from the built-in demo data source to
  the real server.

No new screen or feature is added. Users: the network administrator (mouse, keyboard or touch; any
width from phone to wide desktop) and the developers who take over the code.

## Clarifications

### Session 2026-10-23

- Q: When the delete confirmation opens, which button has the keyboard focus (so Enter activates
  it)? → A: cancel, as phase 001 decided. A stray Enter never deletes. The difference from the
  browser's `confirm()` is recorded as D4.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Every control reacts like a website control (Priority: P1)

The admin moves the mouse, presses, and tabs through any screen. Each control reacts the way the
original's CSS makes it react:
- **Hover colours**:
  - a `.button` turns `#f3f8f4` under the pointer;
  - a primary button turns `#278947`;
  - a danger icon turns `#c25555`.
- **Disabled controls**: the save button while loading or saving, and the first or last point arrow.
  They fade to 40 % and show the "not allowed" cursor.
- **Keyboard focus**: shows the green outline (`#34a853`).
- **Cursor**: a pointer over every button, link and disclosure summary.
- **Controls with no hover rule in the original** get a visible hover change, recorded as a
  deviation. Examples: navigation items, plain icon buttons, links.

**Why this priority**: Constitution V. This is a desktop-web tool, and a control with no feedback
looks broken.

**Independent Test**: for every entry of the interaction inventory, point at it, press it, tab to it
and disable it where possible. Compare its colours, opacity and cursor with the inventory.

**Acceptance Scenarios**:

1. **Given** any screen, **When** the pointer rests on a `.button`, **Then** its background is
   `#f3f8f4`; on a primary button `#278947`; on a danger icon button the icon is `#c25555`. The change
   animates, and it reverses when the pointer leaves.
2. **Given** the save button while a save is running, **When** the pointer rests on it, **Then** it
   shows at 40 % opacity with the "not allowed" cursor, with no hover colour and no press effect.
3. **Given** a navigation item, plain icon button or link, **When** the pointer rests on it, **Then**
   it shows the shared hover change listed in the inventory.
4. **Given** keyboard navigation, **When** Tab lands on a button, link or summary, **Then** a green
   `#34a853` ring is visible around it and is not cut off by its container.
5. **Given** a mouse click on a button, **Then** no focus ring appears. **Given** a click in a text,
   number, select or colour field, **Then** the ring appears, as in Chrome.

---

### User Story 2 - The whole app works from the keyboard (Priority: P1)

The admin can do every task without a mouse:
- **Tab order**: Tab moves through the controls in the original's order, which reads right to left
  and top to bottom: the sidebar, then the page actions, then the banners, then the screen content.
  In the editor's point list the order follows the trip from the origin, as in the original.
- **Activating**: Enter or Space activates a button; Enter opens a link.
- **Modals**: Enter in a modal field submits the modal.
- **Esc**: closes the open overlay (a modal, the phone preview, the confirmation dialog).
- **Focus around overlays**: an open overlay keeps the focus inside it. Closing it puts the focus
  back on the control that opened it.

**Why this priority**: Constitution V (logical Tab order, visible focus). The phase prompt names
Enter, Esc and RTL Tab order explicitly.

**Independent Test**: with the keyboard only, create a route, add and reorder points, delete a point
with confirmation, create a city, change the transfer time, save, export and switch screens. Record
the Tab order of each screen and compare it with the contract.

**Acceptance Scenarios**:

1. **Given** any screen, **When** the admin presses Tab repeatedly from the top, **Then** the focus
   visits every enabled control exactly once, in the order listed for that screen in the contract.
   Shift+Tab visits them in reverse.
2. **Given** the new-route or new-city modal, **When** it opens, **Then** the name field has the
   focus (the original's `autoFocus`). **When** Enter is pressed in any field, **Then** the modal
   submits, with the same checks and messages as the create button.
3. **Given** any open overlay, **When** Esc is pressed, **Then** that overlay closes:
   - the new-route or new-city modal closes without creating anything;
   - the phone preview closes;
   - the confirmation dialog closes as "cancel".
4. **Given** the confirmation dialog, **When** it opens, **Then** the cancel button has the focus,
   as phase 001 decided, so a stray Enter never deletes. **When** Tab moves to the confirm button and
   Enter is pressed, **Then** the deletion happens.
5. **Given** an open overlay, **When** Tab passes its last control, **Then** the focus wraps to its
   first control and never reaches the page behind. **When** the overlay closes, **Then** the focus
   returns to the control that opened it.
6. **Given** an open select menu, **When** Esc is pressed, **Then** only the menu closes, not the
   modal or screen around it.

---

### User Story 3 - The screens look exactly like the original at every width (Priority: P1)

Every screen is put side by side with the original at 650, 1000, 1200 and 1600 px and matches it:
- **Screens**: the dashboard, the routes view, the route editor, the cities and the settings.
- **Overlays**: the new-route and new-city modals, the confirmation dialog and the phone preview.
- **States**: the sample banner, the error banner and a toast.
- **What must match**: the box positions and sizes, the texts, the icons and the colours.

Each comparison is recorded in a parity checklist. Golden images then lock the result, so a later
change that moves even one pixel fails the tests.

**Why this priority**: Constitution I (UI parity, non-negotiable). The earlier phases compared each
screen on its own, and phase 008 found a 1 px-per-line text difference that is still open on the
other screens.

**Independent Test**: render the original and this app at the four widths with the same demo data.
Measure the listed boxes on 1:1 screenshots and fill the parity checklist. Run the golden tests.

**Acceptance Scenarios**:

1. **Given** the demo network, **When** any screen is shown at 650, 1000, 1200 or 1600, **Then**
   every box listed for it in the parity checklist is within 1 px of the original. Its texts, icons
   and colours are identical.
2. **Given** a text whose line height in the original is the browser's normal line, **When** it is
   drawn, **Then** its line is as tall as Chrome's for Alexandria at that size (for example 13 px →
   16, 19 px → 23).
3. **Given** the golden tests, **When** they run on the unchanged app, **Then** every screen, overlay
   and state image matches its baseline. **When** any of them changes by a single pixel, **Then** the
   matching test fails.
4. **Given** a difference that cannot be removed, **Then** it is written in this spec's Deviations
   with its reason. The parity checklist has no unexplained failure.

---

### User Story 4 - The app behaves exactly like the original (Priority: P1)

One behaviour checklist lists the original's rules. For each rule it gives the expected result
(taken from the original's code and docs), the automated test that proves it, and the result of a
check in the browser:
- **Numbers**: the demo route A/1 shows the same minutes and kilometres as the original everywhere
  it appears (the dashboard, the route card, the summary, the map's bottom bar, the phone preview).
- **Points**:
  - moving a point "up" raises its position in the stored order;
  - deleting a point that leaves fewer than 2 makes the route a draft;
  - a route cannot become active with fewer than 2 points.
- **Cities**: a city with routes cannot be deleted, and the last city cannot be deleted.
- **Unsaved state**:
  - the save-state pill shows unsaved edits;
  - leaving the page with unsaved edits shows the browser's warning.
- **Saving**:
  - a successful save raises the revision by 1;
  - a save rejected because the data changed elsewhere shows "تغيرت البيانات في نافذة أخرى. أعد
    تحميل الصفحة قبل الحفظ.".
- **Export**: the exported file is identical, byte for byte, to the original's for the same data.

**Why this priority**: Constitution II (logic parity, non-negotiable). Both apps edit the same data,
so they must produce the same numbers and the same files.

**Independent Test**: run the automated tests listed in the checklist. In the release build, repeat
each item by hand and compare it with the original's result for the same data.

**Acceptance Scenarios**:

1. **Given** the demo route A/1, **When** its minutes and kilometres are shown anywhere, **Then**
   they equal `ceil(km / speed × 60 + Σ stop)` and the Haversine sum (R = 6371 km, one decimal) given
   by the original's code for the same data.
2. **Given** each checklist item, **When** its automated test runs, **Then** it passes. **When** it
   is repeated in the browser, **Then** the result is the original's.
3. **Given** a save answered with "conflict" (409), **When** the admin saves, **Then** the error
   message is the original's text and the edits stay unsaved.
4. **Given** the demo data with unsaved edits, **When** the admin exports, **Then** the downloaded
   `mekroo-network.json` is byte-identical to the original's export of the same data.

---

### User Story 5 - Reduced motion is respected everywhere (Priority: P2)

An admin who asked the system or browser to reduce motion sees no sliding, scaling, sweeping,
counting or gliding anywhere. Each change shows its final state at once, or with a short fade only.
Nothing is missing at the end.

**Why this priority**: Constitution IV requires it. The animations were added phase by phase, so
they need one check across the whole app.

**Independent Test**: turn on reduced motion and go through every animated change listed in the
motion inventory. Each one ends in the same final state as with motion on, using at most a short
fade.

**Acceptance Scenarios**:

1. **Given** reduced motion, **When** any change listed in the motion inventory happens, **Then**
   the final state shows at once or after the short fade, with no movement and no scaling. Changes
   include screen changes, list entries, count-ups, bars, the donut, map glides, row and card
   arrivals and departures, point reorders, disclosures, modals, toasts, presses, the save-state
   pill, the sidebar width and the banners.
2. **Given** the app is open, **When** the reduced-motion setting changes, **Then** the next
   animation follows the new setting without a reload.

---

### User Story 6 - Fast, steady loading and map browsing (Priority: P2)

The admin opens the published app and sees the first screen drawn in its final font, with no flash
of another font and no jump. Panning the map, dragging pins and changing screens stay smooth.
Map tiles that were already shown appear again at once, without being downloaded again.

**Why this priority**: the app is a website. A slow first screen, a font flash or tiles reloading on
every visit would make it feel worse than the original.

**Independent Test**:
- Serve the release build as static files and open it with an empty browser cache.
- Record the time until the first screen is fully drawn, the fonts used in the first frame and every
  network request.
- Pan a map away and back, switch screens and open the preview. Count the tile downloads and the
  frame times.

**Acceptance Scenarios**:

1. **Given** the release build on a static server with an empty cache, **When** the app opens,
   **Then**:
   - the first screen is fully drawn in Alexandria;
   - no frame shows another font;
   - no request goes to a third party except map tiles.
2. **Given** a map whose tiles have loaded, **When** the admin pans away and back, zooms out and in
   again, changes screen and comes back, or opens the phone preview of the same route, **Then** the
   tiles already seen show without a new download.
3. **Given** a map pan, a pin drag, a screen change or a list entry, **When** it runs, **Then** the
   frames stay at the display rate (about 60 per second) with no visible stutter.

---

### User Story 7 - A developer can connect the real server (Priority: P3)

A developer who takes over the project reads the README and learns:
- how to run, check, build and host the app;
- what the built-in demo data source does;
- exactly how to switch to the real server: which registration to change, how to set the server
  address, and what the session and cross-origin setup must be;
- what server contract the app expects: the request and response bodies, the revision, the status
  codes and how each one appears in the app;
- how to verify the switch.

**Why this priority**: the backend is not deployed yet. The hand-off is the last step of the port,
but it does not change what the admin sees.

**Independent Test**: a developer who did not build the app follows the README to point a local
build at a server that implements `GET` / `PUT /api/network`. They load, edit, save and get a
conflict, without reading the code.

**Acceptance Scenarios**:

1. **Given** the README, **When** a developer follows the "switch to the real server" steps,
   **Then** the app loads the network from the server and saves it, with no other code change than
   the steps describe.
2. **Given** the README, **When** a developer looks up a server answer (200, 400, 401, 403, 409,
   network error), **Then** they find what the app shows for it.

---

### Edge Cases

- **Pointer on a control that gets disabled** (for example save, the moment a save starts): the
  hover and press looks drop at once, and the cursor becomes "not allowed".
- **Hover on touch screens**: a tap never leaves a hover colour behind.
- **Focus ring next to the edge** of a scrolled list, a table cell or a map tool: the ring stays
  fully visible (not clipped).
- **Enter in a modal with an invalid field**: the same bubble and message as the create button,
  with the focus on that field. Nothing is created.
- **Esc with a select menu open inside a modal**: only the menu closes.
- **Esc with no overlay open**: nothing happens. It never navigates back or clears a field.
- **Overlay open during a window resize across a breakpoint**: the overlay stays open, keeps its
  focus, and takes the new width's layout.
- **Overlay opener gone when the overlay closes** (for example a route deleted through the
  confirmation): the focus goes to the nearest logical control on the screen, not to the page start.
- **Reduced motion switched on during an animation**: that animation may finish. The next one
  follows the setting.
- **Map tiles that fail** (offline): the map error banner of phase 005 shows. A tile that failed is
  retried when its view is shown again; it is not kept as a failure.
- **Golden tests on another operating system**: text drawing can differ by a pixel between systems.
  The baselines belong to the project's reference platform and say so (see Assumptions).
- **Original behaviour that depends on the server** (revision, 409): it is checked against the
  documented contract, using the demo source and a simulated server.

## Requirements *(mandatory)*

### Functional Requirements

#### Interaction states

- **FR-001**: The app MUST have an interaction inventory listing every kind of interactive element,
  with its rest, hover, pressed, keyboard-focus and disabled look and its mouse cursor:
  - navigation items;
  - header buttons;
  - banner links;
  - `.button`, primary and small buttons;
  - icon buttons and danger icon buttons;
  - route cards;
  - map tools, pins, map surface and attribution link;
  - selects, text fields, number fields and the colour field;
  - disclosure summaries and point arrows;
  - modal and preview close buttons;
  - the sidebar links.
- **FR-002**: Where `globals.css` defines a state, the app MUST use exactly its value:
  - `.button:hover` background `#f3f8f4`;
  - `.button.primary:hover` background `#278947`;
  - `.danger:hover` colour `#c25555`;
  - `button:disabled`: opacity 0.4 and the "not allowed" cursor;
  - focus outline colour `#34a853`;
  - cursor pointer on buttons and `summary`;
  - map cursors: grab, crosshair while adding points, move on pins.
- **FR-003**: Each interactive element that has no hover rule in `globals.css` MUST show the shared
  hover change named for it in the inventory, and that change MUST be recorded as a deviation.
- **FR-004**: Focus rings MUST follow Chrome's rules:
  - buttons, links and summaries show the ring only for keyboard focus;
  - text, number, select and colour fields show it on any focus.

  The ring MUST stay fully visible inside scrolling or clipping containers.
- **FR-005**: Hover and press changes MUST animate with durations from the shared motion constants.
  A disabled element MUST show no hover or press change.
- **FR-006**: Links (the brand, the design link, the sign-in link and the map attribution) MUST
  behave as links:
  - pointer cursor;
  - hover change;
  - keyboard focus;
  - Enter opens them;
  - assistive technology announces them as links.

#### Keyboard

- **FR-007**: On every screen and overlay, the Tab order MUST be the original's Tab order (its
  document order: right to left, top to bottom).
  - **Point list**: in the editor it starts at the origin, which is drawn at the bottom, and goes up
    in trip order, as in the original.
  - **Contract**: the exact order of each screen, measured on the running original, is listed in
    the contract.
  - **Coverage**: every enabled control MUST be reached exactly once. Disabled controls are skipped,
    and Shift+Tab MUST reverse the order.
- **FR-008**: Enter and Space MUST activate a focused button, and Enter MUST open a focused link.
  Enter in any field of the new-route or new-city modal MUST submit that modal through the same
  checks as its create button.
- **FR-009**: Esc MUST close the open overlay:
  - the new-route modal and the new-city modal close without creating anything;
  - the phone preview closes;
  - the confirmation dialog closes as "cancel".

  With an open select menu, Esc MUST close only the menu. With no overlay open, Esc MUST do nothing.
- **FR-010**: Focus around overlays MUST follow these rules:
  - **Opening**: the focus moves into the overlay. In a modal it goes to the first field. In the
    confirmation dialog it goes to the cancel button (phase 001).
  - **While open**: Tab and Shift+Tab stay inside it.
  - **Closing**: the focus returns to the control that opened it. If that control no longer exists,
    it goes to the nearest logical control: the control drawn nearest to where the opener was (for
    a deleted city row, the same control in the neighbouring row).
- **FR-011**: Every control reachable by keyboard MUST have an Arabic accessible name, taken from its
  visible text, its `title` or its `aria-label` in the original.

#### Reduced motion

- **FR-012**: The app MUST have a motion inventory that lists every animation added in phases
  003–008.
- **FR-013**: With reduced motion on, every animation in the inventory MUST either show its final
  state at once or use only the short fade from the shared motion constants, with no movement,
  scaling, sweeping, counting or gliding.
- **FR-014**: A change of the reduced-motion setting MUST apply to the next animation without a
  reload.

#### Visual parity

- **FR-015**: For each screen, each overlay and each state of User Story 3, at 650, 1000, 1200 and
  1600 px, the app MUST be compared with the original rendered with the same demo data.
  - **Record**: a parity checklist MUST hold one row per screen, width and region. Each row gives
    the measured boxes, the result and the action taken.
  - **Tolerance**: every listed box MUST be within 1 px. Texts, icons and colours MUST be identical.
- **FR-016**: Every text whose line height in `globals.css` is the browser's normal line MUST be
  drawn with Chrome's normal line for Alexandria at its size. This completes the text-line fix that
  phase 008 applied only to fields and its own screens.
- **FR-017**: Button contents (icon and text) MUST sit on the same baseline as in the original,
  within 1 px.
- **FR-018**: Golden image tests MUST cover:
  - each screen (the dashboard, the routes view with a selected route, the route editor, the cities
    and the settings) at 650, 1000, 1200 and 1600;
  - the new-route modal, the new-city modal, the confirmation dialog, the phone preview, the error
    banner and a toast, at 1600 and 650.

  The images MUST be taken after all motion has settled, with the demo data and map tiles that never
  change. Any visual change MUST fail the test until its baseline is deliberately updated.
- **FR-019**: Every difference from the original that remains after this phase MUST be written in
  this spec's Deviations, with its reason.

#### Behaviour parity

- **FR-020**: A behaviour checklist MUST list each of the following items with three things: the
  expected result from the original's code or docs, the automated test that proves it, and the
  browser check result.
  1. A/1 minutes and km;
  2. point reorder ("up" raises the stored index);
  3. delete-to-draft;
  4. the activation guard;
  5. both city delete guards;
  6. the save-state pill;
  7. the leave-page warning;
  8. save revision + 1;
  9. the 409 message;
  10. the identical export file.
- **FR-021**: The expected values of FR-020 MUST come from the original's own formulas and texts
  applied to the same data:
  - the minutes and kilometres of A/1, as shown on the dashboard, the route card, the summary, the
    map's bottom bar and the phone preview;
  - the conflict text;
  - the export bytes.
- **FR-022**: Each behaviour item MUST have at least one automated test that drives the app the way
  the admin does (through the screen, not only through the controller). A test is added for each
  item that does not yet have one.

#### Web performance

- **FR-023**: The release build MUST:
  - be served as plain static files with clean addresses (unknown addresses served the app);
  - load every font from its own files;
  - make no third-party request other than map tiles.
- **FR-024**: Fonts MUST be ready before the first frame, so no frame is drawn with another font
  and nothing moves when the fonts arrive.
- **FR-025**: During a session, a map tile that has been displayed MUST show again without a new
  download in each of these cases:
  - the same view is shown again (pan back, zoom back);
  - the admin returns to a screen whose map it was on;
  - the phone preview shows the same area.
- **FR-026**: A tile that failed to load MUST be retried the next time its view is shown.

#### Developer hand-off

- **FR-027**: The README MUST explain:
  - how to run, check, build and host the app (including the clean-address rule for static hosts);
  - what the demo data source does: demo data, simulated delay, revision 0 until the first save;
  - the exact steps to switch to the real server:
    - the one registration to change;
    - how to give the server address at build time;
    - same-origin versus cross-origin session setup;
    - the sign-in address;
  - the server contract: the `GET` / `PUT` bodies and the revision rule;
  - what the app shows for 200, 400, 401, 403, 409 and a network error;
  - how to verify the switch, with tests and manual checks;
  - the map tile policy note from the original's hand-off.

### Key Entities

- **Interaction inventory**: each kind of interactive element, with its rest / hover / pressed /
  focus / disabled look, cursor and accessible name, and whether the original's CSS defines it or
  it is a deviation.
- **Motion inventory**: each animation, with its normal duration and motion and its reduced-motion
  result.
- **Parity checklist entry**: the screen, width and region; the measured boxes in the original and
  in the app; the result; the action (fixed or deviation).
- **Behaviour checklist entry**: the rule, the expected result and its source, the automated test,
  the browser result.
- **Golden baseline**: one image per screen or overlay at one width, tied to the project's reference
  platform.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100 % of the interaction inventory entries pass their hover, press, focus, disabled and
  cursor checks in automated tests.
- **SC-002**: The keyboard-only tasks of User Story 2 are each completed without the mouse:
  - create a route;
  - add and reorder points;
  - delete a point with confirmation;
  - create a city;
  - change the transfer time;
  - save, export and switch screens.

  The Tab order of every screen matches the contract with 0 skipped or repeated controls.
- **SC-003**: With reduced motion on, 0 animations in the motion inventory move, scale, sweep,
  count or glide.
- **SC-004**: At each of the 4 widths, for every screen, overlay and state in the parity checklist:
  - 100 % of the measured boxes are within 1 px of the original;
  - there are 0 unexplained differences.
- **SC-005**: All golden baselines pass on the unchanged app (at least 32 images: 5 screens × 4
  widths, plus 6 overlays and states × 2 widths). A deliberate 1 px change to any screen makes at
  least one golden test fail.
- **SC-006**: All 10 behaviour checklist items pass, both by an automated test and in the browser.
  The export file is byte-identical to the original's.
- **SC-007**: The release build, opened from a local static server with an empty cache, shows the
  first screen fully drawn in Alexandria within 3 seconds, with 0 frames drawn in another font.
- **SC-008**: Returning to a view already shown downloads 0 tiles. During pans, pin drags, screen
  changes and list entries:
  - the average frame interval is at most 17 ms;
  - no frame takes more than 34 ms.
- **SC-009**: A developer new to the project switches a local build to a server implementing the
  documented contract within 15 minutes, using only the README. The only changes are one
  registration and one build setting.
- **SC-010**: The project's static analysis reports no issue, and the full automated test suite
  passes.

## Assumptions

- **What "the original" means in the comparisons**: the original's own page code
  (`reference/web/app/page.tsx` with `globals.css`), built and run in Chrome. Its network request is
  answered as "no saved network", so it shows its built-in demo data.
  - **Why**: the reference package holds `app/` and `docs/` but not the `source/` server package
    that `docs/01-SETUP.md` runs. It also needs a database and a ChatGPT sign-in.
  - **Why this is fair**: with no saved network, the running original shows exactly this page, with
    the same code and the same demo data at revision 0.
  - **Server-side behaviour** (the revision, 409) is checked against `docs/02-API-INTEGRATION.md`,
    by answering the original's requests the way that contract says.
- **Golden widths**: they use 1600 for the wide band, as the phase prompt asks. 1600 falls in the
  ≥1550 band. The layout tests of phases 003–008 stay at 1550, as Constitution VII asks.
- **Golden platform**: the baselines are made with the bundled fonts on the project's reference
  platform (this repository's development machine, Windows). On another system, text may draw
  differently by a pixel; there the baselines are regenerated and not compared.
- **Behaviour tests from phases 002–008** are reused and named in the behaviour checklist. This
  phase adds only the screen-level tests that are missing.
- **No new screen, data field or business rule** is added. The fake data source stays the default
  until the backend is deployed (`// TODO(backend)` stays).
- **The browser's own menus**, such as right-click "open in new tab" on links, are out of scope. The
  app draws its own controls, so the browser does not offer those menus on them. Links still work
  with click and Enter, and assistive technology reads them as links.
- **Performance figures** are measured on the development machine with a local static server and
  Chrome. Real hosting adds network time, which is not part of this phase.
- **Tile caching** keeps tiles for the session and relies on the browser's cache between sessions.
  The OpenStreetMap tile policy (attribution, fair use) stays as in the original.

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | Navigation items, plain icon buttons, links and other controls without a CSS hover rule get the shared hover change named in the interaction inventory. The original shows no change. | Constitution V (hover states on every control). This extends deviations D2 (005), D5 (006) and D3 (007) to the whole app. |
| D2 | An open overlay keeps the keyboard focus inside it and gives it back to its opener when it closes. In the original, Tab can reach the page behind a modal, and the focus is lost when the modal closes. | Constitution V (logical Tab order). Keyboard users never land behind the backdrop or at the top of the page. |
| D3 | Esc closes the new-city modal and the confirmation dialog too, extending deviation D3 of 006. | Constitution V (web-native keyboard), with one rule for every overlay. |
| D4 | The confirmation dialog opens with the focus on cancel, so Enter cancels. In the browser's `confirm()` that it replaces, OK has the focus and Enter confirms. | Kept from phase 001 (confirmed in this phase's clarification): a stray Enter must never delete a route, a point or a city. |

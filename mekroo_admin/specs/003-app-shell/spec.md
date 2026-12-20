# Feature Specification: App Shell

**Feature Branch**: `003-app-shell`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "App shell matching page.tsx and globals.css: fixed RTL sidebar (brand with rotated gradient icon, workspace card, "مساحة الإدارة" label, nav items الرئيسية/المسارات/المدن/إعدادات الرحلات with active background and dot — المسارات stays active on the edit screen —, side tip with Figma link, profile) that is 224px, 185px at ≤1200, 74px icons-only at ≤1000 and hidden at ≤650 with animated width; header (breadcrumb with current screen name, save-state pill: "تغييرات غير محفوظة" / "كل التغييرات محفوظة" / "نسخة أولية", avatar); page heading per screen (eyebrow MEKROO NETWORK, title, subtitle) with Export and Save actions (save disabled when not loaded or saving, label "جارٍ الحفظ…"); error banner with sign-in link when not loaded; sample banner when revision is 0; footer; toast (bottom center, dark green, 4s auto-dismiss). Each screen has its own URL (dashboard, routes, routes/edit, cities, settings) with fade-through transitions and browser back; leave-page warning while dirty; JSON export download as mekroo-network.json with {version:1, ...data}."

## Context

In the original, everything outside the screen bodies belongs to one frame in `Home()` of
`reference/web/app/page.tsx`. This phase ports that frame with **no visual change**
(Constitution I):
- the sidebar;
- the header;
- the page heading with its two actions;
- the error and sample banners;
- the footer;
- the toast.

All the rules behind it already live in the workspace of phase 002, so the shell only shows that
state and sends the admin's actions back to it.

This phase also adds what makes the frame feel like a real website (Constitution IV and V):
- one address per screen, with working browser back and forward;
- smooth transitions between screens;
- the browser's leave-page warning;
- the real file download.

The screen bodies themselves (dashboard, routes, editor, cities, settings) arrive in phases
004–008. Here each screen shows its heading and an empty body area that those phases fill.

User: the network administrator, on any width from phone (≤650) to wide desktop (≥1550).

## Clarifications

### Session 2026-10-22

- Q: What address should the dashboard have? → A: The site root `/`, as in the original. The
  other screens are `/routes`, `/routes/edit`, `/cities` and `/settings`, and any unknown
  address shows the dashboard at `/`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The frame looks exactly like the original at every width (Priority: P1)

When the admin opens the app, they see the original frame on the right-to-left page.

The **sidebar** is fixed on the right. From top to bottom it shows:
- **Brand**: the rotated green gradient bus icon, then "مكــروو" with "لوحة التحكم" under it.
- **Workspace card**: "م", then "إدارة شبكة النقل" with "مساحة العمل الرئيسية", and a left chevron.
- **Label**: "مساحة الإدارة".
- **Four navigation items**: الرئيسية, المسارات, المدن, إعدادات الرحلات.
- **Side tip** (pushed to the bottom): "شبكة أوضح، رحلة أسهل", its text, and the link
  "عرض تصميم التطبيق".
- **Profile**: "م", then "مدير الشبكة" with "مساحة خاصة وآمنة", and a live dot.

The **main area** is to the left of the sidebar. From top to bottom it shows:
- **Header**: the breadcrumb on one side, and on the other side the save-state pill and the
  avatar.
- **Page heading**: the eyebrow "MEKROO NETWORK", the screen title and its subtitle, with the
  actions "تصدير البيانات" and "حفظ التغييرات" beside them.
- **Banners**: the error banner, then the sample banner, each only when it applies.
- **Screen body**.
- **Footer**.

The sidebar changes with the width. Each change animates smoothly when the window is resized:

| Width | Sidebar | Notes |
|---|---|---|
| > 1200 | 224 px | full content |
| ≤ 1200 | 185 px | smaller brand (25 px) and workspace text (9 px) |
| ≤ 1000 | 74 px | icons only: brand text, workspace card, nav label, side tip, profile and nav dot are hidden; the nav icons are centered |
| ≤ 650 | hidden | the main area takes the full width |

**Why this priority**: the frame surrounds every screen. UI parity is NON-NEGOTIABLE.

**Independent Test**: open the app at 650, 1000, 1200 and 1550 px wide, and compare each
element's size, color, spacing and text with the original at the same widths.

**Acceptance Scenarios**:

1. **Given** a 1550 px window, **Then**:
   - the sidebar is 224 px wide, white, with a 1 px #e5eae7 border on its left;
   - the header is 76 px high;
   - the content is padded 30 px and at most 1900 px wide, centered.
2. **Given** a 1200 px window, **Then**:
   - the sidebar is 185 px wide;
   - the content padding is 24 px 18 px;
   - the heading buttons use 10 px text and 10 px padding.
3. **Given** a 1000 px window, **Then**:
   - the sidebar is 74 px wide and shows only the brand icon and the four nav icons;
   - each nav icon still has its Arabic name for screen readers;
   - the heading actions stack vertically and align to the top.
4. **Given** a 650 px window, **Then**:
   - there is no sidebar;
   - the header is 60 px high with 18 px side padding;
   - the title is 22 px;
   - the heading stacks: the text first, then the two actions side by side;
   - the save-state pill uses 8 px text;
   - the footer hides "صُممت لتجعل التنقل أقرب للجميع".
5. **Given** the window is resized from 1300 to 900 px, **Then** the sidebar narrows from 224
   to 74 px in one smooth animation, and the main area follows it without a jump.

---

### User Story 2 - Moving between screens like a website (Priority: P1)

Each of the five screens has its own address:

| Screen | Address |
|---|---|
| الرئيسية | `/` |
| المسارات | `/routes` |
| تعديل المسار | `/routes/edit` |
| المدن | `/cities` |
| إعدادات الرحلات | `/settings` |

Moving between screens works in several ways, and each one updates the address:
- choosing a sidebar item;
- any in-screen action that changes the screen in later phases;
- browser back and forward;
- typing an address.

The heading and the body cross-fade (fade-through) into the new screen. The sidebar, header
and banners stay in place.

**Why this priority**: an address per screen, history, and smooth transitions are what make
the port feel native on the web (Constitution V). Every later screen depends on it.

**Independent Test**: from the dashboard, open each sidebar item, then use browser back
through the whole history and forward again. Check the address, the active item, the
breadcrumb and the heading at each step.

**Acceptance Scenarios**:

1. **Given** the dashboard, **When** the admin chooses "المدن", **Then**:
   - the address becomes `/cities`;
   - "المدن" gets the active background (#eaf6ee, green #258549 text, weight 600) and the
     green dot;
   - the breadcrumb ends with "المدن";
   - the title becomes "مدن تربطها شبكة واحدة" with its subtitle;
   - the change is a fade-through of at most 300 ms.
2. **Given** the cities screen reached from the dashboard, **When** the admin presses the
   browser's back button, **Then** the dashboard is shown again at `/` and "الرئيسية" is
   active. Forward returns to `/cities`.
3. **Given** the edit screen (`/routes/edit`), **Then**:
   - "المسارات" shows the active background but **no** dot, exactly like the original;
   - the breadcrumb and the title read "تعديل المسار".
4. **Given** the admin types `/settings` in the address bar, **When** the app opens, **Then**
   it opens directly on the settings screen, with "إعدادات الرحلات" active.
5. **Given** the address `/`, **When** the app opens, **Then** it shows the dashboard.
   **Given** an unknown address such as `/abc`, **Then** it shows the dashboard and the
   address becomes `/`, without adding a history entry.
6. **Given** unsaved edits, **When** the admin moves between screens with the sidebar or the
   browser buttons, **Then** the edits are kept and the workspace stays unsaved.

---

### User Story 3 - Saving, exporting and save-state feedback (Priority: P1)

The page heading offers two actions on every screen: "تصدير البيانات" and "حفظ التغييرات".
The header pill always tells the admin where their work stands:

| State | Pill text | Dot color |
|---|---|---|
| unsaved edits | "تغييرات غير محفوظة" | amber #d99936 |
| saved at least once, no edits | "كل التغييرات محفوظة" | green #39aa65 |
| never saved, no edits | "نسخة أولية" | green #39aa65 |

**Why this priority**: saving is the only way work reaches the server. The admin must always
know whether it did.

**Independent Test**: with the demo data source, make an edit, watch the pill, save, watch
the button and the pill, then export and open the downloaded file.

**Acceptance Scenarios**:

1. **Given** the workspace has loaded with revision 0 and no edits, **Then** the pill reads
   "نسخة أولية" with a green dot.
2. **Given** an edit is made, **Then** the pill reads "تغييرات غير محفوظة" and its dot turns
   amber with a smooth color change.
3. **Given** the admin presses "حفظ التغييرات", **Then**:
   - while the save runs, the button reads "جارٍ الحفظ…" and is disabled (40% opacity,
     not-allowed cursor);
   - on success, the pill reads "كل التغييرات محفوظة" and the toast "تم حفظ شبكة المسارات بنجاح"
     appears at the bottom center.
4. **Given** the workspace has not loaded (still loading, or loading failed), **Then** "حفظ
   التغييرات" is disabled.
5. **Given** any screen, **When** the admin presses "تصدير البيانات", **Then**:
   - the browser downloads `mekroo-network.json`;
   - its content is byte-identical to the original's export of the same data, unsaved edits
     included;
   - the pill does not change.

---

### User Story 4 - Banners, toast and leave warning protect the admin's work (Priority: P2)

The shell surfaces problems and protects unsaved work:
- **Error banner** (pale red): shows the error message whenever there is one. While the
  workspace is not loaded, it is followed by the underlined link "تسجيل الدخول".
- **Sample banner** (pale green): shown while the revision is 0. It shows the badge "نسخة
  توضيحية" and the text about approximate demo data.
- **Toast**: dark green, with a check icon, at the bottom center. It disappears after 4 s.
- **Leave warning**: when the admin tries to reload, close the tab or leave the site with
  unsaved edits, the browser asks for confirmation.

**Why this priority**: these keep the admin informed and prevent data loss. They are
secondary to the frame and the navigation but required for parity.

**Independent Test**: make the demo source fail with a 401 and start the app. Then restore
it, save twice and simulate a conflict. Make an edit and try to reload.

**Acceptance Scenarios**:

1. **Given** loading fails with "يرجى تسجيل الدخول", **Then**:
   - the error banner shows "يرجى تسجيل الدخول" followed by "تسجيل الدخول";
   - the link opens `/signin-with-chatgpt?return_to=/` in the whole browser window;
   - the sample banner is also shown, because the revision is 0.
2. **Given** a save is rejected with a 409, **Then**:
   - the error banner shows "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ." with
     **no** sign-in link, because the workspace is loaded;
   - the banner slides in smoothly.
3. **Given** a first successful save (revision becomes 1), **Then** the sample banner collapses
   smoothly and does not come back.
4. **Given** a toast is shown, **Then** it fades in at the bottom center, 30 px from the
   bottom, above every other layer, and fades out after 4 s.
5. **Given** unsaved edits, **When** the admin reloads or closes the tab, **Then** the browser
   shows its native leave-page confirmation. **Given** no unsaved edits, **Then** no
   confirmation is shown.
6. **Given** the side tip, **When** "عرض تصميم التطبيق" is used, **Then** the app's Figma design
   opens in a new browser tab and the admin stays in the app.

### Edge Cases

- **Screen opened by address before loading finishes**: the requested screen is shown
  immediately with the demo data, as the original shows the demo before its fetch returns.
  Loading then replaces the data without changing the screen.
- **`/routes/edit` with no selected route**: the edit screen opens anyway. Its body (phase
  007) shows the original "اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم." empty state. The
  address carries no route id, because the original has no per-route links.
- **Back after creating a route**: creating a route opens the edit screen (phase 006) as a
  new history entry. Back returns to the routes screen and keeps the new route.
- **History entries**: each screen change adds one entry, and choosing the screen that is
  already shown adds none. Browser back and forward change the screen the same way the
  sidebar does: they do not change add mode, the selection or the data.
- **Brand link**: in the original it is a link to `#`. Here it scrolls the page back to the
  top and does not change the screen or the address.
- **Workspace card**: it is not interactive, exactly as in the original, even though it shows
  a chevron.
- **No navigation on phones**: at ≤650 the sidebar is hidden and no replacement menu
  appears, exactly as in the original. The admin moves between screens with in-screen
  buttons, the browser buttons or the address.
- **Short windows**: in the original, sidebar content that does not fit the window height is
  cut off and cannot be reached. Here the sidebar scrolls on its own when it does not fit.
  This is a deliberate deviation, because otherwise the profile and the tip could become
  unreachable and the frame would show overflow errors. At normal heights it looks
  identical.
- **Long error messages**: the error banner wraps onto several lines and never overflows.
- **Reduced motion**: when the system asks for reduced motion, the following happen
  instantly or with a plain fade, with no movement:
  - screen changes;
  - sidebar width changes;
  - banner appearance;
  - the toast;
  - pill color changes.
- **Leaving through the sign-in link with unsaved edits**: the browser's leave-page
  confirmation appears first, as in the original.
- **Same-screen choice**: choosing the active sidebar item again changes nothing and plays no
  transition.
- **Keyboard focus after a screen change**: focus stays on the control that caused the
  change, as on the original single page. Browser back and forward do not move it. A control
  that leaves the screen with the old body hands focus back to the page, so the next Tab
  starts again from the sidebar.
- **Page title**: the browser tab keeps the original title on every screen. The original has
  a single title, and per-screen titles would change what appears in history and bookmarks.

## Requirements *(mandatory)*

### Functional Requirements

**Layout and responsive frame**

- **FR-001**: The shell MUST render the original frame, right to left:
  - a fixed full-height sidebar on the right;
  - a main area beside it;
  - in the main area, in order: header, page heading, error banner, sample banner, screen
    body, footer.

  The header scrolls with the content; it is not fixed.
- **FR-002**: Every size, color, radius, spacing, font size and shadow of the frame MUST come
  from the matching rules of `reference/web/app/globals.css`:
  - `.app`, `.sidebar`, `.brand`, `.brand-icon`, `.workspace`, `.nav-label`, `nav button`,
    `.nav-dot`, `.side-tip`, `.profile`;
  - `main`, `header`, `.breadcrumb`, `.header-end`, `.save-state`, `.avatar`;
  - `.content`, `.page-heading`, `.eyebrow`, `.actions`, `.button`;
  - `.error`, `.sample`, `footer`, `.toast`.
- **FR-003**: The frame MUST follow the breakpoints of the original:
  - **≥1550 and >1200**: the base values.
  - **≤1200**: sidebar 185 px with 25 px 12 px padding; brand 25 px; workspace 9 px; content
    padding 24 px 18 px; actions gap 6 px; buttons 10 px padding and 10 px text.
  - **≤1000**: sidebar 74 px with 24 px 10 px padding; brand padding 0 5 px 25 px. Hidden:
    brand text, workspace card, nav label, side tip, profile and nav dots. Nav items show
    their icon only, centered, with 16 px padding. The page heading aligns to the top and
    its actions stack in a column.
  - **≤650**: no sidebar; main at full width; header 60 px high with 0 18 px padding;
    content padding 22 px 12 px; title 22 px. The page heading is a column with its actions
    in a row. The save-state text is 8 px, and the footer's second text is hidden.
- **FR-004**: Changes of sidebar width between breakpoints MUST animate smoothly, in at most
  300 ms. The main area's offset MUST follow the same animation, so nothing jumps or overlaps
  during a resize.

**Sidebar**

- **FR-005**: The sidebar MUST show the brand, the workspace card, the label "مساحة الإدارة",
  the four navigation items (with icons LayoutDashboard, Route, Building2 and Settings, at
  20 px), the side tip (Layers icon, ArrowUpRight 15 px on its link) and the profile with a
  live dot. All texts come from the Arabic catalogue of phase 001.
- **FR-006**: A navigation item MUST show the active style when its screen is current. Only
  the current screen's item shows the green dot. On the edit screen, "المسارات" shows the
  active style without the dot.
- **FR-007**: Choosing a navigation item MUST open its screen, with the same effect as the
  original sidebar: only the screen changes; add mode, selection and data are untouched.
- **FR-008**: The side-tip link MUST open
  `https://www.figma.com/design/LSbCIDAo0Q4w7dFb6x82zT/Mekroo` in a new browser tab.

**Header**

- **FR-009**: The breadcrumb MUST read "مساحة العمل", then a left chevron (14 px), then the
  current screen name: الرئيسية, المسارات, تعديل المسار, المدن or إعدادات الرحلات.
- **FR-010**: The save-state pill MUST read:
  - "تغييرات غير محفوظة" with an amber dot when the workspace is unsaved;
  - otherwise "كل التغييرات محفوظة" when the revision is not 0;
  - otherwise "نسخة أولية".

  The other two states use a green dot. A change of text and dot color MUST be animated, in at
  most 300 ms.
- **FR-011**: The header MUST end with the avatar "م" (34 px circle, 3 px white border, ring
  #dce6df).

**Page heading and actions**

- **FR-012**: The page heading MUST show "MEKROO NETWORK" (10 px Arial, 2 px letter spacing),
  then the title and the subtitle of the current screen. These are the five title and subtitle
  pairs of `page.tsx`, from the phase 001 catalogue. The title MUST be announced to assistive
  technology as a heading, like the original `<h1>`.
- **FR-013**: "تصدير البيانات" (Download icon 17 px) MUST download the current network as
  `mekroo-network.json`, with the exact phase 002 export text and the JSON file type, through
  the browser's normal download. It does not change the workspace state.
- **FR-014**: "حفظ التغييرات" (Save icon 17 px, primary) MUST request a save of the workspace.
  It MUST be disabled while the workspace is not loaded or a save is running. While saving,
  its label MUST read "جارٍ الحفظ…".

**Banners, footer and toast**

- **FR-015**: When the workspace has an error, an error banner MUST show it, announced to
  assistive technology as an alert. While the workspace is not loaded, the banner MUST also
  show the link "تسجيل الدخول". The link opens `/signin-with-chatgpt?return_to=/` on the
  app's own site, replacing the whole page.
- **FR-016**: While the revision is 0, the sample banner MUST show the badge "نسخة توضيحية"
  followed by the sample text.
- **FR-017**: Banners MUST appear and disappear with a smooth height and opacity transition,
  in at most 300 ms.
- **FR-018**: The footer MUST show "مكروو — إدارة شبكة النقل" and "صُممت لتجعل التنقل أقرب
  للجميع" at opposite ends (9 px, #a7b0aa, 25 px vertical padding).
- **FR-019**: The workspace toast (phase 002) MUST appear on every screen as the original
  `.toast`:
  - fixed at the bottom center, 30 px from the bottom, above every other layer, including
    dialogs and overlays;
  - background #1c4a32, white text, check icon 18 px, padding 15 px 25 px, radius 10;
  - dismissed after 4 s;
  - announced to assistive technology as a status.

**Addresses, history and transitions**

- **FR-020**: Each screen MUST have its own address:
  - `/` (dashboard), `/routes`, `/routes/edit`, `/cities` and `/settings`;
  - any unknown address MUST show the dashboard, and the address is replaced by `/` without
    adding a history entry.
- **FR-021**: The address and the workspace's current screen MUST stay in sync both ways:
  - any change of the current screen (sidebar, in-screen actions of later phases) MUST update
    the address and add one history entry;
  - any change of the address (browser back or forward, typed address) MUST set the current
    screen exactly like choosing it in the sidebar.
- **FR-022**: A screen change MUST play a fade-through of the page heading and the screen
  body, lasting at most 300 ms. The sidebar, header, banners and footer MUST stay still.
- **FR-023**: Leaving the app while there are unsaved edits MUST trigger the browser's native
  leave-page confirmation, whether by reload, closing the tab, typing another site's address,
  or following the sign-in link. Without unsaved edits there MUST be no confirmation.
  Changing screens inside the app MUST never trigger it.

**Interaction and accessibility**

- **FR-024**: Every interactive element of the frame MUST:
  - show the pointer cursor;
  - show the shared #34a853 keyboard focus ring;
  - give the shared press feedback.

  The interactive elements are the brand, the navigation items, the side-tip link, the
  export and save buttons, and the sign-in link. The keyboard Tab order MUST follow the
  original document order: brand, navigation items, side-tip link, export, save, sign-in
  link, then the screen body.
- **FR-025**: In the 74 px icons-only sidebar, each navigation item MUST keep its Arabic name
  as its accessible label.
- **FR-026**: All motion in the shell MUST use the shared durations and respect reduced
  motion: the transitions happen instantly or with a plain fade.

### Key Entities

- **Screen**: one of dashboard, routes, edit, cities or settings. Each has an address, a
  breadcrumb name, a heading title, a subtitle and the sidebar item it highlights (edit
  highlights routes).
- **Save state**: derived from the workspace's unsaved flag and revision. It is one of
  unsaved, saved or initial.
- **Workspace** (from phase 002): provides the current screen, data, revision, loaded, error,
  dirty, saving and toast, and receives the save, export and screen-change actions.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At 650, 1000, 1200 and 1550 px, every frame element matches the original's
  computed size, spacing, color and text, with no visible difference in a side-by-side
  comparison.
- **SC-002**: All five screens can be reached by address and through the sidebar. A full
  back-and-forward walk through 5 screen changes restores the right screen, address and
  active item at every step.
- **SC-003**: Screen changes, sidebar resizes, banner changes and toast appearance run
  without dropped frames on a typical laptop. Screen changes complete within 300 ms.
- **SC-004**: The exported file is byte-identical to the original's export for the same data,
  and its name is `mekroo-network.json`.
- **SC-005**: With unsaved edits, the leave-page confirmation appears every time the admin
  tries to reload or close the tab (100%). Without unsaved edits it never appears (0%).
- **SC-006**: The save-state pill shows the right state in 100% of these cases: initial,
  after an edit, while saving, after success, and after a failed save.
- **SC-007**: Keyboard-only users can reach and activate every frame control in the original
  document order, with a visible focus ring each time.

## Assumptions

- The workspace of phase 002 already holds the current screen, loading, saving, error, toast
  and export behavior. The shell adds no business rule.
- The toast presentation and timing from phases 001 and 002 are reused as is. This phase
  verifies them on the real frame.
- Screen addresses are new compared with the original, where every screen lives on `/`. They
  are required by Constitution V. The dashboard stays at the site root `/`, so the original
  address and the sign-in return path (`return_to=/`) still land on it.
- The sign-in path `/signin-with-chatgpt?return_to=/` is kept exactly as in the original. It
  belongs to the hosting site, not to this app.
- Navigation items have no hover color in the original CSS. They get only the shared press
  feedback and focus ring here. Any further hover polish is decided in phase 009.
- The screen bodies are empty in this phase. Phases 004–008 fill them without changing the
  frame.
- The browser decides the wording of its native leave-page confirmation. The original shows
  no custom text either.

## Deviations *(recorded per the constitution)*

| # | Deviation | Reason |
|---|---|---|
| D1 | Each screen other than the dashboard has its own address and history entry (the original keeps every screen on `/`). | Constitution V (web-native feel). With no history, the browser back button would leave the app. |
| D2 | Screen changes, sidebar width, banners and the save-state pill animate (the original switches instantly). | Constitution IV (motion). The final layout is identical. |
| D3 | The sidebar scrolls internally when the window is too short for its content (the original cuts it off). | Keeps the profile and tip reachable and avoids overflow errors. At normal heights the look is identical. |

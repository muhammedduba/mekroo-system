# Feature Specification: Foundation

**Feature Branch**: `001-foundation`

**Created**: 2026-10-21

**Status**: Draft

**Input**: User description: "Foundation of the Mekroo Admin Flutter Web app: create the Flutter web project (package mekroo_admin) with the Mekroo folder structure, main.dart/app.dart (GetMaterialApp.router, ar_SA, RTL, BotToast), AppBindingsServices, auto_route AppPages skeleton, and the design system extracted from reference/web/app/globals.css: AppColors (every hex, named semantically), AppDimensions, AppConstants (durations, limits), AppTextStyle (Alexandria 13px base, Arial for codes/eyebrow), AppBreakpoints (wide ≥1550, desktop, laptop ≤1200, tablet ≤1000, mobile ≤650) and AppStrings + ar_SA translations for every text in page.tsx. Shared layouts matching the CSS: button (default / primary / small, hover colors, disabled 0.4), labelled input, select, number field with min/max clamp, icon button with danger hover, panel, live dot, pressable. Copy and adapt from reference/mekroo/lib: app_controller_scope_layout, app_pressable_scale_layout, app_fade_slide_in, app_size_fade, core/api (ApiProvider without dart:io), core/error, state_app_enum, toasts, show_alert_dialog. A placeholder home renders with the right background (#f7f9fa) and font."

## Context

This is the first phase of porting the Mekroo Admin dashboard (`reference/web`) to a web app
that keeps the original UI and behavior exactly (Constitution I, II). It delivers no admin
screens. It delivers everything every later phase builds on:

- the app shell that boots in the browser;
- the design vocabulary taken from `reference/web/app/globals.css`;
- the Arabic text catalogue taken from `reference/web/app/page.tsx`;
- the shared controls;
- the error and network plumbing.

The users of this phase are the developers of phases 002–009. The admin user sees only an
empty page with the correct background, font and direction.

Names such as `AppColors`, `AppStrings` or `AppControllerScopeLayout` appear below because the
constitution (Principle III) makes them part of the project's contract with
`reference/mekroo/lib`. They are not free design choices of this spec.

## Clarifications

### Session 2026-10-21

- Q: How should the destructive-action confirmation look (original uses the browser's native
  `confirm()`)? → A: An in-app dialog styled with the original `.modal` tokens and the same
  question text, animated, with Esc and focus support. It is recorded as an intentional
  deviation.
- Q: Should Alexandria be fetched from Google Fonts at runtime like the original, or bundled
  with the app? → A: Bundle the font files (weights 300–700) with the app. There is no runtime
  font fetch.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The app boots as an Arabic RTL web page (Priority: P1)

An administrator opens the app in a desktop browser. The page loads with the dashboard
background (#f7f9fa) and text color (#17332b). Text uses the Alexandria font at the 13px base
size, laid out right-to-left. The browser tab title is the original's "مكروو | إدارة المسارات".

**Why this priority**: every later phase renders inside this shell; without it nothing else can
be built or demonstrated.

**Independent Test**: build and open the app in a browser, then check the background color,
the font family, the reading direction and the tab title against the original.

**Acceptance Scenarios**:

1. **Given** the app is opened at its root URL, **When** the first frame renders, **Then** the
   page background is #f7f9fa, default text is 13px Alexandria in #17332b, and layout
   direction is RTL.
2. **Given** the app is running, **When** the developer inspects the active locale, **Then**
   it is Arabic (Saudi Arabia, `ar_SA`), and framework texts (tooltips, date pickers, text
   selection menus) are Arabic.
3. **Given** a first visit with an empty browser cache and no internet access after the app
   files are served, **When** text renders, **Then** it is already in Alexandria. There is no
   flash of a fallback font, because the font ships with the app.

---

### User Story 2 - Developers style screens only from the shared design system (Priority: P1)

A developer building a later screen needs any color, size, radius, spacing, font size, shadow,
duration or breakpoint from the original CSS. They find it as a named constant and never type
a raw value into a widget.

**Why this priority**: UI parity (Constitution I) is only verifiable when every visual value
has a single traceable source.

**Independent Test**: compare the design-system constants against `globals.css`. Every
distinct color value there has a named constant. Every size, radius, spacing, font size and
shadow used by a CSS rule has a constant. A screen-width probe reports the right breakpoint
class at 650, 651, 1000, 1001, 1200, 1201, 1549 and 1550 px.

**Acceptance Scenarios**:

1. **Given** any hex color that appears in `globals.css` or as an inline color in `page.tsx`
   (#34a853, #32ade6, #e7ede9), **When** a developer looks it up, **Then** exactly one
   semantically named color exists for that value.
   - Colors with alpha suffixes such as `#2e9d5212` or `#fffef9ed` keep their alpha.
   - The route-color tints `color + '15'` and `color + '16'` are exposed as helpers.
2. **Given** a viewport width, **When** the breakpoint is evaluated, **Then** the bands are:

   | Width | Class |
   |---|---|
   | ≥1550 | wide |
   | 1201–1549 | desktop |
   | 1001–1200 | laptop |
   | 651–1000 | tablet |
   | ≤650 | mobile |

   The original's cascading behavior is preserved: rules for "≤1200" also apply to tablet and
   mobile, and rules for "≤1000" also apply to mobile.
3. **Given** text styles, **When** a developer needs the code/eyebrow typography, **Then** an
   Arial-based style exists: the eyebrow is 10px with 2px letter spacing, and route codes are
   600 10px Arial, LTR. Every other style is Alexandria-based.

---

### User Story 3 - Every original text is available in Arabic by key (Priority: P1)

A developer needs to show any text of the original UI. They find a key for it whose Arabic
value is identical, character for character, to the text in `page.tsx`.

The catalogue covers:

- labels, placeholders and titles;
- tooltips, aria labels, toasts and confirmations;
- empty states, hints and the page metadata title and description.

**Why this priority**: Constitution VI requires that no user-visible literal sits in a widget,
and parity requires the exact same wording.

**Independent Test**: extract every Arabic string from `page.tsx` and `layout.tsx` and check
that each exists as a translation value. Check that the Arabic catalogue and the key list
match one to one.

**Acceptance Scenarios**:

1. **Given** the original's texts, **When** they are compared with the Arabic catalogue,
   **Then** 100% of them are present with identical wording, punctuation and diacritics. This
   includes "…", "؛", "،", "٦" and the tatweel in "مكــروو".
2. **Given** a text built from dynamic parts (for example "{n} مسارات", "نقطة {n}",
   "{name}: {count} مسارات", "{min} دقيقة تقريبًا"), **When** it is rendered, **Then** it is
   produced from a parameterised translation. The output is identical to the original's
   string concatenation, including spacing.
3. **Given** a key with no translation, **When** the developer runs the test suite, **Then** a
   test fails and names the missing key.

---

### User Story 4 - Shared controls look and react exactly like the original CSS (Priority: P2)

A developer composes screens from shared controls that already match the original CSS in
every state (rest, hover, pressed, focused, disabled) at every breakpoint.

| Control | Original CSS |
|---|---|
| Button (default, primary, small) | `.button` |
| Labelled input | `label` + `input` |
| Select | `select` |
| Number field | `input[type=number]` |
| Icon button (danger variant) | `.icon-button` |
| Panel | `.panel` |
| Live dot | `.live-dot` |
| Pressable wrapper | — |

**Why this priority**: every screen in phases 003–008 is built from these. Getting them right
once prevents drift.

**Independent Test**: a widget-test gallery renders each control in each state at 650 / 1000 /
1200 / 1550 widths and checks sizes, colors, radii, paddings, font sizes and cursors against
the CSS values.

**Acceptance Scenarios**:

1. **Given** a default button, **When** the pointer hovers it, **Then** its background changes
   from white to #f3f8f4. It has a 1px #dfe7e1 border, 8px radius, 11px × 14px padding, 11px
   text and an 8px icon gap. At ≤1200 it has 10px padding and 10px text.
2. **Given** a primary button, **When** hovered, **Then** its background goes from #2e9d52 to
   #278947. It has white text and a 0 2px 3px #2e9d5212 shadow.
3. **Given** a small button, **When** rendered, **Then** padding is 7px × 9px and text is 10px.
4. **Given** any disabled button, **When** rendered and hovered, **Then** opacity is 0.4, the
   cursor is "not-allowed", and it does not react to press or hover.
5. **Given** an icon button with the danger variant, **When** hovered, **Then** its icon color
   changes from #8f9c94 to #c25555.
6. **Given** a labelled input, **When** rendered, **Then** the label is 11px #687970 and the
   field sits 7px below it.
   - The field has a 1px #e1e7e4 border, 8px radius, 11px padding, white fill and #213d33
     text.
   - When the field has keyboard focus, it shows a visible #34a853 focus outline.
7. **Given** a number field with min 1 and max 120, **When** the user types 500, **Then** the
   committed value is 120.
   - When the user clears the field, the committed value follows the original's
     `Number('') = 0` rule and is then clamped (here to 1).
   - Arrow Up/Down step the value by the field's step, as a native number input does.
8. **Given** a select, **When** opened with the keyboard or the mouse, **Then** it shows the
   options with input-like styling and commits the chosen value.
9. **Given** a panel, **When** rendered, **Then** it has 24px padding, a white background, a
   1px #e0e8e2 border, 12px radius and 300px min height. At ≤650 the padding is 15px.
10. **Given** a live dot, **When** rendered, **Then** it is a 6px #39aa65 circle.
11. **Given** any interactive control, **When** the pointer is over it, **Then** the cursor is
    a pointer (or not-allowed when disabled). When pressed, it gives short press feedback
    whose duration comes from the shared constants and respects reduced-motion.

---

### User Story 5 - Shared plumbing for later phases (Priority: P2)

A developer of a later phase needs the following ready to use:

- a feature controller that is disposed with its page;
- entrance and size animations;
- typed failures;
- a web-safe HTTP client;
- a loading-status enum;
- toast helpers that look like the original toast (bottom center, #1c4a32, white text, check
  icon, auto-dismissed after 4 seconds);
- a confirmation dialog that replaces the browser `confirm()`.

**Why this priority**: phases 002–008 depend on all of these, but they can be verified on their
own without any screen.

**Independent Test**: unit and widget tests cover each piece:

- the scope disposes its controller when the page is removed;
- a toast appears bottom center with the original style and disappears after 4 seconds;
- the confirmation dialog returns "confirmed" or "cancelled";
- the HTTP client maps 400 / 401 / 403 / 409 / network errors to typed failures that carry the
  server's Arabic `{error}` message;
- the app compiles for the web with no use of desktop/mobile-only platform libraries.

**Acceptance Scenarios**:

1. **Given** a page wrapped in the controller scope, **When** the user navigates away and the
   page is disposed, **Then** its controller is closed and removed. Reopening the page creates
   a fresh controller.
2. **Given** a success message, **When** the toast helper is called, **Then** a toast with the
   original look appears at the bottom center (30px from the bottom). It animates in, stays 4
   seconds, then animates out. A new toast replaces the current one.
3. **Given** a destructive action, **When** the confirmation dialog is shown with the
   original's question text (for example "حذف هذا المسار وجميع نقاطه؟"), **Then** it is
   modal. Esc or cancel returns "not confirmed", and confirm returns "confirmed".
4. **Given** a request whose server answers with a 409 status and
   `{error: "<Arabic message>"}`, **When** the client completes, **Then** the result is a
   conflict failure carrying that Arabic message. It does not throw.
5. **Given** the browser is offline, **When** a request is made, **Then** the result is a
   connection failure with an Arabic message.

---

### User Story 6 - Navigation skeleton is ready for per-screen URLs (Priority: P3)

The app has a route configuration with one initial placeholder home route. Later phases add
the dashboard, routes, edit, cities and settings routes without restructuring it. Browser URL
handling works through the router from day one.

**Why this priority**: per-screen URLs (Constitution V) arrive in phase 003, but the skeleton
must exist so they can be added without reworking app startup.

**Independent Test**: open the root URL and the placeholder renders. Use browser reload and the
placeholder renders again with no errors.

**Acceptance Scenarios**:

1. **Given** the root URL, **When** the app loads, **Then** the placeholder home page renders
   inside the shell.
2. **Given** an unknown URL, **When** the app loads it, **Then** the app shows the placeholder
   home instead of a crash or blank page.

### Edge Cases

- **Font host unreachable** (offline, blocked Google Fonts): nothing changes, because
  Alexandria and the Arial substitute are bundled and no font is requested from a third-party
  host.
- **Viewport widths exactly at a boundary** (650, 1000, 1200, 1550): each resolves to the
  same class as the CSS media query. `max-width:650px` includes 650, and `min-width:1550px`
  includes 1550.
- **Number field input**:
  - Non-numeric text, an empty field, "-", or a value with several decimal points: the
    committed value follows the original's `Number()` coercion then the clamp, and `NaN`
    never reaches the data.
  - Expected commits for a 1–120 field:

    | Typed | Committed |
    |---|---|
    | "" or "  " | 1 (`Number` gives 0, clamped) |
    | "1e3" | 120 |
    | "+5" | 5 |
    | "1.2.3" | no commit (invalid) |
    | "-" or "1e" | no commit (incomplete) |
    | "36." | 36, text kept |

  - The visible text does not jump while the user is typing a partial number such as "36."
    or "-".
- **Very long Arabic labels** in buttons: they stay on one line (`white-space: nowrap`), as in
  the original.
- **Reduced-motion preference on**: press feedback and entrance animations are shortened to
  zero or a plain cross-fade, and nothing moves.
- **HTTP response is not JSON or has no `error` field**: the failure carries the Arabic
  fallback message of its failure type (see the api-provider contract). The original load
  fallback "تعذر تحميل البيانات" is kept as its own key for phase 002.
- **Two toasts fired back to back**: only the latest one is visible, as in the original, where
  setting the toast state replaces the text and the 4-second timer restarts.

## Requirements *(mandatory)*

### Functional Requirements

**App shell**

- **FR-001**: The project MUST be a web-only app named `mekroo_admin`. Its source tree MUST
  mirror `reference/mekroo/lib`: `lib/main.dart`, `lib/app.dart`,
  `lib/app/{configs,core,features,routes}`, with sub-folders named as in Mekroo (animations,
  constant, enums, i18n, layouts, theme, utils, api, error, services).
- **FR-002**: The app MUST start with Arabic (`ar_SA`) as its only locale, RTL direction,
  Arabic framework localisations and the toast overlay installed. The text scale MUST be fixed
  at 1.0 so CSS pixel sizes map 1:1 to rendered sizes.
- **FR-003**: Global dependencies (router, HTTP client and any app-wide services) MUST be
  registered in one central bindings service before the app starts. Feature controllers are
  registered there lazily.
- **FR-004**: The router MUST define a placeholder home as the initial route and handle
  unknown paths by showing it. Route paths MUST be declared as named constants.
- **FR-005**: The browser tab title MUST be "مكروو | إدارة المسارات", and the page meta
  description MUST be "إدارة شبكة النقل والمدن والمسارات ونقاط الخريطة".

**Design system**

- **FR-006**: The color catalogue MUST contain one semantically named constant for every
  distinct color value in `globals.css`, plus the inline colors of `page.tsx`. Each constant
  MUST carry a short comment naming its CSS origin, for example "sidebar border". It MUST also
  provide a helper that applies the original's hex alpha suffixes (`15`, `16`) to a route
  color.
- **FR-007**: The dimension catalogue MUST contain every size, padding, margin, gap, radius,
  border width, font size, letter spacing, line height and fixed width/height used by
  `globals.css`, grouped by kind as in Mekroo's dimension file.
  - It MUST also contain the Lucide icon sizes used in `page.tsx` (13, 14, 15, 16, 17, 18,
    19, 20, 21, 22, and 24 as the default).
  - The non-pixel layout values (content max width 1900, viewport-relative heights, the
    `65%` search width and the grid fractions) belong to the screens that use them and are
    added in those phases.
- **FR-008**: The constants catalogue MUST contain:
  - animation durations (press, hover, entrance, stagger, fade-through, modal, toast
    in/out);
  - the toast lifetime (4000 ms);
  - opacities (disabled 0.4);
  - the data limits from the original: max cities 200, max routes 2000, max points 1000,
    speed 1–120, stop 0–60, transfer 0–60, lat −85..85, lng −180..180, map zoom 5..18
    default 14, name ≤100, code ≤20;
  - the defaults: new route color #34a853, speed 20, point stop 0.5, new city lat 34.73 and
    lng 36.71.
- **FR-009**: The text-style catalogue MUST provide:
  - an Alexandria base style of 13px with weights 300–700;
  - named styles for every font-size and weight combination used by the CSS;
  - Arial-based styles for the eyebrow (10px, letter spacing 2px), route codes (600 10px),
    point indices (11px), pins (600 10px), the attribution (9px) and the phone preview code
    (14px).

  The element defaults of `globals.css` MUST exist as named styles:
  - body: 13px, color #17332b;
  - h1: 27px, weight 600, −1px letter spacing; 22px at ≤650;
  - h2: 19px;
  - p: color #84918b, line height 1.9;
  - label: 11px, color #687970.

  Line heights 1.9, 1.8, 1.7 and 2 MUST be available where the CSS sets them. Both font
  families MUST be bundled with the app: Alexandria, and Arimo standing in for Arial (see
  Assumptions).
- **FR-010**: The breakpoint catalogue MUST expose the five bands (wide ≥1550, desktop
  1201–1549, laptop 1001–1200, tablet 651–1000, mobile ≤650). It MUST also expose cascading
  queries matching the CSS media queries (`≥1550`, `≤1200`, `≤1000`, `≤650`). Like CSS media
  queries, they are evaluated against the browser viewport width, never a container's width.
- **FR-011**: The shadow catalogue MUST contain every `box-shadow` in the CSS, expressed with
  the same offsets, blur and color.

**Text catalogue**

- **FR-012**: Every user-visible text in `page.tsx` and `layout.tsx` MUST exist as a key with
  an `ar_SA` value identical to the original. This covers visible text, placeholders,
  `title` tooltips, `aria-label`s, `confirm()` questions, toasts, error fallbacks and
  metadata.
  - Texts with dynamic parts MUST be parameterised translations producing the identical
    string.
  - Keys MUST be grouped in regions per screen or area, as in Mekroo's strings file.
  - The literal "MEKROO NETWORK" eyebrow, the "9:41" phone clock, "%" and the OSM attribution
    text MUST also be keys.
  - Text split across JSX elements keeps one key per rendered fragment, so each fragment can
    keep its own style. Examples are the breadcrumb "مساحة العمل" + screen name and the count
    chips.
  - Texts not present in the original MUST be marked in the catalogue as additions with a
    reason. These are the in-app dialog buttons (from the confirm deviation) and the typed
    failure fallbacks. They MUST NOT replace any original text.

**Shared controls**

- **FR-013a** (focus and press, all controls):
  - **Focus ring**: keyboard focus shows a 2px #34a853 ring that follows the control's
    radius. Buttons, links and selects show it only for keyboard focus (browser
    `:focus-visible`). Text and number inputs show it on any focus.
  - **Press feedback**: a scale to 0.97 over 120 ms. The CSS defines no press state; this is
    added by Constitution IV and recorded here as an addition. With reduced motion there is
    no scale.
  - **Hover**: hover color changes animate over 150 ms.
  - **Breakpoint rules**: the only breakpoint-dependent control rules in this phase are the
    button's ≤1200 reduction and the panel's ≤650 padding.
  - **Disabled state**: only buttons have one (original `button:disabled`). The original
    never disables inputs, selects or icon buttons, so no disabled style is defined for them.
    Inputs have no hover style, as in the CSS.
- **FR-013**: The button MUST support:
  - default, primary and small variants, combinable as in `button small primary`;
  - an optional leading icon;
  - hover, pressed, focus and disabled states with the exact CSS values;
  - the ≤1200 size reduction;
  - a pointer cursor, or not-allowed when disabled.
- **FR-014**: The labelled input MUST provide the label above the field, the CSS field style,
  a #34a853 focus outline, optional LTR direction (for codes), placeholder, max length and
  autofocus. Variants:
  - **dense**: `.details input`, 10px text and 9px padding;
  - **bare**: transparent and borderless, for `.point-top input` (4px × 0 padding, 10px) and
    `.search input` (12px × 8px padding, 10px).
- **FR-015**: The select MUST match the input style, support a label, keyboard operation and
  an accessible label. A borderless variant MUST be available for the toolbar city select
  (transparent, 600 weight, 90px wide).
- **FR-016**: The number field MUST accept an optional min, an optional max and a step. When
  min and max are absent, no clamp is applied, as with the settings transfer field, which the
  original does not clamp.
  - **Commit**: on every change it MUST commit `clamp(Number(text))` exactly as the original
    `onChange` handlers do. Arrow Up/Down MUST step the value.
  - **Displayed text**: it MUST follow the original controlled input. The text is replaced by
    the committed value as soon as `Number(text)` differs from it. For example, typing 500 in
    a 1–120 field shows 120 at once. An emptied field shows the committed `clamp(0)`
    immediately.
  - **Incomplete input**: text that JS `Number()` cannot parse ("-", "1e", "1.2.3") is kept
    as typed and not committed until it becomes a number. "36." parses as 36: it commits 36
    and its text is kept, because `Number("36.")` equals the committed value.
- **FR-017**: The icon button MUST match `.icon-button` (5px padding, transparent, #8f9c94),
  with a tooltip text, an accessible label and a danger variant that turns #c25555 on hover.
- **FR-018**: The panel and live dot MUST match their CSS. The pressable wrapper MUST apply
  the FR-013a focus, press and hover rules and a pointer cursor to any child.

**Plumbing adapted from Mekroo**

- **FR-019**: The following MUST be adapted from Mekroo, keeping Mekroo's structure and
  comments and replacing values with this project's catalogues:
  - the controller scope layout;
  - the pressable scale layout;
  - the fade-slide-in and size-fade animations;
  - the status enum;
  - toasts;
  - the alert dialog.

  Specifically:
  - Toasts MUST reproduce the original `.toast`: fixed bottom center, 30px from the bottom,
    #1c4a32, white, 15px × 25px padding, 10px radius, 0 6px 30px #0002 shadow, check icon
    18px, 10px gap, 4 s lifetime.
  - The confirmation dialog MUST present the original confirmation questions and return a
    yes/no result.
  - **Toast motion**: the toast fades in and slides up 12px over 250 ms, and fades out over
    250 ms. This is an addition, because the original toast is static. With reduced motion it
    only fades.
  - **Dialog motion**: the dialog fades in and scales from 0.96 over 200 ms.
  - **Dialog keyboard**: initial focus is on the cancel button, Enter activates the focused
    button, Esc cancels, and Tab stays inside the dialog.

  The copied Mekroo files keep their names, regions, public function names and comment
  style. Only these parts change:
  - values are replaced by this project's catalogues;
  - `dart:io` is removed;
  - the auth/token handling is removed (the original has none);
  - `ApiProvider` errors become typed failures instead of `"code|message"` strings. This is a
    deliberate adaptation, so the 409 Arabic message survives unparsed.
- **FR-020**: The HTTP layer MUST work in the browser without desktop/mobile-only platform
  libraries. It MUST send and receive JSON, and it MUST map status codes 400 (and 422),
  401, 403, 404, 409 and 5xx, timeouts and connection errors to typed failures. Each failure MUST carry the
  server's Arabic `error` message when present, or an Arabic fallback.
- **FR-021**: Every animation helper and control animation MUST read durations from the
  constants catalogue and MUST honor the platform reduced-motion setting.
  - With reduced motion, movement (slide, scale) has zero duration.
  - Opacity changes may remain as a fade of at most 150 ms.

**Placeholder and quality**

- **FR-022**: The placeholder home MUST render the body background (#f7f9fa), the base font
  and the text color. It MUST follow the project's page pattern so later phases can copy it:
  - a route page wrapped in the controller scope;
  - a controller with the region layout and a single event dispatcher;
  - sealed events with factory constructors;
  - an Equatable state with a default object and `copyWith`.
- **FR-023**: Static analysis MUST report no issues. `reference/` MUST be excluded from
  analysis and builds.

### Key Entities

- **Design token**: a named visual value (color, dimension, duration, text style, shadow,
  breakpoint) with its CSS origin.
- **Text key**: an identifier with its exact Arabic value and, when dynamic, its named
  parameters.
- **Failure**: a typed error outcome (bad request, unauthorized, forbidden, not found,
  conflict, server, timeout, connection, unknown) carrying an Arabic message and an optional
  status code.
- **Load status**: the shared lifecycle states (initial, empty, loading, loaded, success,
  refresh success, failure).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Opening the built app shows the placeholder with background #f7f9fa, Alexandria
  text and RTL direction within 3 seconds on a normal broadband connection.
- **SC-002**: 100% of the distinct color values in `globals.css` (127 including alpha
  variants) and the three inline colors of `page.tsx` map to named color constants, checked
  by an automated test against a list extracted from the CSS.
- **SC-003**: 100% of the Arabic texts in `page.tsx` and `layout.tsx` exist in the Arabic
  catalogue with identical wording, checked by an automated test. Zero keys are missing a
  translation.
- **SC-004**: Each shared control passes widget tests at 650, 1000, 1200 and 1550 px widths
  for rest, hover, pressed, focused and disabled states, with values equal to the CSS.
- **SC-005**: Breakpoint evaluation returns the same class as the CSS media queries for every
  width from 320 to 2560 px, verified at all band edges: 650/651, 1000/1001, 1200/1201,
  1549/1550.
- **SC-006**: The number field commits the same value as the original `onChange` for a table
  of at least 15 input cases (empty, negative, over max, decimals, "-", "1e3", spaces).
- **SC-007**: Static analysis reports 0 issues, and all tests pass.
- **SC-008**: Hover and press feedback on controls starts within one frame of the pointer
  event and runs at 60 fps on a mid-range laptop.

## Assumptions

- **Language**: only Arabic (`ar_SA`) is shipped. The original has no other language, so an
  English catalogue is out of scope.
- **Theme**: only a light theme is shipped, because the original has no dark mode.
- **Browser confirmations**: the original uses the browser's native `confirm()`. This phase
  provides an in-app confirmation dialog with the same question texts, styled with the
  original's modal tokens (white, 18px radius, 30px padding, blurred #15291f88 overlay), so it
  can animate (Constitution IV). Confirmed in clarification 2026-10-21.

  This is recorded here as an intentional deviation, per Governance. Reason: a native dialog
  cannot follow the motion and focus rules and looks different in each browser.
- **Fonts** (clarified 2026-10-21): Alexandria (weights 300–700) ships with the app as font
  assets and is never fetched at runtime.

  Intentional deviation: the original loads it from Google Fonts. Reason: no fallback-font
  flash, offline-safe, and deterministic golden tests.
- **Arial**: the web renderer can only draw registered fonts and cannot use the visitor's
  system Arial. So the CSS "Arial" (eyebrow, codes, indices, pins, attribution) is rendered
  with a bundled metric-compatible substitute: Arimo, which has Arial's glyph widths and an
  open license.

  Intentional deviation. Reason: Arial cannot be bundled, and an unregistered family would
  fall back to an unrelated font.

  Parity criterion: Arimo has the same advance widths as Arial, so code, eyebrow and pin
  text occupy the same width as in the original.
- **Font licenses**: the font license files (SIL OFL 1.1 for both Alexandria and
  Arimo) ship with the font assets.
- **Hosting**: screens get clean path URLs, without "#". The static host MUST therefore serve
  `index.html` for unknown paths. The development server already does.
- **Sign-in**: there is no authentication in this phase. The original's sign-in link and 401
  handling arrive in later phases. The HTTP client only needs to surface 401/403 as typed
  failures.
- **Placeholder home**: the placeholder lives at the root path. Phase 003 replaces it with the
  real per-screen routes (dashboard, routes, routes/edit, cities, settings).
- **Dependencies**: the stack named in the `PHASES.md` tech note is used. `flutter_screenutil`
  is deliberately not used (Constitution III): CSS px equals logical px.

## Out of Scope

- Network data models, repositories and workspace state (phase 002).
- Sidebar, header, page heading, banners and footer (phase 003).
- Any admin screen, map or chart (phases 004–008).

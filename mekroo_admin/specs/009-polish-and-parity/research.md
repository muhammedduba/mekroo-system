# Research: Polish and Parity

## R1. Running the original

- **Decision**: build the unchanged `reference/web/app/page.tsx` with esbuild in the session
  scratchpad (React 19.2.0, `lucide-react` 1.60.0) and serve it with `globals.css`.
  - **Server stub**: a `fetch` stub answers `/api/network` as `docs/02-API-INTEGRATION.md` describes:
    - `GET` returns `{revision:0, data:null}`, so the page shows its own demo data, as a fresh account
      does;
    - `PUT` returns `{revision: n+1}`, or `409 {error}` when the probe asks for a conflict;
    - every PUT body is kept, for the export and save checks.
  - **Fonts**: the bundled Alexandria files, and Arimo for Arial (recorded deviation of 001), loaded
    with `@font-face`. This gives both apps the same glyphs.
  - **Map tiles**: in comparisons, both apps' tile requests are answered with the same fixed image
    (CDP `Fetch` interception). This keeps screenshots deterministic and the error banner hidden.
- **Verified**: the bundle is 247 KB. The dashboard at 1600 matches the original's look (screenshot
  `orig_dash_1600.png`), with 0 console errors and 0 outside requests.
- **Why 1.60.0**: `lucide_icons_flutter` 4.0.1 bundles Lucide 1.60.0, so both apps draw identical
  glyphs.
- **Rationale**: this is the original's own code with the same data. It is closer to "the running
  original" than the hand-built markup of phase 008. The `source/` server package that
  `01-SETUP.md` runs is not in `reference/`.
- **Alternatives considered**:
  - **Hand-written HTML per screen** (phase 008): it can drift from `page.tsx`.
  - **The deployed site**: it needs a ChatGPT sign-in and its data is not the demo.

## R2. Tab order

- **Decision**: the expected order of each screen is the original's, measured by pressing Tab in
  the running original at 1600 (`orig_taborder.mjs`). The orders are copied into
  [contracts/polish-ui.md](contracts/polish-ui.md) §2.
- **Findings**:
  - **Sidebar**: the brand link, the 4 nav buttons, then "عرض تصميم التطبيق". The profile card and
    the user chip are not focusable.
  - **Page actions**: "تصدير البيانات", then "حفظ التغييرات". The header itself has no focusable
    item.
  - **Map**: zoom in, zoom out, center, then the attribution link, then "معاينة".
  - **Editor**:
    - delete route, then the fields in DOM order: name, code, colour, status, speed;
    - then "إضافة نقطة", then the points from `nodes[0]` (drawn at the bottom) upward;
    - per point: name, delete, up, down, summary. A disabled arrow is skipped.
  - **Modals**: the name field has the focus when a modal opens. Tab past the create button leaves
    the modal for the page behind it, which D2 changes.
- **Flutter side**:
  - **Traversal**: the app's traversal is `ReadingOrderTraversalPolicy`. Where its geometric order
    differs from the original (the bottom-up point list), an `OrderedTraversalPolicy` /
    `FocusTraversalOrder` group gives the original's order.
  - **Tests**: a widget test presses Tab from the page start and records each focused control's
    semantics label. Its list must equal the contract's.

## R3. Overlays and keyboard

- **Facts**:
  - `showAppDialog` uses `showGeneralDialog`, whose route takes the navigator's edge behaviour. The
    auto_route navigator uses the default `parentScope`, so Tab can leave the dialog.
  - `FocusScope` cannot take an edge behaviour, but `FocusScopeNode` can.
  - The route already returns the focus to the previously focused node of the page when it pops.
- **Decision**:
  - `showAppDialog` gives its inner `FocusScope` a `FocusScopeNode(traversalEdgeBehavior:
    closedLoop)`, so Tab wraps inside (D2).
  - Esc already closes every `showAppDialog` overlay (the CallbackShortcuts binding). The preview,
    both modals and the confirmation all use it.
  - Focus on close: the route's restore handles an opener that still exists. When the opener is gone
    (the confirmed delete of a route, a point or a city), the page's focus goes to the nearest logical
    control (FR-010).
  - **Confirmation focus**: it stays on "cancel", as phase 001 decided (clarified in this phase,
    spec D4). The browser's `confirm()` would focus OK.
  - **Select menus**: the open menu is its own popup route and consumes Esc first (FR-009).
- **Alternatives considered**: a custom `ModalRoute` subclass. It is more code for the same result.

## R4. Interaction inventory

- **Base**: `AppPressableLayout` already gives every clickable element:
  - the pointer cursor ("not allowed" when disabled);
  - Enter / Space activation;
  - the keyboard-only ring (Chrome `:focus-visible`);
  - the press scale.

  The fields show their ring on any focus (Chrome `:focus`). The controls with CSS hover values
  already use them: `.button`, `.button.primary` and `.danger`.
- **Gaps found**:
  - **Nav items**: no hover (deferred by 003).
  - **Links with no hover**: the brand link, "عرض تصميم التطبيق", "تسجيل الدخول" and the attribution.
    They are also announced as buttons, not links.
  - **Plain icon buttons with no hover**: the modal X, the preview X and the point delete X. The
    point arrows and the summary have hover already (007 D3).
- **Decision**: the shared hover changes for elements without a CSS hover rule (D1) reuse looks that
  are already in the app:
  - **Background items** (nav items that are not active): `AppColors.buttonHover` (`#f3f8f4`), like
    the route cards (006 D5) and the map tools (005 D2).
  - **Plain icon buttons**: icon colour `AppColors.text` (`#17332b`), like the point arrows (007 D3).
  - **Text links**: the text is underlined. The sign-in link is already underlined (`.error a`), so it
    gets the brand's change.
  - **The brand and the sign-in link**: 85 % opacity.

  Links get `Semantics(link: true, linkUrl: …)` instead of `button: true`, through a `isLink` flag on
  `AppPressableLayout`. The flag changes only semantics; the look stays the same.
- **Rationale**: one look per element type, all from existing tokens. The table in contracts §1
  lists them.

## R5. Reduced motion

- **Findings**: phases 003–008 route almost every duration through `context.motion` /
  `context.fade`. The exceptions:
  - **`AppFadeSlideIn`**: it checks `reduceMotion` once at the top, which is correct.
  - **Toasts**: they read the platform flag, because they have no `BuildContext`; that is correct
    too.
  - **Sidebar and nav dot**: they pass an integer to `AppAnimatedSizeFade`, which applies
    `context.motion` itself.
  - **Shell scroll-to-top**: it takes the duration from its event, so it is checked at the call
    site.
  - **Map tile fade-in**: flutter_map's `TileDisplay.fadeIn` default ignores the setting.
- **Decision**:
  - the motion inventory of contracts §3 lists every animation;
  - a test pumps each screen with `disableAnimations: true` and checks every entry's final state on
    the first frame after its trigger, or after the short fade;
  - the tile layer uses `TileDisplay.instantaneous()` when motion is reduced. Changing the setting
    rebuilds only the display option, never the tile layer (FR-023 of 005).

## R6. Text lines (even-leading pass)

- **Facts**: `globals.css` sets `line-height` only on these rules:
  - `p` (1.9);
  - `.sample` (1.7);
  - `.estimate-note p` (1.9);
  - `.empty` (2);
  - `.chart-caption` (1.8);
  - `.dashboard-note` (1.8).

  Every other text uses Chrome's `normal` line, which for Alexandria is
  `round(0.968·s) + round(0.251·s)`. Phase 008 added `AppTextStyle.normalLine` and used it on fields,
  labels and its own screens.
- **Decision**:
  - The catalogue styles of `AppTextStyle` that stand for a `normal` line (headings, labels, `small`,
    badges, buttons and so on) carry `normalLine` themselves. A helper
    `AppTextStyle.sized(style, size)` replaces `copyWith(fontSize:)` on such styles and recomputes the
    line for the new size.
  - The styles with a CSS `line-height` keep it.
  - The earlier layout tests whose expected heights came from Flutter's line are updated to the
    values measured in the running original (R1).
- **Rationale**: the fix happens once at the source. Phase 008 showed that fixing call sites one by
  one leaves gaps.

## R7. Golden tests

- **Decision**:
  - `test/goldens/` holds one test file per screen family, tagged `golden` (`dart_test.yaml` declares
    the tag).
  - Each test boots the real app with `pumpShellAt`, the demo data and `disableAnimations: true`, so
    there is no settle timing, plus an extra `pumpAndSettle`.
  - Each image is the whole viewport, compared with `matchesGoldenFile`.
- **Fonts in tests**:
  - Alexandria and Arimo come from `preloadAppFonts`.
  - The Lucide icon font is loaded with `FontLoader('packages/lucide_icons_flutter/Lucide')`. Without
    it, the icons draw as test-font boxes.
  - A `loadGoldenFonts()` helper does both.
- **Map tiles**: the test harness's offline `PendingTileProvider` (phase 005) never delivers a tile.
  Maps then show only their own background, line, pins and overlays, so they are deterministic with
  no extra provider.
- **Platform**: the baselines are made on Windows, the project's development machine.
  `flutter_test_config.dart` under `test/goldens/` skips the comparison on other systems (spec
  Assumptions).
- **Count**: 5 screens × 4 widths, plus 6 overlays and states × 2 widths = 32 images (SC-005). The
  viewport is 1200 tall for the 5 screens, so whole pages are captured (the same height as the parity
  probe), and 900 tall for the overlays and states (contracts §5).
- **Alternatives considered**: `golden_toolkit` / `alchemist`. They are not in the stack, and plain
  `matchesGoldenFile` is enough.

## R8. Parity measurement

- **Method** (memory: browser parity measurement):
  - release build of this app and the original (R1), both in headless Chrome at 650 / 1000 / 1200 /
    1600 and height 1200, `deviceScaleFactor` 1;
  - the original's boxes are read with `getBoundingClientRect`;
  - this app's boxes are read by scanning 1:1 screenshots for border, background and text colours
    (`png_scan.mjs`), not from the semantics DOM;
  - same fixed tile image in both apps.
- **Regions** per screen are listed in contracts §4. Each region has a few boxes: panel, heading,
  first row or card, buttons and fields.
- **Pixel diff**: an extra check per width. The two screenshots are compared and differing areas are
  reported. Text antialiasing differs between Chrome's text and CanvasKit, so the boxes are the pass
  criterion, and the diff only points at the areas to look at.

## R9. Tile caching and loading

- **Facts**: flutter_map 8.3.2 on the web.
  - **Fetching**: `NetworkTileProvider` fetches through the browser, so Chrome's HTTP cache applies.
    OSM tiles carry long `Cache-Control` max-age values.
  - **Decoding**: decoded tiles go to Flutter's `ImageCache`, keyed by URL.
  - **Rebuilds**: each screen change builds a new `AppMapLayout` with its own `TileLayer`.
  - **Failures**: the default `evictErrorTileStrategy` is `none`, so a failed tile stays failed while
    its layer lives.
- **Decision**:
  - **One provider**: a single `NetworkTileProvider` instance, registered in `AppBindingsServices`,
    so every map shares its HTTP client and headers.
  - **Failed tiles**: `evictErrorTileStrategy: notVisible`, so a failed tile is retried
    when its view comes back (FR-026).
  - **Measurement**: the browser probe counts the tile responses not served from cache. These are
    the `Network.responseReceived` events of tile URLs without `fromDiskCache` / `fromMemoryCache`,
    plus the decodes. It checks:
    - pan away and back;
    - zoom out and in;
    - a screen change and back;
    - the preview.
- **Rationale**: no new package. The browser cache and `ImageCache` give the session behaviour of
  FR-025 once the provider is shared and the layer is kept (005 FR-023).

## R10. Fonts and first frame

- **Facts**:
  - `main.dart` already awaits `GoogleFonts.pendingFonts` for the 7 bundled weights before `runApp`.
  - The engine's fallback fonts are served from `web/fonts-fallback` (001 R18).
  - `index.html` paints the page background before the first frame.
- **Decision**: no change to the loading order.
  - **Check**: a probe records every request of the cold release start and the time to the first
    frame. The first frame is the first `flutter-view` paint with the final screen; the probe reads
    `performance.now()` after the dashboard's first frame callback.
  - **Font check**: a screenshot of the first frame is compared with the settled screen, outside the
    motion areas.
- **Build**: `flutter build web --release` with the defaults: CanvasKit, and icon tree-shaking on.
  `--no-tree-shake-icons` is not needed.

## R11. Behaviour checklist

- **Expected values** come from the original's code, run in the running original (R1) with the same
  demo data:
  - **A/1**: 8.3 km and 29 minutes, read on the dashboard, the card, the summary, the bottom bar and
    the preview;
  - **Export**: the bytes of the export download;
  - **Revision**: the PUT revision;
  - **409 text**: the server's `{error}` text from `route.ts`.
- **Automated tests**: phases 002–008 already cover the rules at controller level and most at screen
  level (`route_math_test`, `workspace_*_test`, `shell_feedback_test`, `cities_flow_test`,
  `route_edit_points_test`…).
  - A new `test/app/behaviour_parity_test.dart` drives each of the 10 items through the screens of
    the real app (`pumpShellAt`), so each item has one test named after it.
  - The checklist file links each item to that test and to the older ones.

## R12. README

- **Decision**: rewrite `README.md` in English for developers, with these sections:
  - what the app is;
  - run / check / build / host (static hosting with the `index.html` fallback);
  - data sources: the fake source (demo data, 300 ms latency, revision 0 until the first save) and
    the API source;
  - switching to the server:
    - the `lazyPut<NetworkRepository>` line in `app_bindings_services.dart`;
    - `--dart-define=API_BASE_URL=…`;
    - same-origin cookies, or CORS with credentials and CSRF;
    - the sign-in path;
  - the contract table: status → what the app shows;
  - verifying the switch;
  - the OSM tile policy;
  - the project layout.
- **Rationale**: FR-027. The existing README is short and English, and its audience is developers.

## R13. Implementation findings (parity loop)

The text-and-box comparison with the running original (`checklists/parity.md`) found these causes. Each one
is now handled at its source.

- **Chrome's line metrics**:
  - **Normal line**: `line-height:normal` rounds the font's ascent, descent and line gap separately: Alexandria
    968/251 per 1000; Arimo 1854/434/67 per 2048.
  - **Whole-pixel lines**: Flutter rounds every line to whole pixels, so fractional CSS lines (22.8, 20.9,
    16.2, 15.2) drift. Chrome also puts the floor of half the leading above the text, where Flutter splits it
    evenly. `AppCssLineLayout` keeps the CSS height and Chrome's text position.
  - **Inline boxes**: an inline element's vertical padding does not grow its line (the sample badge). An
    inline icon keeps the strut's descent below it (the side tip). A smaller inline text keeps its block's
    13px strut (`AppTextStyle.bodyStrut`).
- **CSS layout rules**:
  - margins collapse between blocks (the nav, the hint and the read points) but not against an inline-level
    button (the modals);
  - `align-items` defaults to `stretch` (the list count);
  - `border-box` sizing (the sidebar);
  - `flex-shrink:1` (`AppFlexShrinkRowLayout`).
- **Text drawing**:
  - **Arabic letter spacing**: Chrome applies `letter-spacing` to the spaces of Arabic text only
    (`arabicLetterSpacing`).
  - **Arimo widths**: with no letter spacing, Flutter rounds Arimo's glyph widths up at small sizes. A spacing
    of 0.001 px gives the exact widths.
  - **`<small>`**: without a size, it is `font-size:smaller` (÷1.2).
- **Map stacking**: `.pin {z-index:3}` draws the pins above every overlay, and `.map-error` comes after the
  tools in the DOM.
  - **Order**: the overlays are now map children in DOM order, with the pins last.
  - **Presses**: a press on a tool or the attribution is flagged so it is not a map press; the map's eager
    recognizer leaves it to the control.
- **Native controls**:
  - **Select**: Chrome's select has its own arrow (a 9×6 V with a 2.4px stroke, 3px inside the border at the
    end), a 4px inner start, the default cursor, and a ring on any focus (measured with `:focus-visible`).
  - **Buttons**: Chrome shows no ring on a button focused by code after a click.
- **Tile errors**: `EvictErrorTileStrategy.notVisible` (not `notVisibleRespectMargin`, which keeps a failed
  tile while it stays inside the margin).


## R14. Screen changes (performance)

- **Finding**: rebuilding a whole screen on each visit cost frames of 50–67 ms (the routes screen, the cities
  table). The original re-renders its DOM in about 17 ms after its first visit.
  - **Profile**: a CPU profile of a profile build shows no single hotspot: it is building, laying out text
    and drawing the whole screen.
- **Decision**: `AppFadeThroughStack` keeps the screens already shown alive, offstage, with their tickers off,
  out of the focus order and pointer-ignored. Going back costs no build.
  - **The route maps**: the original's single shared map is emulated. A map coming back on screen takes
    the view kept by the other route screen, or the city at zoom 14 when it comes from another screen
    (`AppMapLayout.cameraOnShow`).
  - **Entrance animations** (dashboard counts, list staggers) now run on a screen's first visit only. The
    original has none.
- **Result**:
  - **Revisits**: no frame over 17 ms, like the original.
  - **First visit to the routes screen**: one build of the map and lists, with frames up to about 280 ms.
    The original's first visit has frames up to 133 ms.
  - **Pre-building the screens at start-up**: rejected. It would build both maps and fetch their tiles for
    screens the admin may never open.

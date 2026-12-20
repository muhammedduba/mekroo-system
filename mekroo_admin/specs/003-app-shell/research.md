# Research: App Shell

Every decision below resolves an open point of the plan's Technical Context. Sources:
- `reference/web/app/page.tsx` (`Home()` frame);
- `reference/web/app/globals.css`;
- the auto_route 11.2 sources in the pub cache;
- the existing 001/002 code.

## R1. Screens as tab routes under one shell route

- **Decision**: one parent route `ShellRoute` (path `/`) whose page is the shell. It has five
  children:

  | Child route | Path | Address |
  |---|---|---|
  | `DashboardRoute` | `''` | `/` |
  | `RoutesRoute` | `routes` | `/routes` |
  | `RouteEditRoute` | `routes/edit` | `/routes/edit` |
  | `CitiesRoute` | `cities` | `/cities` |
  | `SettingsRoute` | `settings` | `/settings` |

  The shell renders them with `AutoTabsRouter.builder`, in the order of `WorkspaceTabEnum`.
  `RedirectRoute('*' → '/')` stays.
- **Rationale**:
  - **Browser history**: switching tabs makes auto_route report the new URL with
    `RouteInformationReportingType.none`. Since the URL differs, `replace` is false and the
    browser gets a new history entry. Browser back and forward give auto_route a new route
    path, and it activates the matching tab (verified in
    `auto_route_information_provider.dart:43-59`).
  - **No layout constraints**: the builder variant hands over the child widgets and lets the
    shell place only the active one. That child has no `Navigator`/`Overlay`, so it can sit in
    the shell's single scroll view (R3), and inactive screens are not mounted. This matches the
    original, where `{tab === … && …}` unmounts the other screens.
- **Alternatives considered**:
  - **Nested stack `AutoRouter` with `CustomRoute` transitions**: its `Navigator` needs bounded
    height, so the header and heading could not scroll with the body. Its stack also keeps
    hidden screens alive.
  - **`AutoTabsRouter` default (an IndexedStack)**: keeps every visited screen mounted, so two
    maps would stay alive in phases 006/007.
  - **One flat route per screen, each rebuilding the shell**: the sidebar and header would
    take part in every transition.

## R2. Keeping the workspace tab and the router in sync

- **Decision**: `ShellController` keeps them in sync in both directions. Its state records
  the tab the router currently shows (`routedTab`), and each direction acts only when the two
  differ, so the sync never loops.

  **Router → workspace**: an `AutoRouterObserver` (`ShellTabsObserver`) is passed to
  `AutoTabsRouter.navigatorObservers`.
  1. `didInitTabRoute` and `didChangeTabRoute` dispatch `ShellEvent.routeChanged(tab)`.
  2. The handler stores `routedTab`, then dispatches `WorkspaceEvent.tabSelected(tab)`.

  This has the same effect as the original sidebar `T(id)`: add mode, selection and data are
  untouched (FR-021).

  **Workspace → router**: an `ever` worker on the workspace state. When `state.tab !=
  routedTab`, it calls `_router.navigatePath(tab.path)` on the root `AppPages` router.

  This covers the sidebar and every in-screen action of later phases: `editOpened`,
  `backToRoutes`, `routeCreated` and `cityRoutesViewed` all change the workspace tab.
- **Rationale**:
  - The workspace (002) is already the single source of truth for `tab`, and its tests cover
    every transition. The shell only mirrors it into the URL.
  - Mekroo controllers already receive the router in their constructor
    (`HomeController(this._router)`).
- **Alternatives considered**:
  - **The router as the source of truth, with screens reading the route**: this duplicates
    `tab` and breaks the 002 events that set it.
  - **Each screen page dispatching its tab in `initState`**: this spreads sync logic across five
    features.

## R3. One scroll view for the main area; fixed sidebar

- **Decision**: the page body is a `Stack`:
  - **Main area**: a vertical scroll view placed with an animated right padding equal to the
    sidebar width. It contains, in order: the header, then the content block (max width 1900,
    centered, padded) with the heading, the banners, the active screen body and the footer.
  - **Sidebar**: positioned on the right edge with an animated width.

  The controller owns the main `ScrollController`, which the brand uses to scroll back to the
  top (spec edge case, the original `href="#"`).
- **Rationale**: in the CSS, `.sidebar` is `position:fixed` and `main` is in the normal
  document flow, so the header scrolls with the page (FR-001).
- **Alternatives considered**: a `Row` with a fixed sidebar and an expanded main. The `Stack`
  is chosen because, at ≤650, the sidebar must animate out without reflowing the main area
  mid-frame. Both the padding and the width animate with the same duration and curve.

## R4. Sidebar responsiveness and animation

- **Decision**:
  - **Width**: taken from the viewport band (`context.screen`): 224 / 185 / 74 / 0 px.
  - **Animation**: an `AnimatedContainer` drives the width and padding, and an
    `AnimatedPadding` drives the main offset. Both use `AppConstants.sidebarDuration` (250 ms,
    `easeOutCubic`) through `context.motion`, so reduced motion makes them instant.
  - **Text that disappears at ≤1000**: brand text, workspace card, nav label, side tip, profile
    and nav dots use `AppSizeFade` (001). The nav labels collapse to nothing, like
    `font-size:0`.
  - **Overflow**: the content is clipped to the animated width during the transition.
  - **Short windows**: `LayoutBuilder` + `SingleChildScrollView` +
    `ConstrainedBox(minHeight: viewport)` + `IntrinsicHeight`. The side tip keeps
    `margin-top:auto` behavior (a `Spacer`) and the sidebar scrolls when too short
    (deviation D3).
- **Rationale**: the widths and paddings come exactly from the `.sidebar` rules at the base,
  ≤1200 and ≤1000 widths, and from `display:none` at ≤650.

## R5. Fade-through between screens

- **Decision**: a new shared animation `AppFadeThrough` (`configs/animations`), an
  `AnimatedSwitcher` keyed by the tab.
  - **Outgoing child**: fades out over the first 35% of `AppConstants.screenTransitionDuration`
    (300 ms).
  - **Incoming child**: fades in over the remaining 65%, rising from a 0.98 scale. The scale is
    dropped with reduced motion.
  - **Layout**: a top-aligned `Stack`.

  The page heading and the screen body each use it with the same key and duration, so they
  move as one, while the banners between them stay still (FR-022).
- **Rationale**: this is the Material "fade through" pattern, built with the SDK only (the
  `animations` package is not in the stack). The incoming and outgoing children are told apart
  by comparing the child key with the current key.

## R6. Leave warning, external links and sign-in

- **Decision**: a new `AppBrowserService` in `core/services/browser/`. It follows the 002
  download service shape: an abstract class, a conditional import, a web implementation and
  a VM stub.
  - **`leaveWarning` setter**: when true, it adds a `beforeunload` listener that calls
    `preventDefault()` and sets `returnValue = ''`, like the original `useEffect`. When false,
    it removes the listener.
  - **`openInNewTab(url)`**: `window.open(url, '_blank', 'noopener')`, used for the Figma
    link (`target="_blank"`).
  - **`openInWindow(path)`**: `window.top.location.assign(path)`, used for the sign-in link
    (`target="_top"`). A dirty workspace therefore gets the native leave confirmation first.

  `ShellController` drives `leaveWarning` from an `ever` worker on `workspace.state.dirty`.
- **Rationale**: this keeps `package:web` out of controllers and tests, as in 002. The same
  service gives the tests a fake.
- **Alternatives considered**:
  - **url_launcher's `Link`**: not in the stack. It would only add right-click "open in new
    tab", and that polish is deferred to phase 009.

## R7. Error and sample banners

- **Decision**: one `ShellBannersView` showing two `AppSizeFade` blocks (001, height and
  opacity, 250 ms).
  - **Error** (`state.error.isNotEmpty`): `Semantics(role: SemanticsRole.alert)`. Flutter
    forbids also marking an alert as a live region, and the alert role is announced on its own. It wraps the text, and while `!state.loaded` it adds the underlined "تسجيل الدخول"
    link with a 20 px start margin (`.error a { margin-right:20px }`).
  - **Sample** (`state.revision == 0`): the badge and the text, in a `Text.rich` so they wrap
    together like the inline span.
- **Rationale**: `SemanticsRole.alert` is available in Flutter 3.47 and matches
  `role="alert"`.

## R8. Save-state pill and actions

- **Decision**:
  - **Pill**: the text and dot come from a `SaveStateEnum` derived by a workspace state
    getter (`saveState`): `unsaved` if dirty, else `saved` if the revision is not 0, else
    `initial`. The dot color animates (`AnimatedContainer`, 200 ms), and the text uses an
    `AnimatedSwitcher` fade.
  - **Actions**: `AppButtonLayout` (001). Export uses the default variant. Save uses the
    primary variant, `onPressed: null` when `!canSave`, and the label is `saving` while
    saving.
  - **Dispatch**: the views send `ShellEvent.exportPressed` and `ShellEvent.savePressed`. The
    controller forwards them to `WorkspaceEvent.exportRequested` and
    `WorkspaceEvent.saveRequested`, so the shell views only talk to their own controller.
- **Rationale**:
  - `canSave` already exists in the 002 state (`loaded && !saving`).
  - The pill rule is the original ternary.
  - Deriving it in the state keeps it unit-testable.

## R9. Keyboard order and semantics

- **Decision**:
  - **Focus groups**: the sidebar and the main area are each wrapped in a
    `FocusTraversalGroup`. Under RTL reading order, the sidebar group (top-right) comes
    first, then the main group, matching the DOM order `aside` → `main` (FR-024). Inside each
    group, the default reading order follows the visual order.
  - **Icons-only nav** (74 px): each nav item keeps `Semantics(label: name, button: true,
    selected: active)`, so the item stays labelled (FR-025).
- **Rationale**: without groups, reading order would interleave the sidebar and header items
  that share the same vertical band.

## R10. Scroll position when changing screens

- **Decision**: the main scroll offset is kept, and clamped to the new content height.
- **Rationale**: in the original the screens are one React page, so the window scroll stays
  where it was. A scroll-to-top would be a behavior change the spec does not ask for.

## R11. Placeholder screen pages

- **Decision**: the five child pages are created in their final feature folders, each as an
  `@RoutePage()` `StatelessWidget` that returns an empty box with a `// Phase 00N` comment:

  | Page | Folder |
  |---|---|
  | `DashboardPage` | `features/dashboard` |
  | `RoutesPage` | `features/routes/list` |
  | `RouteEditPage` | `features/routes/edit` |
  | `CitiesPage` | `features/cities` |
  | `SettingsPage` | `features/settings` |

  Phases 004–008 turn them into `GetView` + `AutoRouteWrapper` pages with their own
  controllers.
- **Rationale**: the routes and URLs are final now, and the later phases only replace the
  page bodies. Empty controllers would be boilerplate with no state.
- **Removed**: the 001 placeholder `features/home` (controller, event, state, page), its
  binding and its tests. The shell and the dashboard replace it.

## R12. Toast

- **Decision**: no change. The 001 `showToast` (BotToast, `crossPage`, bottom center 30 px,
  250 ms fade/slide) is driven by the workspace `_toast` (002, 4 s). BotToast's overlay sits
  above the router's navigator, so the toast is above dialogs (FR-019). This phase adds a
  widget test on the real shell.

## R13. Unknown start addresses (found during implementation)

- **Problem**: in the browser, opening an unknown address such as `/abc` resolved to the dashboard
  at `/`, but it added a second history entry. Back then returned to `/abc`, which redirected
  again. auto_route marks the first report of a redirected deep link for replacement, but with
  the nested shell routes its rebuilt URL state drops that mark.
- **Decision**:
  1. `main()` normalizes the address before the router reads it, through
     `AppBrowserService.address` / `replaceAddress`.
  2. `WorkspaceTabEnum.knownPathOf` maps the address: a known screen address stays, a trailing
     slash is removed, and anything else becomes `/`.

  The `RedirectRoute('*')` stays for in-app navigations. The app also passes auto_route's own
  route information provider (`routeInfoProvider()`), so auto_route's replace requests reach
  the browser.
- **Verified**: in headless Chrome, every opened address (`/settings`, `/abc`, `/x/y`,
  `/cities/`…) adds exactly one history entry.
- **Alternatives considered**: a custom route information provider that replaced the first
  report. Under `flutter test` the router reports `/` and then `/settings` at startup, so a
  "first report" rule is not reliable.

## R14. Shared pieces added during implementation

- **`AppCssLinearGradient` / `AppGradients`** (`configs/theme/app_gradients.dart`): an exact port
  of CSS `linear-gradient(<angle>deg)`. The gradient line length depends on the box size, as in
  the browser. Used by `.brand-icon` (150°) and `.side-tip` (140°), and later by `.bar-fill`.
- **`AppAvatarLayout`** (`configs/layouts`): the `.avatar` circle shared by the header and the
  sidebar profile.
- **`AppAnimatedSizeFade`** (`configs/animations`): `AppSizeFade` driven by a `visible` flag.
  Hidden content also leaves the focus order and the accessibility tree, like `display:none`.
- **`AppConstants.space`**: the space between inline texts.
- **`AppDimensions.width0`**: the hidden sidebar.

## R15. Layout facts confirmed by tests

- **Full-size stack**: the page `Stack` uses `StackFit.expand`. A `SingleChildScrollView` sizes
  itself to its content, so without it the sidebar would only be as tall as the content and
  would not receive pointer events below it.
- **Blocks keep their width**: switchers (`AppFadeThrough`, banners) use
  `StackFit.passthrough`, and banners use `width: double.infinity`, because CSS `div`s are
  blocks.
- **Explicit keyboard order**: the sidebar group is explicitly first
  (`OrderedTraversalPolicy`, sidebar = 1, main = 2). The main group spans the full width, so
  reading order alone put it first.

## R16. 001 fix: disabled pressables

`AppPressableLayout` used to call `onHover(false)` from `didUpdateWidget` when a control became
disabled. Its parent `AppButtonLayout` then called `setState` during its own build, which
failed the framework's `!_dirty` assertion. The save button hits this when a save starts. The
reset now happens after the frame, and only if the control was hovered.

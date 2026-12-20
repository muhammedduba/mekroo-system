# Research: Foundation

All Technical Context items are resolved. Each entry gives the decision, why it was chosen,
and what else was considered.

## R1. Project location and creation

- **Decision**: Run `flutter create --platforms web --project-name mekroo_admin --org com.mekroo .`
  at the repository root.
  - Keep the existing `.gitignore` and merge in the Flutter entries.
  - Remove the generated counter app.
  - Delete the default `test/widget_test.dart`; `app_boot_test.dart` replaces it.
- **Rationale**: `CLAUDE.md` and `PHASES.md` describe the repository itself as the app.
  Spec Kit scripts expect `specs/` beside the code.
- **Alternatives**: an `app/` sub-folder, rejected because it splits Spec Kit context from the
  code and doubles the paths in every phase.

## R2. Fonts (clarified: bundled)

- **Decision**:
  - Ship static TTFs in `assets/google_fonts/`:
    - Alexandria Light, Regular, Medium, SemiBold and Bold (weights 300–700);
    - Arimo Regular and Bold.
  - Get the files from the Google Fonts CSS2 API with a TTF-yielding user agent.
  - Set `GoogleFonts.config.allowRuntimeFetching = false`.
  - Keep Mekroo's `GoogleFonts.alexandria(...)` call style in `AppTextStyle`.
  - Call `await GoogleFonts.pendingFonts([...])` in `main()` before `runApp` so the first
    frame already uses Alexandria.
  - Ship the SIL OFL 1.1 license files of Alexandria and Arimo beside the fonts.
- **Rationale**: this follows the clarification: no fallback flash, offline-safe, stable
  tests. google_fonts picks up bundled assets automatically when the file names follow
  `Family-Weight.ttf`.
- **Arial**: CanvasKit/Skwasm draw only fonts registered with the engine, so
  `fontFamily: 'Arial'` would silently fall back. Arimo is metric-compatible with Arial
  (same advance widths), so codes, the eyebrow and pin numbers keep the original widths.
  CSS `600` on Arial renders as the bold face, so 400 and 700 are enough. Flutter picks 700
  for w600 when only 400 and 700 exist.
- **Alternatives**:
  - Runtime fetch: rejected by the clarification.
  - The variable `Alexandria[wght].ttf` with `FontVariation`: rejected because every style
    would need explicit variations, and google_fonts asset matching expects static files.
  - Liberation Sans: rejected because Arimo is the same design, and Arimo is on Google Fonts,
    so `GoogleFonts.arimo` works.

## R3. Locale, direction and text scale

- **Decision**:
  - Use `GetMaterialApp.router` with `translations: AppTranslations()` (arSA only),
    `locale` and `fallbackLocale` set to `Locale('ar', 'SA')`, `supportedLocales` = that
    locale, and `GlobalMaterialLocalizations.delegates`. Arabic Material localizations give
    `TextDirection.rtl`.
  - In the `builder`, wrap the child in BotToast's builder and a `MediaQuery` with
    `TextScaler.linear(1.0)`, exactly as Mekroo does.
  - Drop `AppPreferenceStorage` and the language switch: there is only one locale and the
    original stores no preferences.
- **Rationale**: this mirrors Mekroo's `app.dart` minus ScreenUtil. Locking the text scale
  keeps CSS px equal to logical px.
- **Alternatives**: a `Directionality` widget only, without Material localizations. Rejected
  because Material widgets (tooltips, text selection) would stay English.

## R4. Browser document: title, description, lang and background

- **Decision**: In `web/index.html`:
  - set `<html lang="ar" dir="rtl">`;
  - set `<title>مكروو | إدارة المسارات</title>` and the original meta description;
  - set `body { background:#f7f9fa }` so the page is not white before Flutter's first frame.

  `GetMaterialApp.router(title: AppStrings.metaTitle.tr)` keeps the tab title in sync.
- **Rationale**: these are the same values as the original `layout.tsx` metadata, and they
  avoid a white flash on load.

## R5. URL strategy and router skeleton

- **Decision**:
  - Call `usePathUrlStrategy()` (`flutter_web_plugins`) in `main()`.
  - `AppPages extends RootStackRouter` with `@AutoRouterConfig(replaceInRouteName: 'Page|Screen,Route')`
    as in Mekroo.
  - Routes:
    - `AutoRoute(page: HomeRoute.page, path: AppRoutes.home /* '/' */, initial: true)`;
    - `RedirectRoute(path: '*', redirectTo: AppRoutes.home)`.
  - `AppRoutes` is a `part` file with path constants, as in Mekroo.
- **Rationale**: path URLs (`/routes/edit`, not `/#/routes/edit`) are what a web-native admin
  looks like (Constitution V). The dev server and most static hosts support the
  index.html fallback; this is noted in the quickstart. The `*` redirect satisfies the
  unknown-URL scenario.
- **Alternatives**: hash URLs. They need no server rewrite, but they look non-native and are
  harder to change later.

## R6. Breakpoints

- **Decision**:
  - `AppBreakpoints` holds the constants `wide = 1550`, `laptop = 1200`, `tablet = 1000`
    and `mobile = 650`.
  - `AppScreenEnum { mobile, tablet, laptop, desktop, wide }` comes from
    `AppBreakpoints.of(width)`.
  - Cascading predicates mirror the media queries exactly: `isWide(w) => w >= 1550`,
    `isLaptopDown(w) => w <= 1200`, `isTabletDown(w) => w <= 1000`,
    `isMobile(w) => w <= 650`.
  - A `BuildContext` extension reads `MediaQuery.sizeOf(context).width`.
- **Rationale**: CSS media queries test the viewport width, not the container width. Using
  `MediaQuery` reproduces them exactly. `LayoutBuilder` is still used, as the tech note says,
  for container-relative layout such as grid columns inside a pane.
- **Alternatives**: `LayoutBuilder` only. Rejected because a pane's width differs from the
  viewport, which would shift the breakpoints.

## R7. Colors

- **Decision**:
  - `AppColors` holds one `static const Color` per distinct CSS hex value. 3- and 4-digit
    forms are expanded: `#0002` → `0x22000000`, `#fff` → `0xFFFFFFFF`.
  - Names follow the role, for example `sidebarBorder`, `buttonPrimary`,
    `buttonPrimaryHover`, `toastBackground`, `overlayScrim`.
  - When the same hex serves several roles, the first role owns the constant and the others
    reference it, so each value still exists exactly once.
  - Each constant has a `// .selector property` comment.
  - `AppColorExtension` on `Color` provides `tint15` and `tint16` for the original
    `color + '15'` and `color + '16'`, which set alpha `0x15` and `0x16`.
  - The catalogue test parses `globals.css` and `app_colors.dart` as text and compares the
    two normalized hex sets.
- **Rationale**: this makes SC-002 automatically verifiable without a runtime registry that
  exists only for tests.

## R8. Text styles

- **Decision** (revised during convergence, T066):
  - `AppTextStyle` keeps Mekroo's shape: static members plus a `BuildContext` extension.
  - The Alexandria styles are per-weight functions that take a size from `AppDimensions`:
    `light(size)`, `regular(size)`, `medium(size)`, `semiBold(size)`, `bold(size)`.
    Example: `AppTextStyle.medium(AppDimensions.fontSize11)`.
  - The element defaults are named: `body` (13 / #17332b), `h1(isMobile)` (27 → 22,
    600, −1px), `h2` (19 bold), `paragraph(size)` (#84918b, height 1.9), `label`
    (11 / #687970) and `field` (#213d33).
  - The Arial rules are named and use Arimo: `eyebrow10`, `code600_10` (bold face, like
    Arial 600), `code10`, `index11`, `pin600_10`, `attribution9`, `phoneCode14`.
  - Call sites set other colors and line heights with `copyWith`, taking the values from the
    catalogues.
- **Rationale**: the CSS uses about 18 sizes across 4 weights. One named getter per pair
  (`regular13`, `medium11`…) would add ~60 members, most of them used once. Functions
  keyed by an `AppDimensions` size keep every value traceable to the dimension catalogue
  with no raw literal in widgets. Only the rules with their own identity (element defaults,
  Arial rules) get names.
- **Alternatives**: one named getter per size and weight pair. This was the original R8
  wording; it was rejected for the reason above.

## R9. Dimensions and constants

- **Decision**:
  - `AppDimensions` is grouped with Mekroo-style `///region` comments: fonts, padding or
    margin, gaps, radius, borders, icon size, widths, heights, letter spacing and line
    height.
  - Values are named by their number (`paddingOrMargin14`, `radius8`), as in Mekroo. Each
    value is listed once even if several rules use it.
  - `AppConstants` holds:
    - durations, as Mekroo's `durationNNN` ints;
    - motion: `pressDuration = 120`, `hoverDuration = 150`, `toastDuration = 4000`,
      `toastAnimationDuration = 250`, `dialogDuration = 200`, `listStaggerDelay = 40`,
      `listStaggerMaxItems = 8`;
    - opacities, including `opacityDisabled = 0.4`;
    - data limits and defaults (FR-008), with names such as `maxCities`, `speedMin`,
      `speedMax`, `latMin` and `defaultRouteColor`.
- **Rationale**: this mirrors Mekroo. The limits must live in one place so phases 002 and 007
  share them.

## R10. Shared controls

| Control | Decision |
|---|---|
| Pressable (`AppPressableLayout`) | Copied from Mekroo's `app_pressable_scale_layout.dart`. Adds a `MouseRegion` (pointer cursor, hover callback), a `Focus` / keyboard activation (Enter / Space) and a reduced-motion check. Scale feedback runs only when motion is allowed. |
| Focus ring (`AppFocusRingLayout`) | Draws a 2px #34a853 outline when the child has focus and `FocusManager.highlightMode == traditional`, i.e. keyboard focus. This matches the browsers' `:focus-visible` default for buttons. Inputs show it on any focus, as browsers do for text inputs. |
| Button (`AppButtonLayout`) | `variant` (default / primary) + `isSmall` + optional `icon` + `label` + `onPressed` (null disables it). Built on the pressable with an `AnimatedContainer` for the hover color. Reads `context.isLaptopDown` for the ≤1200 padding and font. `MouseRegion.cursor` is `forbidden` when disabled (the web shows "not-allowed"). |
| Labelled input (`AppTextFieldLayout`) | Mekroo's name. A `Column(label, 7px gap, TextField)`. Supports `dense` (details pane), `textDirection` (LTR codes), `maxLength` (no counter shown), `autofocus` and `placeholder`. Outline border, with focus shown as the #34a853 ring. |
| Select (`AppSelectLayout<T>`) | `DropdownButton<T>` in a decorated box with the input style and the focus ring. Variants: `bordered` (default) and `bare` (toolbar city select: transparent, w600, 90px). Has a semantics label. |
| Number field (`AppNumberFieldLayout`) | The binding rule, including when the displayed text is rewritten, is spec FR-016. This row only describes the means. A `TextField` with a numeric keyboard and a formatter allowing `[-0-9.eE+]`. On each change it parses with `AppNumberParser.jsNumber(text)`, which ports JS `Number()`: trimmed empty → 0, invalid → NaN. If the result is NaN, the field keeps its last committed value: the original's `Math.max(min, Math.min(max, NaN))` is NaN, and a browser number input never yields invalid text, so NaN cannot reach the data. Otherwise it commits the clamp. Arrow Up / Down add or subtract `step`. The text controller is re-synced from the value only when the field is not focused or the parsed text differs from the value, so "36." is not overwritten while typing. |
| Icon button (`AppIconButtonLayout`) | 5px padding, transparent, #8f9c94, `isDanger` turns it #c25555 on hover. Has a `tooltip` (title) and a semantics label. |
| Panel (`AppPanelLayout`) | The `.panel` box, with the ≤650 padding. |
| Live dot (`AppLiveDotLayout`) | A 6px circle with an optional `color` (default #39aa65; `.save-state.unsaved i` uses #d99936 in phase 003). |

## R11. Motion and reduced motion

- **Decision**:
  - `context.reduceMotion` reads `MediaQuery.disableAnimationsOf(context)`. The Flutter web
    engine maps it from `prefers-reduced-motion`.
  - `AppFadeSlideIn` and `AppSizeFade` are copied from Mekroo. `AppFadeSlideIn` skips the
    slide and uses `Duration.zero` when motion is reduced.
  - Every `Animated*` duration comes from `AppConstants`.

## R12. Toasts

- **Decision**:
  - `messages_toasts.dart` keeps Mekroo's function style: `showToast(text)` and
    `showSuccessToast(text)`.
  - It is implemented with `BotToast.showCustomText`:
    - `onlyOne: true` and `duration: 4000ms`;
    - `align: Alignment.bottomCenter` with a 30px bottom margin;
    - the toast box uses `.toast` tokens with an 18px Lucide `check` icon;
    - `wrapToastAnimation` is a fade + 12px slide-up using `toastAnimationDuration`, or a
      plain fade when motion is reduced.
  - The original has a single toast style, so error and warning variants are not needed.
    Errors go to the error banner in phase 003.
- **Rationale**: this reproduces "setting the toast replaces it and restarts 4 s"
  (`onlyOne`).

## R13. Confirmation dialog (clarified: in-app)

- **Decision**:
  - `show_alert_dialog.dart` keeps Mekroo's `showAlertDialog` name and parameters (title,
    content, action texts) and returns `Future<bool>`.
  - It is built on `showGeneralDialog`:
    - `barrierColor` is `AppColors.overlayScrim` (#15291f88), with a
      `BackdropFilter(blur 4)`;
    - the body is the `.modal` box (white, 18px radius, 30px padding, 440px wide,
      0 20px 80px #0002);
    - it shows the question text, a primary confirm button and a default cancel button;
    - the transition is a fade + scale from 0.96 over `dialogDuration`.
  - Esc and the barrier tap return false, and confirm returns true.
  - The new texts are keys: `confirmYes` "حذف" and `confirmCancel` "إلغاء". These are the
    only texts not present in the original, which used the browser's buttons.

    This addition is a consequence of the recorded deviation and is listed in the text
    catalogue contract.

## R14. HTTP layer

- **Decision**: `ApiProvider` keeps Mekroo's shape:
  - static `get`, `post`, `put` and `delete` with `onSuccess` / `onError` callbacks;
  - a static Dio instance;
  - `_ApiDebugInterceptor` + `NetworkLogger`, active in debug only;
  - `StatusCodeEnum`.

  The changes are:
  - **Removed**: `dart:io` (`File` download), `AuthInterceptor` and token headers. The
    original uses same-origin cookies, and sign-in is out of scope.
  - **`onError`**: receives a typed `Failure` instead of the `"code|message"` string.
  - **Base URL**: `AppUrls.baseUrl` is
    `String.fromEnvironment('API_BASE_URL', defaultValue: '')`. When empty, it resolves to
    `Uri.base.origin`, so the default is same-origin, like the original.
  - **Status mapping**: the error message is read from `{error}` (the original server shape),
    then `{message}`, then the Arabic fallback per status:

    | Status / error | Failure |
    |---|---|
    | 400 | `BadRequestFailure` |
    | 401 | `UnauthorizedFailure` |
    | 403 | `ForbiddenFailure` |
    | 404 | `NotFoundFailure` |
    | 409 | `ConflictFailure` |
    | 5xx | `ServerFailure` |
    | Dio `connectionTimeout`, `receiveTimeout`, `sendTimeout` | `TimeoutFailure` |
    | Dio `connectionError` | `NoInternetConnectionFailure` |
    | anything else | `UnknownFailure` |

  - **`AppExceptionHandler`**: maps `DioException` and `FormatException` instead of
    `SocketException`.
- **Rationale**: this is web-safe. Dio picks its browser adapter through conditional imports.
  Typed failures let phase 002 show the server's Arabic 409 message as-is.
- **Testing**: Dio accepts a custom `HttpClientAdapter`. Tests inject a fake adapter through
  `ApiProvider.debugAdapter` (annotated `@visibleForTesting`) to return canned status codes
  and bodies.

## R15. Text catalogue

- **Decision**:
  - `AppStrings` holds `static const String` keys grouped in `//region` blocks: General / Meta,
    Sidebar, Header, Page headings, Banners, Dashboard, Charts, Routes, Map, Route editor,
    Modals, Phone preview, Cities, Settings, Footer, Toasts & confirmations, Errors, Dialog.
  - `ar_sa_translations.dart` maps the same regions.
  - Dynamic strings use GetX `trParams` with `@name` placeholders, for example
    `'@count مسارات'`. The output must equal the original template literal exactly.
  - Catalogue tests:
    1. Extract every Arabic run from `page.tsx` and `layout.tsx` (regex over the Arabic block
       plus punctuation) and assert that each run appears inside some arSA value.
    2. Assert that the key set equals the arSA map key set.
    3. Assert `trParams` outputs for every dynamic key against the original template literal.

## R16. Placeholder feature and page pattern

- **Decision**:
  - `features/home/design/` contains:
    - `HomeController` (regions, `on({required HomeEvent event})`);
    - `HomeEvent` (`HomeEvent.started()`);
    - `HomeState` (Equatable, `status: StateAppEnum`, `defaultObj`, `copyWith`);
    - `HomePage` (`@RoutePage`, `GetView<HomeController>`, `AutoRouteWrapper` with
      `AppControllerScopeLayout`).
  - The page body is an empty `Scaffold` with `backgroundColor: AppColors.background`.
  - The controller is registered lazily with `fenix` in `AppBindingsServices`.
- **Rationale**: this gives later phases a runnable template of the full pattern. Phase 003
  replaces `home` with the dashboard and shell routes.

## R17. Package versions

- **Decision**:
  - Pin the latest versions compatible with Dart 3.13.3, matching Mekroo where it uses the
    same package: get ^4.7.3, auto_route ^11.1.0, auto_route_generator ^10.6.0,
    build_runner ^2.16.1, equatable ^2.1.0, dartz ^0.10.1, dio ^5.11.1, logger ^2.8.0,
    flutter_animate ^4.5.2, google_fonts ^8.2.1, bot_toast ^4.1.3, uuid ^4.6.0,
    intl ^0.20.3, web ^1.1.1, flutter_map ^8.3.2, latlong2 ^0.10.1, flutter_lints ^6.0.0.
  - `lucide_icons_flutter` takes the latest version resolved by `flutter pub add`.
  - Lock with `pubspec.lock`, committed.
- **Rationale**: these versions are already in the local pub cache and known to work with
  this SDK in Mekroo.

## R18. No third-party requests at runtime (found during validation)

- **Finding**: the first release build loaded CanvasKit from `www.gstatic.com` and the engine's
  default Roboto from `fonts.gstatic.com`. The second request contradicts the clarified
  "no runtime font fetch" decision, and the first one slowed the first frame to about 7.6 s.
- **Decision**: a custom `web/flutter_bootstrap.js` sets:
  - `canvasKitBaseUrl: "canvaskit/"`, which uses the CanvasKit files Flutter already copies
    into `build/web/canvaskit/`;
  - `fontFallbackBaseUrl: "fonts-fallback/"`, served from
    `web/fonts-fallback/roboto/v32/…woff2`, with its OFL license next to it.
- **Result**: there are 0 external requests and the view is ready in about 0.84 s on
  localhost.
- **Maintenance**: after a Flutter upgrade, if the engine asks for a new Roboto version path,
  copy the new file into `web/fonts-fallback/`. Without it the app still renders, because
  every style uses Alexandria or Arimo.

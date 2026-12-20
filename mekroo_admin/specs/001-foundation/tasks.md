---

description: "Task list for 001-foundation"
---

# Tasks: Foundation

**Input**: Design documents from `specs/001-foundation/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: Requested. Constitution VII and spec SC-002..SC-007 require unit and widget tests,
so every story includes its test tasks.

**Organization**: tasks are grouped by user story. US1, US2 and US3 are all P1. They run in
the order US2 (tokens) → US3 (strings) → US1 (boot), because the boot shell consumes the
background color and the title key.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1..US6 from spec.md
- Paths are relative to the repository root (single Flutter project, see plan.md).

**Style contract for every Dart file**:

- Mirror the matching `reference/mekroo/lib` file: imports as `package:mekroo_admin/...`,
  `///region` / `//region` blocks, short `///` docs and `//` section comments.
- No raw literals in widgets.
- No `dart:io` in `lib/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create the Flutter web project and its tooling.

- [X] T001 Create the Flutter web app at the repo root with `flutter create --platforms web --project-name mekroo_admin --org com.mekroo .`
  - Delete the generated counter code in `lib/main.dart` and `test/widget_test.dart`.
  - Merge the Flutter ignores into the existing `.gitignore` without dropping its current
    entries (research R1).
- [X] T002 Write `pubspec.yaml`:
  - name `mekroo_admin`, `publish_to: 'none'`, sdk `^3.13.3`.
  - Dependencies: flutter_localizations, flutter_web_plugins, get ^4.7.3, auto_route ^11.1.0,
    equatable ^2.1.0, dartz ^0.10.1, dio ^5.11.1, logger ^2.8.0, flutter_animate ^4.5.2,
    google_fonts ^8.2.1, bot_toast ^4.1.3, uuid ^4.6.0, intl ^0.20.3, web ^1.1.1,
    flutter_map ^8.3.2, latlong2 ^0.10.1, and the latest lucide_icons_flutter.
  - Dev dependencies: flutter_test, flutter_lints ^6.0.0, build_runner ^2.16.1,
    auto_route_generator ^10.6.0.
  - Assets: `assets/google_fonts/`.
  - Section comments in Mekroo's pubspec style.
  - Then run `flutter pub get` (research R17).
- [X] T003 [P] Write `analysis_options.yaml` as in Mekroo (flutter_lints include). Exclude
  `reference/**`, `build/**` and `lib/**/*.gr.dart` from analysis.
- [X] T004 [P] Download the static TTFs into `assets/google_fonts/` and add their license
  files (research R2, spec Assumptions):
  - fonts: Alexandria-Light.ttf, Alexandria-Regular.ttf, Alexandria-Medium.ttf,
    Alexandria-SemiBold.ttf, Alexandria-Bold.ttf, Arimo-Regular.ttf and Arimo-Bold.ttf;
  - licenses: `OFL-Alexandria.txt` and `OFL-Arimo.txt`.
- [X] T005 [P] Edit `web/index.html` (research R4):
  - `<html lang="ar" dir="rtl">`;
  - `<title>مكروو | إدارة المسارات</title>`;
  - `<meta name="description" content="إدارة شبكة النقل والمدن والمسارات ونقاط الخريطة">`;
  - inline `body{margin:0;background:#f7f9fa}`.

  Also set `web/manifest.json` name/short_name to "مكروو", `background_color` and
  `theme_color` to `#f7f9fa`, and `lang` "ar".
- [X] T006 Create the empty Mekroo folder tree under `lib/app/`: `configs/{animations,constant,enums,extensions,i18n/translations,layouts,theme,utils/toasts}`,
  `core/{api,error,services}`, `features/home/design/{controller,page/views}` and `routes`.
  Mirror it under `test/app/` and add `test/helpers/` (plan Project Structure).

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Small shared pieces that every story imports.

**⚠️ CRITICAL**: no user story work starts until this phase is complete.

- [X] T007 [P] Copy `StateAppEnum` unchanged from `reference/mekroo/lib/app/configs/enums/state_app_enum.dart`
  into `lib/app/configs/enums/state_app_enum.dart`.
- [X] T008 [P] Create `lib/app/configs/constant/app_fonts.dart`:
  - `AppFonts.alexandria = 'Alexandria'` and `AppFonts.arimo = 'Arimo'`, with a comment
    "stands in for the CSS Arial (metric-compatible)";
  - `AppFontWeight` copied from Mekroo.
- [X] T009 [P] Create the test helpers:
  - `test/helpers/reference_reader.dart` reads `reference/web/app/globals.css`, `page.tsx`
    and `layout.tsx` with `dart:io`, relative to the repo root;
  - `test/helpers/pump_app.dart`: `pumpAtWidth(tester, width, child)` sets
    `tester.view.physicalSize`/`devicePixelRatio=1`, wraps in `GetMaterialApp` (ar_SA, RTL,
    `AppTranslations`) and resets the view on teardown.

**Checkpoint**: the folder tree, the dependencies and the test helpers exist.

---

## Phase 3: User Story 2 - Design system tokens (Priority: P1)

**Goal**: every visual value of `globals.css` is a named constant: colors, dimensions,
constants, text styles, shadows and breakpoints.

**Independent Test**: `flutter test test/app/configs/theme test/app/configs/constant` passes.
The color set equals the CSS hex set, and the breakpoints match the bands at every edge.

### Tests for User Story 2 ⚠️

- [X] T010 [P] [US2] Write `test/app/configs/theme/app_colors_test.dart`:
  - extract every hex from `globals.css` and the inline `#34a853`, `#32ade6` and `#e7ede9`
    from `page.tsx`;
  - normalize: lowercase, expand 3/4-digit forms, and turn `#rrggbbaa` into `0xAARRGGBB`;
  - parse every `Color(0x........)` in `lib/app/configs/theme/app_colors.dart` as text;
  - assert that the two sets are equal and that no value is declared twice;
  - assert that `tint15`/`tint16` keep the RGB and set alpha 0x15/0x16 (research R7,
    SC-002).
- [X] T011 [P] [US2] Write `test/app/configs/constant/app_breakpoints_test.dart`:
  - `AppBreakpoints.of(w)` for 320, 650, 651, 1000, 1001, 1200, 1201, 1549, 1550 and 2560
    gives mobile, mobile, tablet, tablet, laptop, laptop, desktop, desktop, wide and wide;
  - the cascading predicates `isWide` (≥1550), `isLaptopDown` (≤1200), `isTabletDown`
    (≤1000) and `isMobile` (≤650) are checked at every edge (SC-005).
- [X] T012 [P] [US2] Write `test/app/configs/theme/app_text_style_test.dart`:
  - the base style is Alexandria 13 with color #17332b;
  - h1 is 27/w600/−1 letter spacing, and 22 at ≤650 via the context helper;
  - `eyebrow10` is Arimo 10 with 2px letter spacing;
  - `code600_10` is Arimo w600 10;
  - `p` has color #84918b and height 1.9 (FR-009).

### Implementation for User Story 2

- [X] T013 [P] [US2] Create `lib/app/configs/theme/app_colors.dart`, `abstract class AppColors`
  (research R7, FR-006):
  - one `static const Color` per distinct normalized hex in `globals.css` (127) plus
    `defaultRoute`/brand `#34a853`, `demoRouteBlue` `#32ade6` and `donutTrack` `#e7ede9`;
  - semantic role names, grouped under `// Base`, `// Sidebar`, `// Header`, `// Buttons`,
    `// Fields`, `// Banners`, `// Stats`, `// Routes`, `// Map`, `// Details`,
    `// Charts`, `// Overlay & modal`, `// Phone`, `// Toast`;
  - a trailing `// .selector property` comment on each constant;
  - `transparent` and `white` aliases as in Mekroo.
- [X] T014 [P] [US2] Create `lib/app/configs/extensions/app_color_extension.dart` with
  `extension AppColorExtension on Color { Color get tint15; Color get tint16; }`, documented
  as the original `color + '15'`.
- [X] T015 [P] [US2] Create `lib/app/configs/constant/app_dimensions.dart` (FR-007,
  research R9):
  - `///region` groups: fonts, padding or margin, gap, radius, border, icon size, width,
    height, letter spacing and line height;
  - every px value of `globals.css`, plus the Lucide sizes 13–22 and 24 from `page.tsx`;
  - named by value as in Mekroo, e.g. `fontSize13`, `paddingOrMargin14`, `radius8`,
    `iconSize17`, `width224`.
- [X] T016 [P] [US2] Create `lib/app/configs/constant/app_constants.dart` (FR-008,
  data-model "Data limits and defaults"):
  - Mekroo-style `durationNNN` ints;
  - motion: `pressDuration` 120, `hoverDuration` 150, `toastDuration` 4000,
    `toastAnimationDuration` 250, `dialogDuration` 200, `reducedFadeDuration` 150,
    `listStaggerDelay` 40, `listStaggerMaxItems` 8;
  - scales: `pressScale` 0.97, `dialogStartScale` 0.96;
  - offsets: `toastSlideOffset` 12;
  - opacities, including `opacityDisabled` 0.4;
  - API timeouts as in Mekroo;
  - every limit and default exactly as listed in data-model.md: `maxCities` 200,
    `maxRoutes` 2000, `maxPoints` 1000, `speedMin` 1, `speedMax` 120, `stopMin` 0,
    `stopMax` 60, `stopStep` 0.5, `transferMin` 0, `transferMax` 60, `latMin` −85,
    `latMax` 85, `lngMin` −180, `lngMax` 180, `latLngStepPoint` 0.00001,
    `latLngStepCity` 0.0001, `mapZoomMin` 5, `mapZoomMax` 18, `mapZoomDefault` 14,
    `nameMaxLength` 100, `codeMaxLength` 20, `defaultRouteSpeed` 20, `defaultPointStop` 0.5,
    `defaultCityLat` 34.73, `defaultCityLng` 36.71, `earthRadiusKm` 6371;
  - `emptyText`.
- [X] T017 [P] [US2] Create `lib/app/configs/constant/app_breakpoints.dart` and
  `lib/app/configs/enums/app_screen_enum.dart` (research R6, FR-010):
  - constants 1550 / 1200 / 1000 / 650;
  - `AppScreenEnum { mobile, tablet, laptop, desktop, wide }`;
  - `static AppScreenEnum of(double width)`;
  - the cascading predicates;
  - `extension AppBreakpointsX on BuildContext`: `screen`, `isWide`, `isLaptopDown`,
    `isTabletDown`, `isMobile`, read via `MediaQuery.sizeOf`.
- [X] T018 [US2] Create `lib/app/configs/theme/app_text_style.dart` in Mekroo's shape
  (research R8, FR-009); it depends on T013, T015 and T008:
  - static functions plus `extension AppTextStyleX on BuildContext`;
  - `GoogleFonts.alexandria` styles for every CSS size/weight pair;
  - element defaults `body13`, `h1` (responsive 27→22), `h2`, `paragraph` (#84918b,
    height 1.9) and `label11`;
  - the line-height variants 1.7, 1.8, 1.9 and 2;
  - `GoogleFonts.arimo` styles `eyebrow10` (2px letter spacing), `code600_10`, `index11`,
    `pin600_10`, `attribution9` and `phoneCode14`.
- [X] T019 [P] [US2] Create `lib/app/configs/theme/app_shadows.dart`, mirroring Mekroo's
  `AppShadows` getters, with one getter per CSS `box-shadow` (FR-011):
  - `buttonPrimary`, `pin`, `pinLabel`, `mapLabel`, `mapTools`, `mapNote`, `toast`,
    `modal`, `phone` and `avatarRing` (0 0 0 1px #dce6df).
- [X] T020 [US2] Create `lib/app/configs/theme/app_theme.dart`, light theme only
  (depends on T013 and T018):
  - `scaffoldBackgroundColor` = background, `colorScheme` primary = buttonPrimary;
  - `fontFamily` from the Alexandria base, `textTheme` from `AppTextStyle`;
  - `splashFactory: NoSplash.splashFactory` and transparent highlight/hover colors (the
    original has no ripple);
  - `focusColor` = the focus ring color;
  - `textSelectionTheme` cursor in #34a853.

**Checkpoint**: T010–T012 pass, and every CSS value is reachable by name.

---

## Phase 4: User Story 3 - Arabic text catalogue (Priority: P1)

**Goal**: every text in `page.tsx` and `layout.tsx` is available as an `AppStrings` key with
an identical `ar_SA` value.

**Independent Test**: `flutter test test/app/configs/i18n` passes. Every Arabic run of the
original is covered, the key sets match, and the templates render identically.

### Tests for User Story 3 ⚠️

- [X] T021 [P] [US3] Write `test/app/configs/i18n/ar_sa_translations_test.dart`
  (contract text-catalogue §Verification, SC-003):
  1. Extract every Arabic run (`[؀-ۿ]` plus the punctuation `…،؛٪٦—•·`, with
     spaces between Arabic words) from `page.tsx` and `layout.tsx`. Assert that each run is
     contained in some `arSA` value once the `@param` tokens are stripped.
  2. Parse `static const String` names in `app_strings.dart` and assert that they equal the
     `arSA` key set.
  3. Assert `trParams` output for every dynamic key against the original template string
     (the table in the contract).
  4. Assert that "MEKROO NETWORK", "9:41", "%" and "© OpenStreetMap contributors" exist as
     values.

### Implementation for User Story 3

- [X] T022 [US3] Create `lib/app/configs/constant/app_strings.dart` in Mekroo's doc header
  style (FR-012, contract text-catalogue §1–5):
  - `abstract class AppStrings` with `static const String key = 'key'`;
  - grouped in `//region` blocks, in order: Meta, General, Sidebar, Header, Page headings,
    Actions, Banners, Dashboard stats, Charts, Routes toolbar & list, Map, Route summary,
    Route editor, Points, Modals, Phone preview, Cities, Settings, Footer, Toasts &
    confirmations, Dialog, Errors;
  - covers every text in `page.tsx` and `layout.tsx`: visible text, placeholders,
    `title`s, `aria-label`s, `confirm()` questions, toasts, the `تعذر تحميل البيانات`
    fallback and the metadata;
  - one key per rendered fragment;
  - the additions marked `// Not in the original: <reason>`: `confirmYes`,
    `confirmCancel`, `badRequest`, `unauthorized`, `forbidden`, `notFound`, `conflict`,
    `internalServerError`, `timeout`, `noInternetConnection` and `unknownError`.
- [X] T023 [US3] Create `lib/app/configs/i18n/translations/ar_sa_translations.dart`, with
  `final Map<String, String> arSA` in the same regions and order (depends on T022):
  - values copied character-for-character from `page.tsx` and `layout.tsx`, including
    "مكــروو", "…", "٦", "تقريبًا" and "أولًا";
  - dynamic values with `@param` exactly as the contract table, e.g. `'@count مسارات'`,
    `'نقطة @n'`, `'@name — اسحب لتعديل الموقع'`.
- [X] T024 [US3] Create `lib/app/configs/i18n/app_translations.dart`, adapted from Mekroo:
  - `arabicLocale` `ar_SA` is the only key;
  - `fallbackLocale` and `supportedLocales` are `[Locale('ar','SA')]`;
  - `getAppLocale()` returns `Locale('ar','SA')`;
  - drop `AppPreferenceStorage` and `changeLocale` (research R3).

**Checkpoint**: T021 passes, and no widget needs a raw Arabic literal.

---

## Phase 5: User Story 1 - The app boots as an Arabic RTL web page (Priority: P1) 🎯 MVP

**Goal**: opening the app shows the placeholder with background #f7f9fa, Alexandria 13px
#17332b, RTL, `ar_SA` and the original tab title, with no font flash.

**Independent Test**: `flutter test test/app/app_boot_test.dart` passes, and
`flutter run -d chrome` matches quickstart rows 3–4.

### Tests for User Story 1 ⚠️

- [X] T025 [P] [US1] Write `test/app/app_boot_test.dart`:
  - pump `App` after `AppBindingsServices().dependencies()`;
  - assert `Directionality.of` is rtl and `Get.locale` is ar_SA;
  - assert the `Scaffold` background is `AppColors.background` (#f7f9fa);
  - assert `DefaultTextStyle` is family Alexandria, size 13, color #17332b;
  - assert `MediaQuery.textScaler` is linear 1.0;
  - assert the `Title` widget's title is "مكروو | إدارة المسارات";
  - pump `HomePage` at 650, 1000, 1200 and 1550 (Constitution VII). At each width assert the
    full-size #f7f9fa background and no overflow exceptions.

### Implementation for User Story 1

- [X] T026 [P] [US1] Create the placeholder feature in Mekroo's pattern (research R16,
  FR-022):
  - `lib/app/features/home/design/controller/home_event.dart`: abstract
    `HomeEvent { factory HomeEvent.started() = HomeStartedEvent; }`.
  - `lib/app/features/home/design/controller/home_state.dart`: Equatable `HomeState`
    with `status`, `defaultObj()` (initial) and `copyWith`.
  - `lib/app/features/home/design/controller/home_controller.dart`:
    - the regions `//region Constructors`, `//region State`,
      `/// *** region Lifecycle *** ///` (onReady dispatches `started`),
      `/// *** region Public Functions *** ///` with `on({required HomeEvent event})`,
      and `/// region Private Functions` with `_startedEvent`, which moves the status from
      initial to loaded;
    - the constructor takes `StackRouter` as in Mekroo.
- [X] T027 [US1] Create `lib/app/features/home/design/page/home_page.dart` (depends on
  T026; T030 provides `AppControllerScopeLayout`):
  - `@RoutePage() class HomePage extends GetView<HomeController> implements AutoRouteWrapper`;
  - `wrappedRoute` returns `AppControllerScopeLayout<HomeController>(child: this)`;
  - `build` returns `Scaffold(backgroundColor: AppColors.background, body: SizedBox.expand())`.
- [X] T028 [US1] Create `lib/app/routes/app_routes.dart` (part file: `AppRoutes.home = '/'`)
  and `lib/app/routes/app_pages.dart` (research R5, FR-004):
  - `@AutoRouterConfig(replaceInRouteName: 'Page|Screen,Route') class AppPages extends RootStackRouter`;
  - routes: `AutoRoute(page: HomeRoute.page, path: AppRoutes.home, initial: true)` and
    `RedirectRoute(path: '*', redirectTo: AppRoutes.home)`;
  - then run `dart run build_runner build --delete-conflicting-outputs` to generate
    `lib/app/routes/app_pages.gr.dart`.
- [X] T029 [US1] Create `lib/app/core/services/app_bindings_services.dart` in Mekroo's
  structure (FR-003):
  - `/// *** Core Global Controllers *** ///`:
    `Get.put<AppPages>(AppPages(), permanent: true)`;
  - `/// *** Feature DI Bindings *** ///`:
    `Get.lazyPut<HomeController>(() => HomeController(Get.find<AppPages>()), fenix: true)`.
- [X] T030 [P] [US1] Copy `lib/app/configs/layouts/app_controller_scope_layout.dart` from
  Mekroo with its doc comment unchanged, keeping only the package import rename.
- [X] T031 [US1] Create `lib/app.dart`, adapted from Mekroo's `app.dart` without
  `ScreenUtilInit` (research R3, FR-002, FR-005):
  - `GetMaterialApp.router` with `title: AppStrings.metaTitle.tr`;
  - the AutoRoute delegate and parser from `Get.find<AppPages>()`;
  - `theme: AppTheme.lightTheme` and `themeMode: ThemeMode.light`;
  - the translations, locale, fallback, supported locales and
    `GlobalMaterialLocalizations.delegates`;
  - a builder with BotToast and `MediaQuery` `TextScaler.linear(1.0)`.
- [X] T032 [US1] Create `lib/main.dart`, in Mekroo's comment style (research R2, R5):
  - `WidgetsFlutterBinding.ensureInitialized()`;
  - `usePathUrlStrategy()`;
  - `GoogleFonts.config.allowRuntimeFetching = false`;
  - `await GoogleFonts.pendingFonts([...every Alexandria/Arimo style])`;
  - `AppBindingsServices().dependencies()`;
  - `runApp(const App())`.

**Checkpoint**: MVP. The app boots in Chrome with the correct look, and T025 passes.

---

## Phase 6: User Story 4 - Shared controls (Priority: P2)

**Goal**: button, labelled input, select, number field, icon button, panel, live dot,
pressable and focus ring match the CSS in every state.

**Independent Test**: `flutter test test/app/configs/layouts` passes at 650 / 1000 / 1200 /
1550.

### Tests for User Story 4 ⚠️

- [X] T033 [P] [US4] Write `test/app/configs/utils/app_number_parser_test.dart` (SC-006,
  spec Edge Cases). It is a table of at least 15 cases for `jsNumber` + `clamp`:
  - "" → 0, "  " → 0, "5" → 5, "+5" → 5, "-5" → −5, "1e3" → 1000, "0x10" → 16, "1.5" → 1.5;
  - "1.2.3", "abc", "-" and "1e" are incomplete or invalid, so no commit; "36." → 36;
  - clamp 1..120: 500 → 120, 0 → 1;
  - unbounded: −3 → −3.
- [X] T034 [P] [US4] Write `test/app/configs/layouts/app_button_layout_test.dart`, running
  at each of 650, 1000, 1200 and 1550 (contract shared-controls §AppButtonLayout, US4
  AS1–AS4):
  - normal: rest white / #dfe7e1 border / 8 radius / 11×14 padding / 11 font, and
    10 padding / 10 font at ≤1200;
  - hover (via `TestGesture` mouse) gives #f3f8f4;
  - primary: #2e9d52 → #278947 on hover, white text, the shadow;
  - small: 7×9 padding / 10 font;
  - disabled: `Opacity` 0.4, forbidden cursor, no `onPressed` call;
  - focus via Tab shows the 2px #34a853 ring.
- [X] T035 [P] [US4] Write `test/app/configs/layouts/app_fields_test.dart` (US4 AS6–AS8):
  - `AppTextFieldLayout`: label 11 #687970, field 7px below, border #e1e7e4, radius 8,
    padding 11, text #213d33, ring on focus, the dense variant (10 / 9), LTR direction
    honored;
  - `AppSelectLayout`: shows items, commits the selection, keyboard operable, bare variant
    90px w600;
  - `AppNumberFieldLayout`: typing "500" in 1..120 commits 120 and shows "120"; clearing
    commits 1 and shows "1"; "36." keeps the text; ArrowUp adds the step.
- [X] T036 [P] [US4] Write `test/app/configs/layouts/app_misc_layouts_test.dart` (US4 AS5,
  AS9–AS11):
  - `AppIconButtonLayout`: #8f9c94, danger hover #c25555, tooltip text;
  - `AppPanelLayout`: padding 24, and 15 at 650; border #e0e8e2; radius 12; minHeight 300;
  - `AppLiveDotLayout`: 6px #39aa65;
  - `AppPressableLayout`: click cursor, Enter activates, scale 0.97 on press, no scale when
    `disableAnimations` is set.

### Implementation for User Story 4

- [X] T037 [P] [US4] Create `lib/app/configs/extensions/app_motion_extension.dart` (research
  R11, FR-021):
  - `extension AppMotionExtension on BuildContext { bool get reduceMotion; Duration motion(int ms); Duration fade(int ms); }`;
  - `motion` returns zero when motion is reduced;
  - `fade` caps at `reducedFadeDuration` when motion is reduced.
- [X] T038 [P] [US4] Create `lib/app/configs/utils/app_number_parser.dart`:
  - `abstract class AppNumberParser { static double? jsNumber(String text); static double clamp(double v, double? min, double? max); static String format(double v); static double step(double v, double step, int direction); }`;
  - a port of JS `Number()`: trim, empty → 0, decimal, exponent, sign, hex `0x`, and
    `Infinity`;
  - `null` means NaN (an incomplete or invalid text, which is not committed);
  - `format` gives JS-like number text (no trailing ".0");
  - `step` rounds to the step's decimals, as `stepUp` does.
- [X] T039 [US4] Create `lib/app/configs/layouts/app_focus_ring_layout.dart` (FR-013a,
  contract §AppFocusRingLayout):
  - a 2px #34a853 outline drawn outside the child via `DecoratedBox`/`CustomPaint`, so the
    child keeps its size;
  - radius follows the child;
  - shown when `focused` and (`FocusManager.instance.highlightMode == FocusHighlightMode.traditional`
    or `alwaysOnFocus`).
- [X] T040 [US4] Create `lib/app/configs/layouts/app_pressable_layout.dart` by adapting
  Mekroo's `app_pressable_scale_layout.dart` (keep `AppPressEffect` and the field names)
  (depends on T037 and T039). Add:
  - a `MouseRegion` with the click / forbidden cursor and an `onHover` callback;
  - `FocusableActionDetector` handling Enter and Space;
  - `AppFocusRingLayout`;
  - a null `onTap` that disables it;
  - a scale of `AppConstants.pressScale` over `pressDuration`, skipped when
    `context.reduceMotion`.
- [X] T041 [P] [US4] Create `lib/app/configs/enums/app_button_variant_enum.dart`
  (`normal`, `primary`) and `lib/app/configs/enums/app_field_style_enum.dart`: the enums
  `AppTextFieldStyleEnum { outlined, bare }` and `AppSelectStyleEnum { bordered, bare }`.
- [X] T042 [US4] Create `lib/app/configs/layouts/app_button_layout.dart` per the contract
  (FR-013, US4 AS1–AS4; depends on T040 and T041):
  - built on `AppPressableLayout` with an `AnimatedContainer`: hover color over
    `hoverDuration`, border, radius 8, primary shadow;
  - `Row(mainAxisSize: min, gap 8)` with the Lucide icon (default size 17) and the
    non-wrapping label;
  - `context.isLaptopDown` gives padding 10 and font 10;
  - `isSmall` gives 7×9 and font 10;
  - the disabled state is `Opacity(AppConstants.opacityDisabled)`;
  - `expanded` and `trailing` support.
- [X] T043 [US4] Create `lib/app/configs/layouts/app_text_field_layout.dart` per the
  contract (FR-014; depends on T039 and T041):
  - a label `Column` with the 7px gap;
  - a `TextField` with an outline border #e1e7e4, radius 8, content padding 11 (9 when
    dense), text style 13 #213d33 (10 when dense);
  - the ring on any focus;
  - `textDirection`, `maxLength` (counter hidden), autofocus, placeholder hint;
  - the `bare` style (no border, transparent, padding 4×0 for `.point-top input`);
  - semantics label and `onSubmitted`;
  - an internal `TextEditingController` synced from `value` when not focused.
- [X] T044 [US4] Create `lib/app/configs/layouts/app_select_layout.dart`, with
  `AppSelectItem<T>(value, label)` per the contract (FR-015; depends on T039 and T041):
  - `DropdownButtonHideUnderline` + `DropdownButton<T>` inside the input decoration;
  - a Lucide chevron icon;
  - the `bare` style: transparent, w600, width 90;
  - the dense variant, the focus ring, `Semantics(label)` and the click cursor.
- [X] T045 [US4] Create `lib/app/configs/layouts/app_number_field_layout.dart` (FR-016,
  contract §AppNumberFieldLayout; depends on T038 and T043):
  - reuses `AppTextFieldLayout` styling;
  - an input formatter for `[-+0-9.eExX]`;
  - `onChanged`:
    - `n = jsNumber`;
    - if `n == null`, keep the last value;
    - else commit `clamp(n, min, max)`;
    - if the committed value ≠ `n` or the text is empty, rewrite the text to the committed
      value (React controlled number input).
  - `Shortcuts` for ArrowUp/ArrowDown adding or subtracting `step`, then clamp and commit.
- [X] T046 [P] [US4] Create `lib/app/configs/layouts/app_icon_button_layout.dart` (FR-017;
  depends on T040):
  - `Tooltip(message)`, padding 5, transparent;
  - icon color #8f9c94, animating to #c25555 on hover when `isDanger`;
  - default icon size 16.
- [X] T047 [P] [US4] Create `lib/app/configs/layouts/app_panel_layout.dart` (padding 24, 15
  at ≤650, white, border #e0e8e2, radius 12, minHeight 300, optional `maxWidth`, horizontal
  `SingleChildScrollView` for overflow) and `lib/app/configs/layouts/app_live_dot_layout.dart`
  (6px circle, default `AppColors.live` #39aa65) (FR-018).

**Checkpoint**: T033–T036 pass at all four widths.

---

## Phase 7: User Story 5 - Shared plumbing (Priority: P2)

**Goal**: the following are ready for phases 002–008: controller scope, motion helpers,
typed failures, a web-safe `ApiProvider`, original-style toasts and the in-app
confirmation dialog.

**Independent Test**: `flutter test test/app/core test/app/configs/utils test/app/configs/animations`
passes.

### Tests for User Story 5 ⚠️

- [X] T048 [P] [US5] Write `test/app/core/api/api_provider_test.dart` (contract
  api-provider, US5 AS4–AS5):
  - a fake `HttpClientAdapter` via `ApiProvider.debugAdapter`;
  - 200 with JSON → `onSuccess` with the data;
  - each of 400, 401, 403, 404, 409, 422 and 500 with `{error:'رسالة'}` → the matching
    Failure carrying 'رسالة' and its `statusCode`;
  - 409 without a body → `ConflictFailure` with the fallback text;
  - a `connectionError` throw → `NoInternetConnectionFailure`;
  - a `receiveTimeout` → `TimeoutFailure`;
  - a non-JSON body → the fallback message.
- [X] T049 [P] [US5] Write `test/app/configs/utils/toasts_test.dart` (US5 AS2):
  - `showToast('تم حفظ شبكة المسارات بنجاح')` shows text at the bottom center, with
    background #1c4a32, radius 10, padding 15×25, and a check icon of size 18;
  - after 4 s plus the animation it is gone;
  - a second call replaces the first (only one toast is visible).
- [X] T050 [P] [US5] Write `test/app/configs/utils/show_alert_dialog_test.dart` (US5 AS3):
  - the dialog shows 'حذف هذا المسار وجميع نقاطه؟';
  - confirm → true; cancel → false; Esc → false; a barrier tap → false;
  - the barrier color is #15291f88;
  - the modal radius is 18, padding 30, width 440;
  - initial focus is on cancel;
  - Tab cycles only between the dialog's buttons (focus is trapped);
  - Enter on the focused confirm button returns true.
- [X] T051 [P] [US5] Write `test/app/configs/layouts/app_controller_scope_layout_test.dart`
  (US5 AS1):
  - push a page wrapped in the scope with a `lazyPut(fenix)` controller, then pop;
  - assert `onClose` was called and `Get.isRegistered` is false;
  - re-push and assert a new instance is created.

### Implementation for User Story 5

- [X] T052 [P] [US5] Create `lib/app/core/error/app_failures.dart`:
  - keep Mekroo's `Failure`, `ServerFailure`, `LocalFailure` and
    `NoInternetConnectionFailure`;
  - add `BadRequestFailure`, `UnauthorizedFailure`, `ForbiddenFailure`, `NotFoundFailure`,
    `ConflictFailure`, `TimeoutFailure` and `UnknownFailure`;
  - each takes an optional `message` (default from its `AppStrings` fallback `.tr`) and a
    `statusCode`.

  Also copy `lib/app/core/error/app_exceptions.dart` and
  `lib/app/core/error/export_error.dart` from Mekroo.
- [X] T053 [US5] Create `lib/app/core/error/app_exception_handler.dart`, adapted from Mekroo
  (depends on T052):
  - `handleError` maps `DioException` (by type) and `FormatException`, instead of
    `SocketException`;
  - add `static Failure toFailure(Object error)`, used by `ApiProvider`;
  - keep `handleErrorAndShowToast`.
- [X] T054 [P] [US5] Create `lib/app/configs/constant/app_urls.dart`:
  `static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL')`,
  `static String get baseUrl` (empty → `Uri.base.origin`) and `network = '/api/network'`.
  Also copy `lib/app/core/api/network_logger.dart` from Mekroo unchanged; it has no
  `dart:io`.
- [X] T055 [US5] Create `lib/app/core/api/api_provider.dart`, adapted from Mekroo (contract
  api-provider, research R14; depends on T052–T054):
  - keep the static Dio, `_ApiDebugInterceptor` (only when `kDebugMode`),
    `StatusCodeEnum` (add `noContent` 204) and the `get` / `post` / `put` / `delete` methods;
  - `onError` becomes `Function(Failure failure)`;
  - remove `dart:io`, `downloadFileAsBytes`, `postFormData`, the token/Authorization
    handling and `AuthInterceptor`;
  - `_processNot200StatusCode` maps the status to a failure, reading the message from
    `error`, then `message`, then the fallback;
  - `_exceptionHandling` uses `AppExceptionHandler.toFailure`;
  - add `@visibleForTesting static set debugAdapter`.
- [X] T056 [P] [US5] Copy `lib/app/configs/animations/app_fade_slide_in.dart` and
  `lib/app/configs/animations/app_size_fade.dart` from Mekroo (FR-019, FR-021).
  `AppFadeSlideIn` gains a reduced-motion branch: no slide, and the fade capped to
  `reducedFadeDuration`.
- [X] T057 [US5] Create `lib/app/configs/utils/toasts/messages_toasts.dart`, keeping
  Mekroo's `showToast`/`showSuccessToast` names (research R12, FR-019):
  - `BotToast.showCustomText` with `onlyOne: true`,
    `duration: AppConstants.toastDuration`, `align: Alignment.bottomCenter`;
  - a 30px bottom margin;
  - the toast box: `AppColors.toastBackground` #1c4a32, white, padding 15×25, radius 10,
    `AppShadows.toast`, `Row(gap 10)` with Lucide `check` 18 and the text;
  - `wrapToastAnimation`: fade + 12px slide-up over `toastAnimationDuration`, fade only
    when motion is reduced.
- [X] T058 [US5] Create `lib/app/configs/utils/show_alert_dialog.dart`, keeping Mekroo's
  `showAlertDialog` name and parameters but returning `Future<bool>` (research R13,
  FR-019):
  - `showGeneralDialog` with `barrierColor: AppColors.overlayScrim` and
    `barrierDismissible`;
  - a `BackdropFilter(ImageFilter.blur(4,4))`;
  - the modal box: white, radius 18, padding 30, width 440, `AppShadows.modal`;
  - a title row with the h2 style and an X `AppIconButtonLayout`;
  - an actions row: `AppButtonLayout` primary confirm (`AppStrings.confirmYes`) and normal
    cancel (`AppStrings.confirmCancel`, `autofocus`);
  - `Shortcuts` for Esc → false;
  - a fade + scale from `dialogStartScale` over `dialogDuration`.

**Checkpoint**: T048–T051 pass.

---

## Phase 8: User Story 6 - Navigation skeleton (Priority: P3)

**Goal**: unknown URLs land on the placeholder, and the route list is ready for phase 003.

**Independent Test**: `flutter test test/app/routes` passes.

- [X] T059 [P] [US6] Write `test/app/routes/app_pages_test.dart`:
  - boot `App` and use `Get.find<AppPages>().navigateNamed('/does-not-exist')`;
  - assert that `HomePage` is shown and the current path is `/`;
  - assert that `AppRoutes.home == '/'` and that the initial route is `HomeRoute`.
- [X] T060 [US6] Fix any routing gap the test reveals in `lib/app/routes/app_pages.dart`,
  for example the `RedirectRoute` order. Regenerate `app_pages.gr.dart` if needed.

---

## Phase 9: Polish & Cross-Cutting Concerns

- [X] T061 Run `dart format lib test` (line length as in Mekroo) and `flutter analyze`.
  Fix everything until "No issues found!" (SC-007).
- [X] T062 Run `flutter test` and make every test green (SC-007).
- [X] T063 Literal audit: grep `lib/app/features` and `lib/app/configs/layouts` for
  `Color(0x`, `EdgeInsets.all(<number>`, raw Arabic characters and `Duration(milliseconds: <number>`.
  Move every hit to the catalogues (Constitution III and VI).
- [X] T064 Run `flutter build web --release` and the quickstart rows 1–8, and record the
  results in `specs/001-foundation/quickstart.md` under a "Validation log" heading.
  - Include the first-frame font check (no Arial flash, row 4) and the load time on
    localhost (SC-001).
  - Run a profile-mode DevTools Performance capture while hovering and pressing buttons.
    Record that there are no frames over 16 ms (SC-008).

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: none.
- **Foundational (Phase 2)**: depends on Setup.
- **US2 (Phase 3)**: depends on Foundational.
- **US3 (Phase 4)**: depends on Foundational. It can run in parallel with US2.
- **US1 (Phase 5)**: depends on US2 (colors, text styles, theme) and US3 (title key,
  translations).
- **US4 (Phase 6)**: depends on US2.
- **US5 (Phase 7)**: depends on US2 and US3 (fallback keys). T058 also uses T042 and T046
  from US4.
- **US6 (Phase 8)**: depends on US1.
- **Polish (Phase 9)**: depends on all stories.

### Within Each Story

- Tests are written first and fail.
- Pure Dart (enums, parsers, constants) comes before widgets, and widgets before
  integration (`app.dart`, `main.dart`).
- `build_runner` runs after any change to `@RoutePage` or `AppPages`.

## Parallel Examples

```text
# US2 after Phase 2:
T010, T011, T012 (tests)  ‖  T013, T014, T015, T016, T017, T019 (separate files)
# US4:
T033, T034, T035, T036 (tests)  ‖  T037, T038, T041 (helpers)  → T039 → T040 → T042..T047
# US5:
T048..T051 (tests)  ‖  T052, T054, T056 → T053 → T055 ; T057 ; T058
```

## Implementation Strategy

1. **MVP**: Setup → Foundational → US2 → US3 → US1. The app boots with the correct look.
   Stop and validate with quickstart rows 3–4.
2. Add US4 (controls), then US5 (plumbing), then US6 (routing check).
3. Polish: analyze, tests, the literal audit, the release build.

## Notes

- `reference/` is never modified.
- Every file copied from Mekroo keeps its comments and regions. Only the package name,
  values and the parts this spec lists (FR-019) change.
- Commit happens at the end of the phase, through `/speckit-git-commit`.

---

## Phase 10: Convergence

- [X] T065 [P] Extend widget tests in `test/app/configs/layouts/` so that `AppSelectLayout`, `AppNumberFieldLayout`, `AppIconButtonLayout` and `AppLiveDotLayout` run at 650/1000/1200/1550. Assert the pressed (scale 0.97) and keyboard-focused (2px #34a853 ring) states for `AppButtonLayout`, `AppIconButtonLayout` and `AppSelectLayout`, and the always-on focus ring of `AppTextFieldLayout`, per SC-004 (partial)
- [X] T066 Reconcile `lib/app/configs/theme/app_text_style.dart` with plan research R8: either expose the named per-size styles R8 describes, or record in `specs/001-foundation/research.md` R8 the per-weight function design actually used (`regular(size)`, `medium(size)`…) with its reason, per plan: research R8 (contradicts)

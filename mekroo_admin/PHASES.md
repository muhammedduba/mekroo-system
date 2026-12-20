# Mekroo Admin → Flutter Web: Spec Kit phases

دليل التنفيذ مرحلةً مرحلة. كل مرحلة = Feature واحد في Spec Kit (فرع `NNN-name` ومجلد `specs/NNN-name/`).
افتح Claude Code داخل هذا المجلد حتى تظهر أوامر `/speckit-*`، ثم انسخ الأوامر كما هي.

## Sequence for every phase

```
/speckit-specify <phase prompt below>
/speckit-clarify
/speckit-plan <tech note below>
/speckit-checklist
/speckit-tasks
/speckit-analyze
/speckit-implement
/speckit-converge        # repeat implement + converge until "Converged"
/speckit-git-commit
```

**Tech note** (pass to `/speckit-plan` in every phase):

```
Flutter Web only (stable 3.47, Dart 3.13). GetX (state + DI) + auto_route (navigation) + equatable + dartz (Either<Failure,T>) + dio (ApiProvider) + flutter_animate + google_fonts (Alexandria) + lucide_icons_flutter + flutter_map + latlong2 + uuid + intl + package:web. No flutter_screenutil: CSS px = logical px, responsiveness via AppBreakpoints + LayoutBuilder. Follow the style contract in the constitution and mirror reference/mekroo/lib (folders, controller/event/state pattern, regions, comments). UI values come from reference/web/app/globals.css, behavior from reference/web/app/page.tsx.
```

---

## Phase 0: Constitution (once)

```
/speckit-constitution Mekroo Admin is a Flutter Web port of the Next.js dashboard in reference/web (page.tsx + globals.css). Principles:
1. UI PARITY (NON-NEGOTIABLE): every color, size, radius, spacing, font size, shadow and breakpoint (≥1550, ≤1200, ≤1000, ≤650) comes from reference/web/app/globals.css; layout, Arabic texts and Lucide icons match reference/web/app/page.tsx. No redesign.
2. LOGIC PARITY (NON-NEGOTIABLE): behavior in page.tsx and reference/web/docs/03-DATA-AND-BEHAVIOR.md is the source of truth: nodes[0] is the origin and lists are displayed reversed; "move up" increases the index; Haversine distance (R=6371) and minutes = ceil(km/speed*60 + sum(stop)); field clamps; activation needs ≥2 points; deleting a point that leaves <2 demotes to draft; city delete guards; whole-network snapshot save with revision and 409 conflict; dirty tracking; stats include unsaved edits.
3. MEKROO ARCHITECTURE & STYLE: mirror reference/mekroo/lib exactly — lib/app/{configs,core,features,routes}; features/<f>/[<sub>/]design/{controller,page/views} and features/<f>/data/{models,repository}; GetxController with //region Constructors, //region State, /// *** region Lifecycle *** ///, /// *** region Public Functions *** /// with a single on({required XEvent event}) dispatcher, /// region Private Functions with _xxxEvent handlers; Equatable state with defaultObj() + copyWith + derived getters, held in `.obs`; sealed event classes with factory constructors; @RoutePage pages as GetView + AutoRouteWrapper wrapped in AppControllerScopeLayout; DI in AppBindingsServices; repositories return Future<Either<Failure,T>>; no literals in widgets (AppColors, AppDimensions, AppConstants, AppStrings + ar_SA translations); short /// doc comments and // section comments like Mekroo; // TODO(backend): markers. Only deliberate deviation: no flutter_screenutil.
4. MOTION: every state change animates smoothly at 60fps — fade-through between screens, staggered list entry, animated bars/donut, hover/press feedback, modal and toast transitions; durations from AppConstants; respect reduced motion.
5. WEB-NATIVE FEEL: mouse cursors (grab/crosshair/move/pointer), hover states, visible keyboard focus (#34a853), logical Tab order, a URL per screen with browser back/forward, leave-page warning when dirty, native JSON file download.
6. ARABIC RTL FIRST: ar_SA locale, Directionality RTL, all texts via AppStrings keys.
7. TESTING: pure logic has unit tests; controllers have tests against the fake repository; every screen has widget tests at 650/1000/1200/1550 widths; flutter analyze must be clean.
Governance: reference/ is read-only; any intentional deviation from the original must be written in the feature spec with a reason.
```

---

## 001-foundation

```
/speckit-specify Foundation of the Mekroo Admin Flutter Web app: create the Flutter web project (package mekroo_admin) with the Mekroo folder structure, main.dart/app.dart (GetMaterialApp.router, ar_SA, RTL, BotToast), AppBindingsServices, auto_route AppPages skeleton, and the design system extracted from reference/web/app/globals.css: AppColors (every hex, named semantically), AppDimensions, AppConstants (durations, limits), AppTextStyle (Alexandria 13px base, Arial for codes/eyebrow), AppBreakpoints (wide ≥1550, desktop, laptop ≤1200, tablet ≤1000, mobile ≤650) and AppStrings + ar_SA translations for every text in page.tsx. Shared layouts matching the CSS: button (default / primary / small, hover colors, disabled 0.4), labelled input, select, number field with min/max clamp, icon button with danger hover, panel, live dot, pressable. Copy and adapt from reference/mekroo/lib: app_controller_scope_layout, app_pressable_scale_layout, app_fade_slide_in, app_size_fade, core/api (ApiProvider without dart:io), core/error, state_app_enum, toasts, show_alert_dialog. A placeholder home renders with the right background (#f7f9fa) and font.
```

## 002-network-data

```
/speckit-specify Network data layer and global workspace state. Models CityModel, RoutePointModel (id, name, lat, lng, stop), RouteLineModel (id, cityId, name, code, color, status draft|active, speed, nodes) and NetworkModel (cities, routes, transfer) with JSON identical to reference/web/docs/network.example.json. Route calculations: distanceKm (Haversine, R=6371) and minutes = ceil(km/speed*60 + sum(stop)). Validation mirroring the Zod schema and checks in reference/web/app/api/network/route.ts. NetworkRepository (getNetwork → {data?, revision}; saveNetwork(data, revision) → new revision) with NetworkFakeRepository (demo data from page.tsx, in-memory revision, can simulate 409) registered by default and NetworkApiRepository over ApiProvider using GET/PUT /api/network with typed failures for 400/401/403/409 and the server's Arabic {error} message. A permanent WorkspaceController that ports the Home() state of page.tsx one-to-one: data, revision, loaded, error, dirty, saving, current tab, cityId, selected route, search, add mode, focus, toast; mutate/updateLine/reorder/save/export semantics exactly as page.tsx (fallback to demo when GET returns data null; select first city and route after load).
```

## 003-app-shell

```
/speckit-specify App shell matching page.tsx and globals.css: fixed RTL sidebar (brand with rotated gradient icon, workspace card, "مساحة الإدارة" label, nav items الرئيسية/المسارات/المدن/إعدادات الرحلات with active background and dot — المسارات stays active on the edit screen —, side tip with Figma link, profile) that is 224px, 185px at ≤1200, 74px icons-only at ≤1000 and hidden at ≤650 with animated width; header (breadcrumb with current screen name, save-state pill: "تغييرات غير محفوظة" / "كل التغييرات محفوظة" / "نسخة أولية", avatar); page heading per screen (eyebrow MEKROO NETWORK, title, subtitle) with Export and Save actions (save disabled when not loaded or saving, label "جارٍ الحفظ…"); error banner with sign-in link when not loaded; sample banner when revision is 0; footer; toast (bottom center, dark green, 4s auto-dismiss). Each screen has its own URL (dashboard, routes, routes/edit, cities, settings) with fade-through transitions and browser back; leave-page warning while dirty; JSON export download as mekroo-network.json with {version:1, ...data}.
```

## 004-dashboard

```
/speckit-specify Dashboard screen exactly as page.tsx: four stat cards (إجمالي المسارات, المدن المضافة, نقاط المسارات, المسارات النشطة) with tinted icons green/blue/purple/amber, 4 columns and 2 at ≤650, captions hidden at ≤1200; NetworkCharts: routes-per-city bar chart (gradient bars), readiness donut (active vs draft percentage, legend), top-6 route durations (bars in route color with code), network overview metrics (total km, average points per route, routes with fewer than 2 points) and a button opening the routes screen; grid 1.3fr/1fr, single column at ≤1000; empty states, captions and dashboard note; semantics labels equal to the aria-labels. Add entrance animations: staggered cards, count-up numbers, bars growing from zero, donut sweep; values re-animate when data changes.
```

## 005-map-canvas

```
/speckit-specify Shared route map widget replacing MapCanvas from page.tsx, built on flutter_map with OpenStreetMap raster tiles and the same filter (saturate .35, brightness 1.03): route polyline (white 9px casing under 5px route color, round joins), numbered pins (24px white circle, 3px border in route color, 600 10px Arial) with name labels on the first and last pin, map label "<city> / خريطة المسار" with live dot, zoom in/out and center-city tools (zoom 5..18, default 14, re-center when city or focus changes, animated camera), hint note that depends on add/editable mode, tile error banner, OSM attribution link. Editable mode: drag pins to move them (move cursor) via onMove(id, lat, lng); add mode: crosshair cursor and a tap (not a drag) adds a point via onAdd(lat, lng). Read-only mode: pan only. Light, smooth panning and 60fps dragging.
```

## 006-routes-view

```
/speckit-specify Routes browsing screen exactly as page.tsx (tab "routes"): toolbar with city select (changing city selects its first route and exits add mode), route count chip, search by name or code, "مسار جديد" button; three-pane layout (route list | map area | summary) with column widths per breakpoint from globals.css (220/1fr/286, 250/1fr/320 at ≥1550, 180/1fr/250 at ≤1200, 170/1fr with summary below at ≤1000, horizontal card strip at ≤650); route cards (tinted bus icon, name, points count and estimated minutes, code in route color, status dot, animated selected state), empty state and list footer; map area using the shared map in read-only mode plus bottom bar (name, code, points, minutes, km, preview button); summary pane (status chip, title, code/time/distance/points grid, "تعديل المسار" button, reversed point list with dashed connectors and origin/destination/stop labels). New-route modal (blurred overlay, name required ≤100, code LTR required ≤20; on create: select it, clear search, enable add mode, open the edit screen). Phone preview overlay (380×800 frame, read-only map, sheet with reversed points). Animated modal/overlay and list transitions.
```

## 007-route-editor

```
/speckit-specify Route edit screen exactly as page.tsx (tab "edit"): back button to routes (exits add mode), draft indicator text, layout map | details (1fr/360, 300 at ≤1200, single column at ≤1000); details form: delete route with confirmation, name, code (LTR), color picker shown as a swatch field, status select (activating with fewer than 2 points is refused with the toast "أضف نقطتين على الأقل لتفعيل المسار"), speed clamped 1–120; points section with count and add-point toggle ("إضافة نقطة" / "إنهاء الإضافة") and its hint; points shown bottom-up (origin at the bottom) with index badge in route color, inline name, delete (demotes to draft when it leaves fewer than 2), role label, up/down arrows (up disabled on the last, down on the first; up increases the index), expandable "الإحداثيات ومدة التوقف" with lat (−85..85), lng (−180..180) and stop (0..60 step 0.5); 2-column points grid at ≤1000; estimate note. The map is editable: drag pins, add points at the end named "نقطة n" with stop 0.5. Animated reorder, expand/collapse and add/remove.
```

## 008-cities-and-settings

```
/speckit-specify Cities and settings screens exactly as page.tsx. Cities: panel with "إضافة مدينة" (modal: name required ≤100, lat default 34.73 within −85..85, lng default 36.71 within −180..180; the new city becomes current), table with columns المدينة / عدد المسارات / مركز الخريطة / إدارة: inline name edit, route count, clamped lat/lng fields, "عرض المسارات" (select the city and its first route, open routes), delete with guards (toast "احذف مسارات المدينة أولًا" if it has routes, "يجب الإبقاء على مدينة واحدة" if it is the last, otherwise confirm). Horizontal scroll inside the panel on narrow widths. Settings: "وقت التبديل بين الخطوط" with transfer minutes 0–60, info box explaining the time formula, mobile integration text and export button. All edits mark the workspace dirty.
```

## 009-polish-and-parity

```
/speckit-specify Polish and parity pass over the whole app: hover/press/focus states on every interactive element, reduced-motion support, keyboard (Enter submits modals, Esc closes overlays, RTL Tab order), golden tests of every screen at 650/1000/1200/1600 widths, a side-by-side parity checklist against the running original (reference/web/docs/01-SETUP.md), behavior checklist (A/1 minutes and km equal the original, reorder, delete-to-draft, activation guard, city guards, dirty pill, leave warning, save revision+1, 409 message, identical export file), web performance (release build, font loading, tile caching) and a README explaining how to switch from NetworkFakeRepository to NetworkApiRepository.
```

# Mekroo Admin Constitution

Mekroo Admin is a Flutter Web port of the Next.js dashboard in `reference/web`
(`app/page.tsx` + `app/globals.css`).

## Core Principles

### I. UI Parity (NON-NEGOTIABLE)

- Every color, size, radius, spacing, font size, shadow and breakpoint MUST come from
  `reference/web/app/globals.css`. The breakpoints are ≥1550, ≤1200, ≤1000 and ≤650.
- Layout, Arabic texts and Lucide icons MUST match `reference/web/app/page.tsx`.
- No redesign: a visual difference from the original is a defect unless it is recorded as a
  deviation (see Governance).

**Rationale**: the port replaces a working product, so users have to see the same interface.

### II. Logic Parity (NON-NEGOTIABLE)

The behavior in `reference/web/app/page.tsx` and `reference/web/docs/03-DATA-AND-BEHAVIOR.md`
is the source of truth. In particular:

- `nodes[0]` is the origin, and point lists are displayed reversed.
- "Move up" increases the index.
- Distance uses Haversine with R = 6371 km;
  `minutes = ceil(km / speed * 60 + sum(stop))`.
- Numeric fields are clamped to the original ranges.
- Activating a route requires ≥2 points. Deleting a point that leaves fewer than 2 points
  demotes the route to draft.
- City delete guards apply exactly as in the original.
- Saving writes a whole-network snapshot with a revision and handles a 409 conflict.
- Dirty tracking matches the original, and stats include unsaved edits.

**Rationale**: both apps edit the same data, so they must produce identical numbers, states and
saved payloads.

### III. Mekroo Architecture & Style

The code MUST mirror `reference/mekroo/lib` exactly:

- **Folders**: `lib/app/{configs,core,features,routes}`; `features/<f>/[<sub>/]design/{controller,page/views}`
  and `features/<f>/data/{models,repository}`.
- **Controllers**: `GetxController` with `//region Constructors`, `//region State`,
  `/// *** region Lifecycle *** ///`, `/// *** region Public Functions *** ///` with a single
  `on({required XEvent event})` dispatcher, and `/// region Private Functions` with
  `_xxxEvent` handlers.
- **State**: `Equatable` state with `defaultObj()` + `copyWith` + derived getters, held in `.obs`.
- **Events**: sealed event classes with factory constructors.
- **Pages**: `@RoutePage` pages as `GetView` + `AutoRouteWrapper`, wrapped in
  `AppControllerScopeLayout`.
- **DI**: registered in `AppBindingsServices`.
- **Data**: repositories return `Future<Either<Failure, T>>`.
- **No literals in widgets**: use `AppColors`, `AppDimensions`, `AppConstants`, and `AppStrings`
  + `ar_SA` translations.
- **Comments**: short `///` doc comments and `//` section comments like Mekroo;
  `// TODO(backend):` markers for backend-dependent work.
- **Only deliberate deviation**: no `flutter_screenutil`.

**Rationale**: one shared architecture and style lets Mekroo developers own this codebase
without onboarding.

### IV. Motion

- Every state change MUST animate smoothly at 60fps: fade-through between screens, staggered
  list entry, animated bars/donut, hover/press feedback, modal and toast transitions.
- Durations MUST come from `AppConstants`.
- Reduced-motion preferences MUST be respected.

**Rationale**: motion is the deliberate improvement over the original; centralizing it keeps
it consistent and accessible.

### V. Web-Native Feel

The app MUST provide:

- Mouse cursors (grab / crosshair / move / pointer) and hover states.
- Visible keyboard focus (`#34a853`) and a logical Tab order.
- A URL per screen with browser back/forward.
- A leave-page warning when there are unsaved changes.
- Native JSON file download.

**Rationale**: this is a desktop-web admin tool, so it has to behave like a website, not a
mobile app in a browser.

### VI. Arabic RTL First

- The app uses the `ar_SA` locale and RTL `Directionality` everywhere.
- All user-visible texts MUST go through `AppStrings` keys.

**Rationale**: the product is Arabic-only; RTL is the default layout, not an afterthought.

### VII. Testing

- Pure logic MUST have unit tests.
- Controllers MUST have tests against the fake repository.
- Every screen MUST have widget tests at 650 / 1000 / 1200 / 1550 widths.
- `flutter analyze` MUST be clean.

**Rationale**: parity claims are only credible when they are verified automatically at every
breakpoint.

## Sources of Truth & Technical Constraints

- **UI**: `reference/web/app/globals.css`.
- **Behavior**: `reference/web/app/page.tsx` + `reference/web/docs/03-DATA-AND-BEHAVIOR.md`.
- **Code style**: `reference/mekroo/lib`.
- **Read-only reference**: `reference/` MUST NOT be modified and is excluded from analysis
  and builds.
- **Target**: Flutter Web only. The concrete stack (packages and versions) is fixed in the
  tech note of `PHASES.md` and passed to `/speckit-plan` in every phase.

## Development Workflow & Quality Gates

- The work is delivered phase by phase as listed in `PHASES.md`. Each phase is one Spec Kit
  feature (`NNN-name` branch and `specs/NNN-name/` folder) and goes through specify → clarify →
  plan → checklist → tasks → analyze → implement → converge → commit.
- Every plan MUST include a Constitution Check against Principles I–VII before design and
  again after it.
- A phase is complete only when its tests pass, `flutter analyze` is clean and converge
  reports no remaining work.

## Governance

- This constitution overrides any other practice in this repository. Specs, plans, tasks and
  reviews MUST verify compliance with it.
- `reference/` is read-only.
- Any intentional deviation from the original MUST be written in the feature spec with a reason.
- **Amendments** are made with `/speckit-constitution`, recorded in this file with a version
  bump, and committed separately from feature work.
- **Versioning** follows semantic versioning:
  - MAJOR: a principle is removed or redefined.
  - MINOR: a principle or section is added or materially expanded.
  - PATCH: wording only.
- Runtime guidance for agents lives in `CLAUDE.md` and MUST NOT contradict this constitution.

**Version**: 1.0.0 | **Ratified**: 2026-10-21 | **Last Amended**: 2026-10-21

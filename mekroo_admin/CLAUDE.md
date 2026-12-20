# Mekroo Admin (Flutter Web)

Flutter Web port of the Next.js admin in `reference/web/`, built with Spec Kit phase by phase (see `PHASES.md`).

- Project principles: `.specify/memory/constitution.md` (always follow it).
- UI source of truth: `reference/web/app/globals.css`. Behavior source of truth: `reference/web/app/page.tsx` + `reference/web/docs/03-DATA-AND-BEHAVIOR.md`.
- Code style source of truth: `reference/mekroo/lib` — mirror its folders, controller/event/state pattern, regions and comment style.
- `reference/` is read-only and excluded from analysis and builds.

# Data Model: Polish and Parity

This phase adds no runtime data: no new network field, controller state or event.

## Changes to existing types

| Type | Change | Why |
|---|---|---|
| `AppPressableLayout` | new `bool isLink` (default false). When true, the element is announced as a link (`Semantics(link: true)`) instead of a button. The keyboard ring shows only for a focus that came with a key (Chrome's `:focus-visible`); no press scale with reduced motion | FR-006, FR-004, FR-013 |
| `AppIconButtonLayout` | the plain (non-danger) hover colour defaults to `AppColors.text` | D1 |
| `AppTextStyle` | every catalogue style carries Chrome's `normal` line (`normalLine`, Alexandria and Arimo); `arabicLetterSpacing`, `bodyStrut`, `normalLineOf` | FR-016, research R6, R13 |
| `AppCssLineLayout` (new) | a text with a fractional CSS line height keeps Chrome's height and text position | FR-015, R13 |
| `AppFlexShrinkRowLayout` (new) | CSS `flex-shrink:1` on one row (the sidebar brand and workspace card) | FR-015, R13 |
| `AppLinkLayout` (new) | an `<a>`: link semantics and a per-link hover look | FR-006, D1 |
| `AppDocumentOrderTraversalPolicy` (new) | Tab in document order (the original's DOM order) | FR-007 |
| `AppSelectLayout` | Chrome's arrow and 4px inner start, default cursor, ring on any focus | FR-002, FR-004, R13 |
| `showAppDialog` | its inner focus scope traps Tab (`closedLoop`), moves the focus in when nothing inside takes it, and refocuses near a removed opener | FR-010, D2 |
| `AppMapLayout` | a shared tile provider from DI; failed tiles evicted when they leave the view; no fade-in with reduced motion; the overlays in the original's DOM order with the pins on top | FR-025, FR-026, FR-013, FR-015 |

## Verification records (documents, not code)

### Interaction inventory

Lives in [contracts/polish-ui.md](contracts/polish-ui.md) §1. Each entry has:
- the element kind;
- its rest, hover, focus and disabled looks;
- its cursor;
- its role and accessible name;
- its source: the CSS or a deviation.

### Motion inventory

Lives in contracts §3. Each entry has:
- the animation;
- its normal motion;
- its reduced-motion result: `final` or `fade`.

### Parity checklist entry

Lives in `checklists/parity.md`. Each entry has:

| Field | Meaning |
|---|---|
| screen / overlay | the screen or overlay compared |
| width | 650, 1000, 1200 or 1600 |
| region | from contracts §4 |
| original boxes | `top, height, left, width` from the running original |
| app boxes | the same boxes, scanned from the app's screenshot |
| result | pass (≤ 1 px), or fail |
| action | fixed in this phase, or the deviation number |

### Behaviour checklist entry

Lives in `checklists/behaviour.md`. Each entry has:
- the item number (contracts §6);
- the expected result and its source in the original;
- the automated tests;
- the browser result.

### Golden baseline

`test/goldens/<group>_<width>.png`. Each baseline is tied to Windows (research R7).

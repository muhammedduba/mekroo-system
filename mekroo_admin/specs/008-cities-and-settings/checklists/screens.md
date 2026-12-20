# Screens Checklist: Cities and Settings

**Purpose**: Unit tests for the requirements of the cities and settings screens (UI parity, table
layout, modal validation, behavior parity, motion, web feel)
**Created**: 2026-10-22
**Feature**: [spec.md](../spec.md)

**Ownership**: `[x]` means the reviewer found the requirement-quality criterion satisfied. It does
not mean the implementation is done. `/speckit-implement` reads these markers and does not change
them.

## Requirement Completeness

- [x] CHK001 Are all four table columns specified with their contents and controls? [Completeness, Spec §FR-003–FR-008]
- [x] CHK002 Are the panel, heading and table styles specified with values from the CSS? [Completeness, Spec §FR-001–FR-004]
- [x] CHK003 Is every settings block listed in order with its texts and styles? [Completeness, Spec §FR-014]
- [x] CHK004 Are all modal fields specified with required flags, limits, defaults and placeholders? [Completeness, Spec §US2, FR-011]
- [x] CHK005 Is the export behavior tied to the existing export (same file)? [Completeness, Spec §FR-016]

## Requirement Clarity

- [x] CHK006 Is the column width rule defined precisely enough to reproduce widths at any width (narrowest / widest contents and the sharing rule)? [Clarity, Spec §US4, FR-003; Research R2]
- [x] CHK007 Is "the field sits on the label's line when it fits" defined with a measurable condition? [Clarity, Spec §FR-007]
- [x] CHK008 Are the validation messages given verbatim, including the digit form of the limits? [Clarity, Spec §FR-012]
- [x] CHK009 Is "transfer minutes 0–60" defined unambiguously (arrows bounded, typing not clamped)? [Clarity, Spec §FR-015, Assumptions]
- [x] CHK010 Is "horizontal scroll inside the panel" defined (what scrolls, from which side, when)? [Clarity, Spec §US4, FR-001]

## Requirement Consistency

- [x] CHK011 Is the delete guard order consistent between the story, FR-010 and the edge cases (routes first, then last city)? [Consistency, Spec §US1, FR-010, Edge Cases]
- [x] CHK012 Are the modal frame and bubble consistent with phase 006 (same frame, same bubble, recorded deviation)? [Consistency, Spec §FR-011, D2]
- [x] CHK013 Are the coordinate ranges consistent between the table (clamp) and the modal (validation)? [Consistency, Spec §FR-007, FR-012]

## Acceptance Criteria Quality

- [x] CHK014 Can the layout criteria be verified objectively (measured values, 1 px tolerance)? [Measurability, Spec §SC-001; Contract]
- [x] CHK015 Do the acceptance scenarios state the expected value for each clamp and message? [Measurability, Spec §US1–US3]

## Scenario & Edge Case Coverage

- [x] CHK016 Are the empty-name, spaces-only name, bad number, out-of-range and multiple-invalid cases covered for the modal? [Coverage, Spec §US2]
- [x] CHK017 Are a city without routes, the current city deleted, one city with routes and many cities covered? [Edge Cases, Spec §Edge Cases]
- [x] CHK018 Is the behavior after "عرض المسارات" for a city without routes defined? [Edge Case, Spec §Edge Cases]
- [x] CHK019 Is the narrow-phone (360 px) arrangement defined? [Coverage, Spec §US4]

## Non-Functional Requirements

- [x] CHK020 Are motion requirements (row enter / exit, first-build stagger, reduced motion, 300 ms / 60 fps) specified? [NFR, Spec §FR-017, SC-004]
- [x] CHK021 Are keyboard, focus, cursor and screen-reader requirements specified, including column headers and RTL Tab order? [NFR, Spec §FR-018, SC-005]
- [x] CHK022 Are the unsaved-state and leave-warning requirements stated for every edit? [NFR, Spec §US1, Edge Cases]

## Dependencies & Assumptions

- [x] CHK023 Are the reused workspace events and earlier-phase pieces listed? [Dependency, Spec §Assumptions]
- [x] CHK024 Are deviations recorded with reasons? [Traceability, Spec §Deviations]

## Notes

- Reviewed 2026-10-22 under the standing authorization (memory: speckit-phase-autonomy). All items
  pass; none left open.

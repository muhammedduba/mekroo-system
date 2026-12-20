# Map Requirements Quality Checklist: Route Map

**Purpose**: Unit tests for the requirements of the shared map: drawing parity, the pointer rules, the camera, page interaction and feedback.
**Created**: 2026-10-22
**Feature**: [spec.md](../spec.md)

**Note**: Each item tests whether the requirements are complete, clear and consistent. It does not test the implementation. `[x]` means the reviewer accepted the requirement quality for that item.

## Requirement Completeness

- [x] CHK001 Are the tile source, tile size, filter and background all specified? [Completeness, Spec §FR-001]
- [x] CHK002 Are the line widths, colors, joins and caps specified, including the single-point case? [Completeness, Spec §FR-004]
- [x] CHK003 Are the pin and label dimensions, colors, fonts, shadows and placement specified? [Completeness, Spec §FR-005, §FR-006]
- [x] CHK004 Are all five overlays specified with position, style and texts? [Completeness, Spec §FR-007–FR-011]
- [x] CHK005 Are the three modes defined with their pin, click, hint and cursor behavior? [Completeness, Spec §FR-014–FR-017, User Story 3]

## Requirement Clarity

- [x] CHK006 Is the drag threshold quantified exactly (`|dx| + |dy| > 4`)? [Clarity, Spec §FR-013]
- [x] CHK007 Is it explicit which regions start a press and which never do? [Clarity, Spec §FR-012]
- [x] CHK008 Is the moment of `onAdd` (release) and its position specified? [Clarity, Spec §FR-016]
- [x] CHK009 Is "glide vs jump" defined with a measurable distance rule? [Clarity, Spec §FR-021]
- [x] CHK010 Is the label offset given as a number rather than "above the pin"? [Clarity, Spec §FR-006]

## Requirement Consistency

- [x] CHK011 Are the cursor rules consistent with the CSS (pins keep the move cursor in read-only mode)? [Consistency, Spec §FR-017]
- [x] CHK012 Do the re-center rules (city, focus, tool) agree on the target and zoom? [Consistency, Spec §FR-020]
- [x] CHK013 Is the phone-preview variant consistent with the original CSS (label and hint hidden; tools and attribution kept)? [Consistency, User Story 1]

## Acceptance Criteria Quality

- [x] CHK014 Can drawing parity be verified numerically (pin positions within 1 px)? [Measurability, Spec §SC-001]
- [x] CHK015 Is the pointer parity verifiable as an exhaustive set of sequences? [Measurability, Spec §SC-002]
- [x] CHK016 Are the performance criteria measurable (frames, durations)? [Measurability, Spec §SC-003, §SC-004]

## Scenario & Edge Case Coverage

- [x] CHK017 Are no-route, empty-route and one-point cases defined? [Coverage, Edge Cases]
- [x] CHK018 Are overlapping pins, off-screen pins and long names addressed? [Coverage, Edge Cases]
- [x] CHK019 Are drags leaving the map and cancelled pointers addressed? [Coverage, Edge Cases]
- [x] CHK020 Are resizes and city changes during a glide addressed? [Coverage, Edge Cases]

## Non-Functional Requirements

- [x] CHK021 Is the interaction with the surrounding page (wheel, touch scroll, keyboard arrows) specified? [Web feel, Spec §FR-018]
- [x] CHK022 Are keyboard access and accessible names defined for the controls? [Accessibility, Spec §FR-008]
- [x] CHK023 Are reduced-motion requirements defined for the camera? [Accessibility, Spec §FR-021]
- [x] CHK024 Is the external-service dependency (OSM tiles, policy) documented? [Dependency, Assumptions]

## Dependencies & Assumptions

- [x] CHK025 Is the split of responsibilities with the screens of phases 006–007 stated (inputs, callbacks, heights, camera hand-off)? [Dependency, Assumptions, Spec §FR-022]
- [x] CHK026 Are the input differences from the original (primary button only, valid tiles only) documented? [Assumption]
- [x] CHK027 Are visual or behavioral additions recorded as deviations? [Traceability, Deviations D1–D2]

## Notes

- Self-reviewed against spec.md and plan.md on 2026-10-22. All items pass.

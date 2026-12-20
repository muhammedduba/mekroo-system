# Routes Requirements Quality Checklist: Routes Screen

**Purpose**: Unit tests for the requirements of the routes screen: layout parity per width, rule parity, dialogs, motion and web feel.
**Created**: 2026-10-22
**Feature**: [spec.md](../spec.md)

**Note**: Each item tests whether the requirements are complete, clear and consistent. It does not test the implementation. `[x]` means the reviewer accepted the requirement quality for that item.

## Requirement Completeness

- [x] CHK001 Are the toolbar parts, their order and their per-width layout specified? [Completeness, Spec §FR-001–FR-004]
- [x] CHK002 Are the pane columns specified for every width band, including the ≥1550 cascade case? [Completeness, User Story 5, Contract]
- [x] CHK003 Are the route card contents, variants and selected state fully specified? [Completeness, Spec §FR-007]
- [x] CHK004 Are the bottom bar contents and visibility rules specified? [Completeness, Spec §FR-009]
- [x] CHK005 Are all summary parts specified in order, with their values? [Completeness, Spec §FR-011]
- [x] CHK006 Are both dialogs specified with sizes, fields, actions and close rules? [Completeness, Spec §FR-015–FR-018]

## Requirement Clarity

- [x] CHK007 Is the search rule exact (`"{name} {code}"`, case-sensitive contains)? [Clarity, Spec §FR-003]
- [x] CHK008 Are the point numbers and roles defined by a formula, including the one-point case? [Clarity, Spec §FR-012, Data Model]
- [x] CHK009 Is the route-creation result fully listed (fields, selection, search, add mode, screen)? [Clarity, Spec §FR-016]
- [x] CHK010 Is "pane height" defined (row stretch, summary cap with scroll)? [Clarity, Spec §FR-005, §FR-010]
- [x] CHK011 Is the strip card width at ≤650 defined? [Clarity, Research R5]

## Requirement Consistency

- [x] CHK012 Is the prompt-vs-CSS conflict at ≥1550 resolved in favor of the CSS and recorded? [Consistency, User Story 5, requirements.md notes]
- [x] CHK013 Do the selection rules agree between the list, the map, the bottom bar and the summary (the selection ignores the search)? [Consistency, Edge Cases]
- [x] CHK014 Are the backdrop click rules consistent with the original (preview closes, modal does not)? [Consistency, Spec §FR-016, §FR-017]

## Acceptance Criteria Quality

- [x] CHK015 Can the layout parity be measured per width? [Measurability, Spec §SC-001]
- [x] CHK016 Are the workflow outcomes measurable as one action each? [Measurability, Spec §SC-003]
- [x] CHK017 Are the motion timings bounded? [Measurability, Spec §SC-004]

## Scenario & Edge Case Coverage

- [x] CHK018 Are the empty city, the empty route and the no-selection states specified? [Coverage, Spec §FR-013, Edge Cases]
- [x] CHK019 Are long names, many routes and the selection filtered out by the search covered? [Coverage, Edge Cases]
- [x] CHK020 Are required-field, whitespace-name and max-length cases covered? [Coverage, User Story 3]
- [x] CHK021 Is the camera behavior across screens specified? [Coverage, Edge Cases, Key Entities]

## Non-Functional Requirements

- [x] CHK022 Are keyboard access, the focus trap and focus return defined for the dialogs and cards? [Accessibility, Spec §FR-018, §FR-021]
- [x] CHK023 Are the assistive-technology names and states defined (select, cards, dialogs)? [Accessibility, Spec §SC-005]
- [x] CHK024 Are reduced-motion requirements defined for the new motion? [Accessibility, Spec §SC-004]

## Dependencies & Assumptions

- [x] CHK025 Is the reliance on the existing workspace events and on phase 007 stated? [Dependency, Assumptions]
- [x] CHK026 Are all visual or behavioral additions recorded as deviations? [Traceability, Deviations D1–D5]

## Notes

- Self-reviewed against spec.md and plan.md on 2026-10-22. All items pass.

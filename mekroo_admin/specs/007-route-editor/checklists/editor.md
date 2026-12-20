# Editor Requirements Quality Checklist: Route Editor

**Purpose**: Unit tests for the requirements of the route editor: layout parity per width, rule parity, the colour picker, the point list, motion and web feel.
**Created**: 2026-10-22
**Feature**: [spec.md](../spec.md)

**Note**: Each item tests whether the requirements are complete, clear and consistent. It does not test the implementation. `[x]` means the reviewer accepted the requirement quality for that item.

## Requirement Completeness

- [x] CHK001 Are the toolbar parts and their ≤650 layout specified? [Completeness, Spec §FR-001]
- [x] CHK002 Are the pane columns specified for every width band, including the ≥1550 cascade case? [Completeness, User Story 4, Contract]
- [x] CHK003 Are the map minimum and area heights specified per width? [Completeness, Spec §FR-004, Contract]
- [x] CHK004 Are all form fields specified with their labels, order, row grouping and style? [Completeness, Spec §FR-006–FR-009]
- [x] CHK005 Are all parts of a point card specified (badge, name, delete, role, arrows, disclosure)? [Completeness, Spec §FR-012]
- [x] CHK006 Is the content of the open disclosure specified (fields and order)? [Completeness, Spec §FR-012]
- [x] CHK007 Is the no-route state specified for both panes? [Completeness, Spec §FR-018, Edge Cases]

## Requirement Clarity

- [x] CHK008 Are the clamps and steps of speed, latitude, longitude and stop given as exact ranges? [Clarity, Spec §FR-008, §FR-016]
- [x] CHK009 Are the badge, role and arrow rules defined by a formula, including one and two points? [Clarity, Spec §FR-013, §FR-014, Data Model]
- [x] CHK010 Is "move up" defined as an index increase, with the disabled ends? [Clarity, Spec §FR-014]
- [x] CHK011 Is the new point's name, stop and position defined? [Clarity, Spec §FR-019]
- [x] CHK012 Is the draft demotion threshold on point delete exact (2 points or fewer before)? [Clarity, Spec §FR-015]
- [x] CHK013 Is the colour field's look and the picker trigger defined (box, swatch insets, pointer and keys)? [Clarity, Spec §FR-008, Research R5]
- [x] CHK014 Are the spacing rules that differ from simple stacking (collapsing form margins, non-collapsing card margins) stated? [Clarity, Contract, Research R8]

## Requirement Consistency

- [x] CHK015 Is the prompt-vs-CSS conflict on the ≤1000 points grid resolved and recorded? [Consistency, Clarifications, User Story 4]
- [x] CHK016 Do the map area, bottom bar and preview requirements agree with phase 006? [Consistency, Spec §FR-004, Assumptions]
- [x] CHK017 Do the role labels agree with the routes summary (origin checked first)? [Consistency, Spec §FR-013]
- [x] CHK018 Do the status rules agree between the select (activation guard) and point delete (demotion)? [Consistency, Spec §FR-008, §FR-015]

## Acceptance Criteria Quality

- [x] CHK019 Is every user story given measurable acceptance scenarios? [Measurability, User Stories 1–4]
- [x] CHK020 Are the animation limits quantified (duration, fps, reduced motion)? [Measurability, Spec §SC-004]

## Scenario & Edge Case Coverage

- [x] CHK021 Are the no-points, one-point and two-point cases covered? [Coverage, Edge Cases]
- [x] CHK022 Are direct entry at `/routes/edit` and leaving with unsaved edits covered? [Coverage, Edge Cases]
- [x] CHK023 Is the behavior of focus and open disclosures during a reorder defined? [Coverage, Edge Cases, User Story 2]
- [x] CHK024 Is the picker behavior defined when the route changes or disappears? [Coverage, Edge Cases]
- [x] CHK025 Are the delete confirmation and its cancel path covered? [Coverage, User Story 1]

## Non-Functional Requirements

- [x] CHK026 Are cursors, hover, focus rings and keyboard activation required on every control? [Accessibility, Spec §FR-021]
- [x] CHK027 Are assistive-technology names and states defined (fields, arrows, disclosure, colour)? [Accessibility, Spec §SC-005]

## Dependencies & Assumptions

- [x] CHK028 Is the reliance on the existing workspace events, the confirm dialog and phase 006 pieces stated? [Dependency, Assumptions]
- [x] CHK029 Are all visual or behavioral additions recorded as deviations? [Traceability, Deviations D1–D3]

## Notes

- Self-reviewed against spec.md, plan.md and the contract on 2026-10-22. All items pass.

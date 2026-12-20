# Dashboard Requirements Quality Checklist: Dashboard

**Purpose**: Unit tests for the requirements of the dashboard: UI parity per breakpoint, number parity, motion, semantics and web feel.
**Created**: 2026-10-22
**Feature**: [spec.md](../spec.md)

**Note**: Each item tests whether the requirements are complete, clear and consistent. It does not test the implementation. `[x]` means the reviewer accepted the requirement quality for that item. `/speckit-implement` reads these markers but does not change them.

## Requirement Completeness

- [x] CHK001 Are all four stat cards specified with icon, tint, label, value formula and caption? [Completeness, Spec §FR-001, §FR-002]
- [x] CHK002 Are card measurements specified for every breakpoint band (default, ≤1200, ≤1000, ≤650)? [Completeness, Spec §FR-003]
- [x] CHK003 Are all four chart panels specified with title, subtitle, icon and order? [Completeness, Spec §FR-004, §FR-006, User Story 2]
- [x] CHK004 Are the bar row, track and fill measurements specified for both bar charts, including the differing column widths? [Completeness, Spec §FR-008, §FR-009]
- [x] CHK005 Are donut, center and legend sizes defined for each band, including the ≤1000 gap? [Completeness, Spec §FR-011, §FR-012]
- [x] CHK006 Are the overview metrics, their units and the button placement fully specified? [Completeness, Spec §FR-014–FR-016]
- [x] CHK007 Is the dashboard note specified (dot, text, spacing)? [Completeness, Spec §FR-017]

## Requirement Clarity

- [x] CHK008 Is each bar length defined by an exact formula, including the `max(1, …)` floor? [Clarity, Spec §FR-007, §FR-009]
- [x] CHK009 Is the duration ordering unambiguous for equal minutes? [Clarity, Spec §FR-009, Edge Cases]
- [x] CHK010 Is the average's special case (exactly "0" with no routes, otherwise one decimal) stated? [Clarity, Spec §FR-014]
- [x] CHK011 Are the donut's start angle and direction specified? [Clarity, Spec §FR-011]
- [x] CHK012 Is the gradient direction of the city bars specified independently of RTL? [Clarity, Spec §FR-008]
- [x] CHK013 Is "about one second" for the entrance bounded by a measurable criterion? [Clarity, Spec §SC-003]
- [x] CHK014 Is the count-up number format during animation specified (whole stays whole, one decimal stays one decimal)? [Clarity, Spec §FR-022]

## Requirement Consistency

- [x] CHK015 Do the minutes and km formulas match the ones already used by other screens? [Consistency, Spec §FR-009, Assumptions]
- [x] CHK016 Is the button's navigation consistent with sidebar navigation (address, history, transition)? [Consistency, Spec §FR-016, User Story 3]
- [x] CHK017 Are the empty-message styles consistent between the readiness and durations panels? [Consistency, Spec §FR-013]
- [x] CHK018 Do the demo-network values in the stories match the demo data assumptions? [Consistency, User Story 1, Assumptions]

## Acceptance Criteria Quality

- [x] CHK019 Can layout parity be objectively verified per breakpoint? [Measurability, Spec §SC-001]
- [x] CHK020 Is number parity verifiable against named prepared networks? [Measurability, Spec §SC-002]
- [x] CHK021 Is the navigation outcome measurable (one action, one history entry)? [Measurability, Spec §SC-005]

## Scenario & Edge Case Coverage

- [x] CHK022 Are zero states defined for no routes and for no cities separately? [Coverage, Edge Cases]
- [x] CHK023 Are overflow behaviors defined for long names, long codes, large numbers and many cities? [Coverage, Edge Cases, §SC-007]
- [x] CHK024 Is the behavior defined when data changes while the dashboard is open? [Coverage, Spec §FR-020, §FR-023]
- [x] CHK025 Is the behavior defined for leaving the dashboard mid-entrance and returning? [Coverage, Edge Cases]
- [x] CHK026 Is the minimum supported width defined? [Coverage, Edge Cases, §SC-007]

## Non-Functional Requirements

- [x] CHK027 Are reduced-motion requirements defined for every animated element? [Accessibility, Spec §FR-024]
- [x] CHK028 Are assistive-technology labels defined with exact strings, and with what is excluded inside the images? [Accessibility, Spec §FR-018]
- [x] CHK029 Is it specified that screen readers never read intermediate animated values? [Accessibility, User Story 4]
- [x] CHK030 Are keyboard, focus and hover requirements defined for the only action? [Web feel, User Story 3]
- [x] CHK031 Is a frame-rate target specified for the motion? [Performance, Spec §FR-025, §SC-004]

## Dependencies & Assumptions

- [x] CHK032 Is the dependency on the phase 003 address sync and phase 006 routes body stated? [Dependency, Assumptions]
- [x] CHK033 Is the speed-range assumption that keeps minutes finite documented? [Assumption, Assumptions]
- [x] CHK034 Is the motion addition recorded as a deviation with its reason? [Traceability, Deviations D1]

## Notes

- Self-reviewed against spec.md and plan.md on 2026-10-22. All items pass.
- The pixel values are delegated to [contracts/dashboard-ui.md](../contracts/dashboard-ui.md), which is cross-checked against `globals.css` lines 331–390, 830–836, 1036–1160 and 1237–1573.

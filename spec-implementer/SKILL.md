---
name: spec-implementer
description: Use when implementing a Spec-Driven Development specification from specs/todo or specs/inprogress in this repository. Moves specs through inprogress and done, implements only scoped behavior, and uses strict TDD against acceptance criteria.
---

# Spec Implementer

## Goal

Turn one active SDD specification into working, verified code. This skill owns the Allocation and Feedback parts of PPAF.

## Workflow

1. Select the spec:
   - If the user names a spec, use that spec.
   - Otherwise choose the lowest-priority file in `specs/todo`.
   - Move a selected todo spec to `specs/inprogress` before implementation.
2. Read the spec fully. Identify each unchecked acceptance criterion and the tests needed to prove it.
3. For each AC, follow strict TDD:
   - Red: write a failing test based strictly on the AC.
   - Green: write the minimum code needed to pass the test.
   - Refactor: clean up while keeping tests green.
4. Keep implementation scoped to the active spec. If the code or tests reveal the spec is wrong or incomplete, update the spec first or ask for architect clarification.
5. Run the relevant test suite and any focused checks needed for the changed surface.
6. When every AC is satisfied, check off the ACs in the spec, set metadata status to `Done`, and move the spec to `specs/done`.
7. Add `## Implementation Notes` only when there were deviations, important design decisions, test limitations, or follow-up work.

## Rules

- No code without an active spec.
- Tests come before implementation for each new behavior.
- Do not implement behavior that is not defined by the active spec.
- Do not silently guess around unclear requirements; clarify or return to spec architecture.
- Keep code, tests, and final notes aligned with the spec.
- **Test Naming Convention**: Test names must reference the spec-prefixed Acceptance Criterion they cover. Format: `test_S{NN}AC{X}_{descriptive_name}` or `it('S{NN}AC{X}: should ...')`. Example: for Spec 001, AC1 → `test_S01AC1_creates_calendar_event` or `it('S01AC1: should create a calendar event')`.


## Completion Checklist

- The active spec has moved from `specs/todo` to `specs/inprogress` to `specs/done`, unless it started in progress.
- All AC checkboxes are checked only after verification.
- Relevant tests pass, or any inability to run them is documented in the final response and implementation notes when appropriate.
- The final response names the spec implemented and the verification performed.

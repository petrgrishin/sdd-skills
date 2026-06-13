---
name: spec-architect
description: Use when turning a feature request, bug fix request, or design change into a structured Spec-Driven Development specification in this repository. Creates files in specs/todo from bundled templates using PPAF Planning and Prioritization; never implements code.
---

# Spec Architect

## Goal

Create a clear, testable SDD specification before implementation. This skill owns the Planning and Prioritization parts of PPAF.

## Workflow

1. Understand the request and inspect only the repository context needed to write a correct spec.
2. Classify the spec size:
   - S: small change; use `assets/templates/spec-s.md`; target a concise problem, solution, requirements, and about 5 acceptance criteria.
   - M: medium change; use `assets/templates/spec-m.md`; include a sequence diagram.
   - L: large change; use `assets/templates/spec-l.md`; include data model, sequence, and component-level diagrams when relevant.
3. Pick the priority number by scanning `specs/todo`, `specs/inprogress`, and `specs/done` for existing numeric prefixes. Use the next available four-digit number unless the user requested a specific priority.
4. Create `specs/todo/NNNN-kebab-case-title.md` from the matching template.
5. Fill every placeholder. Keep the template structure intact unless the selected size explicitly requires an additional diagram under an existing diagram section.
6. Ensure the metadata status is `Draft` and the effort matches the chosen size.

## Acceptance Criteria Rules

- Every requirement must be covered by at least one acceptance criterion.
- Each AC must be observable and testable.
- Prefer concrete behavior over implementation details.
- Avoid vague words like "properly", "better", or "support" unless they are made measurable.
- Keep unchecked AC checkboxes for implementers to complete.
- **AC Naming Convention**: Each Acceptance Criterion must be prefixed with the spec number. For Spec 001 use `S01AC1`, `S01AC2`, etc. For Spec 012 use `S12AC1`, `S12AC2`, etc. The prefix format is `S{NN}` where `{NN}` is the zero-padded spec number (without leading zeros for numbers ≥ 10, e.g., Spec 010 → `S10AC1`).


## Boundaries

- Do not write implementation code.
- Do not move specs to `specs/inprogress` or `specs/done`.
- If requirements are missing or contradictory, ask a focused question or write the uncertainty into the spec as an explicit open decision.
- Do not invent a custom spec structure when a template exists.

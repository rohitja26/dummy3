# Gate-03: Architecture

## Purpose
Ensure the implementation plan strictly adheres to global architectural governance.

## Required Commands
`/analyze`

## Inputs
- Implementation Plan
- Architecture Review

## Dependencies
- `Gate-02-Planning.md`
- `context/*`

## Required Documents
- `ERP-Master-Blueprint.md`
- `ADRs`
- `LLD`
- `Database-Design`

## Required Outputs
- Approved `Architecture-Review.md`

## Validation Rules
1. Validate against ERP Blueprint.
2. Validate ADR compliance.
3. Validate LLD alignment.
4. Validate Database Design alignment.
5. Validate Clean Architecture boundaries.
6. Validate CQRS standards (if applicable).
7. Validate Coding Standards.

## Pass Criteria
- 100% compliance with `context/` governance.

## Fail Criteria
- Plan violates Clean Architecture or introduces unapproved patterns.

## Blocking Conditions
- Missing ADRs for novel technical approaches.

## Definition of Ready
- [ ] Planning is fully complete.

## Definition of Done
- [ ] Gate-03 passed.

## Next Gate
`Gate-04-Implementation.md`

## Examples
- **Pass:** Database interactions isolated in Repository layer.
- **Fail:** Plan suggests executing SQL directly from the Controller.

# Gate-06: Verification

## Purpose
Ensure that what was built exactly matches what was planned, and that the DevOS state is perfectly synchronized.

## Required Commands
`/verify`, `/audit`

## Inputs
- Testing Report
- Implementation Plan

## Dependencies
- `Gate-05-Testing.md`

## Required Documents
- `Verification-Checklist.md`

## Required Outputs
- Completed Checklists

## Validation Rules
1. Validate against Requirements.
2. Validate against Implementation Plan.
3. Validate against Architecture Rules.
4. Validate Documentation is updated.
5. Validate Tracker Updates.
6. Validate Manifest Updates.

## Pass Criteria
- Business logic and architectural logic are fully verifiable and tracked.

## Fail Criteria
- Discrepancy between code and requirements.

## Blocking Conditions
- Missing tracking updates.

## Definition of Ready
- [ ] Testing is 100% green.

## Definition of Done
- [ ] Gate-06 passed.

## Next Gate
`Gate-07-Signoff.md`

## Examples
- **Pass:** Tracker shows Phase 01 complete, requirements met.
- **Fail:** Manifest not updated to reflect new phase status.

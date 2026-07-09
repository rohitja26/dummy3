# /review

## Purpose
Perform architectural review of the proposed implementation plan.

## Git Pre-flight
- [ ] Current branch matches the Development Manifest.
- [ ] Parent branch exists.
- [ ] Merge target is valid.
- [ ] Working tree is clean (unless explicitly allowed).
- [ ] Current phase is valid for this branch.
- [ ] Repository state is synchronized with the Manifest.
- [ ] Required dependencies are merged.
*If any check fails, execution must stop immediately.*
## When To Use
After `/plan` generates the initial implementation strategy.

## Required Quality Gate
- Gate-02-Planning.md

## Preconditions
- Implementation Plan exists.
- Governance documents exist.

## Inputs
- Implementation Plan
- ERP Blueprint
- LLD (Low-Level Design)
- HLD (High-Level Design)
- ADRs (Architecture Decision Records)

## Dependencies
- `context/*`

## Execution Rules
- Must compare the Implementation Plan against the ERP Blueprint, LLD, HLD, and ADRs.
- Identify any deviations, violations, or missing patterns.
- No implementation or code generation is allowed.

## Expected Outputs
- `Architecture-Review.md`

## Files Allowed To Modify
- `development/Features/*/Planning/Architecture-Review.md`

## Files Forbidden To Modify
- `src/*`
- `context/*`
- `tests/*`

## Validation Checklist
- [ ] Plan complies with ERP Blueprint.
- [ ] Clean Architecture boundaries are respected.
- [ ] CQRS patterns are enforced (if applicable).

## Definition of Ready
- [ ] Implementation Plan is complete.
- [ ] Governance context is available.

## Definition of Done
- [ ] `Architecture-Review.md` is finalized and approved.

## Failure Conditions
- Implementation plan contradicts established governance.

## Tracker Updates
- Mark Review Phase as complete in `Submodule-Tracker.md`.

## Manifest Updates
- Update Next Command to `/analyze`.

## History Updates
- Append review results to `History.md`.

## Next Command
`/analyze`

## Related Commands
- `/plan`
- `/audit`

## Example Invocation
`/review`

## Notes
If the review fails, you must loop back to `/plan` to correct the implementation strategy.


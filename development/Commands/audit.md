# /audit

## Purpose
Perform independent governance audit of the completed feature/submodule.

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
Prior to formal signoff and merging.

## Required Quality Gate
- Gate-06-Verification.md

## Preconditions
- Code is implemented, verified, tested, and documented.

## Inputs
- Entire Submodule Implementation
- Global Governance

## Dependencies
- `development/Standards/*`
- `context/*`

## Execution Rules
- Check Architecture adherence.
- Check Documentation synchronization.
- Check for Repository Drift.
- Verify CQRS implementation rules.
- Verify Security constraints.
- Verify Testing coverage.
- Verify Branching compliance.

## Expected Outputs
- Audit Report

## Files Allowed To Modify
- `development/Features/*/Execution/History.md`

## Files Forbidden To Modify
- `src/*`
- `context/*`
- `development/Templates/*`

## Validation Checklist
- [ ] Audit touches every governance dimension.
- [ ] Findings are objective.

## Definition of Ready
- [ ] `/docs` is complete.

## Definition of Done
- [ ] Audit Report is generated with a formal recommendation.

## Failure Conditions
- Critical security or architectural violations found.

## Tracker Updates
- Log audit event.

## Manifest Updates
- Update Next Command to `/signoff` (or `/implement` if audit fails).

## History Updates
- Append audit summary to `History.md`.

## Next Command
`/signoff`

## Related Commands
- `/review`
- `/verify`

## Example Invocation
`/audit`

## Notes
The audit must remain completely objective and independent of the implementation process.


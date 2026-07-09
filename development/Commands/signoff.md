# /signoff

## Purpose
Generate formal signoff for the completed execution.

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
After a successful independent `/audit`.

## Required Quality Gate
- Gate-07-Signoff.md

## Preconditions
- Audit passed.
- Tests passed.
- Documentation synced.

## Inputs
- Audit Report
- Testing Report
- Sync logs

## Dependencies
- `development/AI-CONSTITUTION.md`

## Execution Rules
- Must comprehensively verify Definition of Done, Audit, Tests, Documentation, and Architecture adherence.
- Produce a permanent, timestamped signoff record.

## Expected Outputs
- Signoff Report

## Files Allowed To Modify
- `development/Features/*/Execution/Signoff.md`

## Files Forbidden To Modify
- `src/*`
- `tests/*`
- `context/*`

## Validation Checklist
- [ ] All previous phases are fully complete and validated.

## Definition of Ready
- [ ] `/audit` command produced a passing recommendation.

## Definition of Done
- [ ] Signoff Report is generated.

## Failure Conditions
- Missing verification artifacts.

## Tracker Updates
- Mark feature/submodule as signed off.

## Manifest Updates
- Update Next Command to `/merge`.

## History Updates
- Append signoff event to `History.md`.

## Next Command
`/merge`

## Related Commands
- `/audit`
- `/release`

## Example Invocation
`/signoff`

## Notes
Signoff is the final gate before repository integration.


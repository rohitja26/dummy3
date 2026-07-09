# /verify

## Purpose
Verify implementation against requirements and architecture.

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
After `/implement` has completed a phase or submodule.

## Required Quality Gate
- Gate-06-Verification.md

## Preconditions
- Implementation phase complete.

## Inputs
- Requirements
- Implementation code
- Architecture

## Dependencies
- `development/Templates/Verification/`

## Execution Rules
- Compare Requirements against Implementation.
- Compare Architecture against Implementation.
- Apply Validation Rules.
- Evaluate Definition of Done.
- No code generation unless fixing specific identified defects from the verification phase.

## Expected Outputs
- `Verification-Checklist.md` completed.

## Files Allowed To Modify
- `development/Features/*/Verification/Verification-Checklist.md`
- `src/*` (only if bug fixing required by verification)

## Files Forbidden To Modify
- `context/*`
- `development/Features/*/Planning/*`

## Validation Checklist
- [ ] Implementation satisfies all business requirements.
- [ ] Implementation satisfies all architectural constraints.

## Definition of Ready
- [ ] Implementation phase is complete.

## Definition of Done
- [ ] Verification checklist is fully checked.

## Failure Conditions
- Code violates architectural invariants.
- Business requirements are unmet.

## Tracker Updates
- Update `Submodule-Tracker.md` verification status.

## Manifest Updates
- Update Next Command to `/test`.

## History Updates
- Append verification status to `History.md`.

## Next Command
`/test`

## Related Commands
- `/implement`
- `/signoff`

## Example Invocation
`/verify`

## Notes
Verification acts as a strict gating mechanism before automated testing.


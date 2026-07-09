# /test

## Purpose
Run testing workflow to ensure codebase stability.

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
After `/verify` is complete.

## Required Quality Gate
- Gate-05-Testing.md

## Preconditions
- Code compiles.
- Verification checklist passed.

## Inputs
- Source code
- Tests

## Dependencies
- `tests/*`

## Execution Rules
- Execute Unit Tests.
- Execute Integration Tests.
- Ensure Compilation.
- Perform Migration Verification.
- Run Regression suite.
- Calculate Coverage.

## Expected Outputs
- Testing Report (or completed Testing Checklist).

## Files Allowed To Modify
- `development/Features/*/Verification/Testing-Checklist.md`

## Files Forbidden To Modify
- `src/*`
- `context/*`

## Validation Checklist
- [ ] All tests pass.
- [ ] Coverage meets project minimums.

## Definition of Ready
- [ ] Verification is complete.

## Definition of Done
- [ ] Testing Report/Checklist is generated and 100% successful.

## Failure Conditions
- Build fails.
- Tests fail.
- Migrations fail.

## Tracker Updates
- Update `Submodule-Tracker.md` testing status.

## Manifest Updates
- Update Next Command to `/docs`.

## History Updates
- Append testing results to `History.md`.

## Next Command
`/docs`

## Related Commands
- `/verify`
- `/merge`

## Example Invocation
`/test`

## Notes
Do not proceed to `/docs` if any tests are failing.


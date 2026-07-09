# /merge

## Purpose
Prepare repository merge.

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
After `/signoff` is complete.

## Required Quality Gate
- Gate-08-Merge.md

## Preconditions
- Feature signed off.
- `Branch.md` strategy is documented.

## Inputs
- Signoff Report
- Source Control status

## Dependencies
- `development/Standards/Merge-Standards.md`

## Execution Rules
- Validate Working Tree is clean.
- Validate Build succeeds.
- Validate Tests pass on target branch.
- Validate Branch Strategy compliance.
- Confirm Merge Target is correct.
- Check Conflict Status.

## Expected Outputs
- Merge Authorization

## Files Allowed To Modify
- `development/Features/*/Verification/Merge-Checklist.md`

## Files Forbidden To Modify
- `src/*`
- `context/*`

## Validation Checklist
- [ ] No merge conflicts exist.
- [ ] Target branch matches the plan.

## Definition of Ready
- [ ] Signoff exists.

## Definition of Done
- [ ] Merge Authorization is granted (or merge is executed per standards).

## Failure Conditions
- Merge conflicts detected.
- Build fails on target.

## Tracker Updates
- Update state to Merging.

## Manifest Updates
- Update Next Command to `/release`.

## History Updates
- Record merge status.

## Next Command
`/release`

## Related Commands
- `/signoff`
- `/cleanup`

## Example Invocation
`/merge`

## Notes
Never merge bypassing PR workflows or established DevOps gates.


# /cleanup

## Purpose
Repository housekeeping.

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
After `/release` or when abandoning an implementation branch.

## Required Quality Gate
- Gate-09-Release.md

## Preconditions
- Release is complete (or task aborted).

## Inputs
- Current Trackers
- Current Manifest

## Dependencies
- `Development-Manifest.md`

## Execution Rules
- Archive completed phases.
- Mark branch complete in git.
- Perform Tracker and Manifest cleanup.
- Reset the Manifest for the next feature.

## Expected Outputs
- Repository Ready Report

## Files Allowed To Modify
- `development/Development-Manifest.md`
- `development/Features/*/Execution/*`

## Files Forbidden To Modify
- `src/*`
- `context/*`

## Validation Checklist
- [ ] Dead branches identified/removed.
- [ ] AI state is wiped clean for next task.

## Definition of Ready
- [ ] Release finished.

## Definition of Done
- [ ] Manifest shows system is idle and ready for new instructions.

## Failure Conditions
- None

## Tracker Updates
- Final roll-up complete.

## Manifest Updates
- Reset Active Feature/Module/Phase to None (Idle).
- Update Next Command to `/sync`.

## History Updates
- Archival recorded.

## Next Command
`/sync`

## Related Commands
- `/release`
- `/bootstrap`

## Example Invocation
`/cleanup`

## Notes
A clean repository prevents phantom state from bleeding into future AI sessions.


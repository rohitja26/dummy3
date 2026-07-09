# /implement

## Purpose
Execute ONLY the active phase implementation.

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
After Gap Analysis is complete and the active phase is explicitly defined in the manifest.

## Required Quality Gate
- Gate-04-Implementation.md

## Preconditions
- Target branch is active.
- Gap Analysis is complete.
- `Development-Manifest.md` points to an active phase document.

## Inputs
- Active `Phase-XX.md`
- `Gap-Analysis.md`

## Dependencies
- `development/Templates/Execution/`

## Execution Rules
- Must never execute multiple phases.
- Must only modify files explicitly listed inside the active Phase document.
- Must stop immediately when Definition of Ready fails.

## Expected Outputs
- Production code
- Tracker updates
- Manifest update

## Files Allowed To Modify
- `src/*` (only those specified in Phase)
- `tests/*` (only those specified in Phase)
- `development/Features/*/Execution/Phase-XX.md`
- `development/Features/*/Execution/Submodule-Tracker.md`
- `development/Development-Manifest.md`

## Files Forbidden To Modify
- Any file not explicitly listed in the active phase.
- `context/*`

## Validation Checklist
- [ ] Code compiles.
- [ ] All checklists within the Phase document are checked.

## Definition of Ready
- [ ] Inputs are fully defined.
- [ ] Active Phase is explicitly assigned.

## Definition of Done
- [ ] Code is generated.
- [ ] Trackers are updated.

## Failure Conditions
- Definition of Ready fails.
- Phase requires an undocumented architectural decision.

## Tracker Updates
- Mark active Phase as complete in `Submodule-Tracker.md`.

## Manifest Updates
- Update Next Command to `/verify` (or `/implement` if phases remain).

## History Updates
- Append phase completion to `History.md`.

## Next Command
`/verify`

## Related Commands
- `/analyze`
- `/test`

## Example Invocation
`/implement`

## Notes
Implementation is strictly mechanical. If logic is missing, halt and return to `/plan`.


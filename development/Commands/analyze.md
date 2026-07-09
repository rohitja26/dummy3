# /analyze

## Purpose
Analyze repository state to determine the delta between current implementation and the plan.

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
After `/review` approves the plan and before `/implement` begins.

## Required Quality Gate
- Gate-03-Architecture.md

## Preconditions
- Architecture Review is approved.
- Target branch is active.

## Inputs
- Architecture Review
- Source Code (`src/`)

## Dependencies
- None

## Execution Rules
- Determine existing implementation.
- Determine missing implementation.
- Identify documentation drift.
- Identify duplicate logic.
- Identify required files.
- Produce risk assessment.

## Expected Outputs
- `Gap-Analysis.md`

## Files Allowed To Modify
- `development/Features/*/Planning/Gap-Analysis.md`

## Files Forbidden To Modify
- `src/*`
- `tests/*`

## Validation Checklist
- [ ] Missing components accurately identified.
- [ ] Duplicate logic flagged.

## Definition of Ready
- [ ] `Architecture-Review.md` is complete.

## Definition of Done
- [ ] `Gap-Analysis.md` is complete.

## Failure Conditions
- Unable to parse source code context.

## Tracker Updates
- Mark Analysis Phase as complete in `Submodule-Tracker.md`.

## Manifest Updates
- Update Next Command to `/implement`.

## History Updates
- Append analysis completion to `History.md`.

## Next Command
`/implement`

## Related Commands
- `/plan`
- `/verify`

## Example Invocation
`/analyze`

## Notes
The Gap Analysis acts as the concrete manifest of exactly what files `/implement` will touch.


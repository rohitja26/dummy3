# /plan

## Purpose
Create implementation planning documents.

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
After bootstrapping a new feature, module, or phase that lacks execution instructions.

## Required Quality Gate
- Gate-01-Repository-Ready.md

## Preconditions
- Bootstrapped successfully.
- Upstream requirements are defined.

## Inputs
- Requirements
- Architecture
- Gap Analysis

## Dependencies
- `Development-Manifest.md`
- `Templates/Planning/`

## Execution Rules
- Break down work into distinct, granular phases.
- Identify risks and branching strategies.

## Expected Outputs
- Implementation Plan
- Phase documents
- Dependencies list
- Branch Plan
- Risk Assessment

## Files Allowed To Modify
- `development/Features/*/Planning/*`

## Files Forbidden To Modify
- `src/*`
- `tests/*`
- `context/*`

## Validation Checklist
- [ ] Plan aligns with requirements.
- [ ] Phases are atomic and executable.

## Definition of Ready
- [ ] Upstream governance and business requirements are available.

## Definition of Done
- [ ] `Implementation-Plan.md` is populated.
- [ ] Phase documents are generated.

## Failure Conditions
- Missing requirements.
- Ambiguous architectural boundaries.

## Tracker Updates
- Initialize `Submodule-Tracker.md`.

## Manifest Updates
- Update Next Command to `/review`.

## History Updates
- Append planning initialization to `History.md`.

## Next Command
`/review`

## Related Commands
- `/bootstrap`
- `/analyze`

## Example Invocation
`/plan`

## Notes
Plans must strictly adhere to the AI Constitution and never invent undocumented architecture.


# /sync

## Purpose
Synchronize documentation with implementation globally.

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
As a final health check post-cleanup, or as a standalone command to resolve repository drift.

## Required Quality Gate
- None

## Preconditions
- Repository is in an idle or stable state.

## Inputs
- Source Code
- Governance
- Architecture
- Documentation
- Trackers
- Manifest

## Dependencies
- `AI-CONSTITUTION.md`

## Execution Rules
- Detect Documentation Drift.
- Detect Repository Drift.
- Detect Architecture Drift.
- Synchronize discrepancies where safe, or flag for manual review.

## Expected Outputs
- Synchronization Report

## Files Allowed To Modify
- `context/*` (only minor syncs)
- `docs/*`
- `development/Dashboards/*`

## Files Forbidden To Modify
- `src/*`

## Validation Checklist
- [ ] Global state is unified.

## Definition of Ready
- [ ] Cleanup is complete.

## Definition of Done
- [ ] Sync Report is generated and clean.

## Failure Conditions
- Massive, unresolvable drift detected.

## Tracker Updates
- None

## Manifest Updates
- Update Next Command to `None`.

## History Updates
- None

## Next Command
None (Execution Complete)

## Related Commands
- `/docs`
- `/audit`

## Example Invocation
`/sync`

## Notes
Sync is the ultimate safeguard ensuring the single source of truth remains pristine.


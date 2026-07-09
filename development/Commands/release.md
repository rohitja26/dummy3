# /release

## Purpose
Prepare release.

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
After successful merge into a protected branch (`main` or equivalent).

## Required Quality Gate
- Gate-09-Release.md

## Preconditions
- Code merged.
- Tests passing on `main`.

## Inputs
- Merged code
- Commit history

## Dependencies
- `development/Standards/Release-Standards.md`

## Execution Rules
- Update CHANGELOG.
- Update Epic Progress.
- Update Manifest.
- Update History.
- Update Repository Dashboard.
- Increment Version Numbers where appropriate.

## Expected Outputs
- Updated Changelog and Dashboards.

## Files Allowed To Modify
- `CHANGELOG.md`
- `development/Dashboards/Repository-Dashboard.md`
- `development/Development-Manifest.md`

## Files Forbidden To Modify
- `src/*`

## Validation Checklist
- [ ] Versioning follows semver.
- [ ] All trackers accurately reflect release.

## Definition of Ready
- [ ] Merge completed.

## Definition of Done
- [ ] Release artifacts updated.

## Failure Conditions
- Version collision.

## Tracker Updates
- Feature marked Released.

## Manifest Updates
- Update Next Command to `/cleanup`.

## History Updates
- Record release version.

## Next Command
`/cleanup`

## Related Commands
- `/merge`
- `/docs`

## Example Invocation
`/release`

## Notes
Release notes must be derived deterministically from the completed Phase documents.


# Workflow: Hotfix

## Purpose
An emergency pipeline bypassing traditional planning constraints to rapidly deploy critical fixes directly to the release environment.

## Scope
Emergency production patching.

## Prerequisites
- Critical production defect confirmed.

## Dependencies
- DevOS Command System

## Commands Executed (In Order)
1. `Commands/bootstrap.md`
2. `Commands/implement.md`
3. `Commands/verify.md`
4. `Commands/test.md`
5. `Commands/merge.md`
6. `Commands/release.md`

## Quality Gates Enforced
- `Gate 01, 04, 05, 06, 08, 09`

## Inputs
- Critical Defect Report

## Outputs
- Released Hotfix patch.
- Incremented patch version.

## Runtime Updates
- Set `Current Status` to `Emergency Hotfix`.

## Tracker Updates
- Bypass standard trackers, update Dashboard directly.

## Manifest Updates
- Force state to `Release`.

## Rollback Strategy
- Revert commit on `main` immediately.

## Failure Conditions
- Hotfix fails regression tests.

## Success Conditions
- Production patched and version bumped.

## Definition of Ready
- [ ] Emergency authorization granted.

## Definition of Done
- [ ] Hotfix is released and live.

## Next Workflow
`Workflow-Documentation.md` (to sync emergency changes retroactively)

## Related Workflows
- `Workflow-Bugfix.md`
- `Workflow-Release.md`

## Example Invocation
"Execute Workflow-Hotfix for the memory leak."

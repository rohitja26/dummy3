# Gate-08: Merge

## Purpose
Ensure the repository branch is safe to integrate into the main trunk.

## Required Commands
`/merge`

## Inputs
- Signoff Report
- Git status

## Dependencies
- `Gate-07-Signoff.md`

## Required Documents
- `Branch.md`
- `Merge-Checklist.md`

## Required Outputs
- Merge Authorization

## Validation Rules
1. Validate Working Tree Clean.
2. Validate Branch Strategy compliance.
3. Validate Build Green on target.
4. Validate Tests Green on target.
5. Validate Merge Target matches plan.
6. Validate PR Ready (if applicable).

## Pass Criteria
- Zero merge conflicts; target branch pipelines pass.

## Fail Criteria
- Merge conflicts or pipeline failures on target.

## Blocking Conditions
- Upstream branch out of date.

## Definition of Ready
- [ ] Signoff is complete.

## Definition of Done
- [ ] Gate-08 passed.

## Next Gate
`Gate-09-Release.md`

## Examples
- **Pass:** Branch rebased cleanly onto `main`.
- **Fail:** Fast-forward not possible, conflicts exist.

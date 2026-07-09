# Workflow: Verify Existing Module

## Purpose
A truncated pipeline designed solely to verify the integrity, testing coverage, and architectural compliance of an existing module without generating new feature code.

## Scope
Read-only validation of existing repository components.

## Prerequisites
- Module exists in the repository.

## Dependencies
- DevOS Command System
- `context/*`

## Commands Executed (In Order)
1. `Commands/bootstrap.md`
2. `Commands/verify.md`
3. `Commands/test.md`
4. `Commands/audit.md`
5. `Commands/signoff.md`

## Quality Gates Enforced
- `Gate 01, 05, 06, 07`

## Inputs
- Target source code
- Target tracking documents

## Outputs
- Formal Signoff Report
- Audit Report

## Runtime Updates
- Sets `Current Phase` to `Verification`.

## Tracker Updates
- Updates Submodule Tracker verification status.

## Manifest Updates
- Sets active command sequence.

## Rollback Strategy
- None required (read-only execution).

## Failure Conditions
- Module violates architecture invariants.
- Tests fail.

## Success Conditions
- Module receives independent audit signoff.

## Definition of Ready
- [ ] Target module defined.

## Definition of Done
- [ ] Signoff.md generated.

## Next Workflow
None

## Related Workflows
- `Workflow-Architecture-Review.md`

## Example Invocation
"Execute Workflow-Verify-Module on the parent-management feature."

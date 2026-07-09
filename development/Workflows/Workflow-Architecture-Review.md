# Workflow: Architecture Review

## Purpose
A planning-centric pipeline used to evaluate and audit a proposed implementation plan against the ERP Blueprint before allowing any code execution.

## Scope
Pre-implementation planning and gap analysis.

## Prerequisites
- Feature requirements are written.
- Initial planning drafts exist.

## Dependencies
- DevOS Command System
- `context/ERP-Master-Blueprint.md`

## Commands Executed (In Order)
1. `Commands/bootstrap.md`
2. `Commands/review.md`
3. `Commands/analyze.md`
4. `Commands/audit.md`

## Quality Gates Enforced
- `Gate 01, 02, 03`

## Inputs
- Implementation Plan

## Outputs
- Architecture Review Document
- Gap Analysis

## Runtime Updates
- Advances state through Planning phases.

## Tracker Updates
- Mark planning as 100%.

## Manifest Updates
- Halts before Implementation state.

## Rollback Strategy
- Revise implementation plan and re-run workflow.

## Failure Conditions
- Implementation plan contradicts the AI Constitution or Blueprint.

## Success Conditions
- Gap analysis generated and architecture approved.

## Definition of Ready
- [ ] Requirements exist.

## Definition of Done
- [ ] Audit is complete and signed off.

## Next Workflow
`Workflow-Implement-Module.md`

## Related Workflows
- `Workflow-Implement-Module.md`

## Example Invocation
"Execute Workflow-Architecture-Review for the reporting engine plan."

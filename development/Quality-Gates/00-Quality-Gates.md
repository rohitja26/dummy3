# DevOS Quality Gate Framework

## Purpose
Quality Gates are the mandatory enforcement mechanism of DevOS. A command must NEVER execute unless every required gate passes. This framework determines whether execution may proceed by explicitly evaluating the repository state.

## Gate Dependency Diagram (The Pipeline)
`Gate-01-Repository-Ready`
↓
`Gate-02-Planning`
↓
`Gate-03-Architecture`
↓
`Gate-04-Implementation`
↓
`Gate-05-Testing`
↓
`Gate-06-Verification`
↓
`Gate-07-Signoff`
↓
`Gate-08-Merge`
↓
`Gate-09-Release`

*No gate may be skipped. Execution halts immediately if a gate fails.*

## Command-to-Gate Mapping
Every DevOS command triggers a specific gate validation before execution:
- `/bootstrap` → `Gate-01-Repository-Ready`
- `/plan` → `Gate-01-Repository-Ready` (and setup for 02)
- `/review` → `Gate-02-Planning`
- `/analyze` → `Gate-03-Architecture`
- `/implement` → `Gate-04-Implementation`
- `/test` → `Gate-05-Testing` (Tests are the gate to docs)
- `/verify` → `Gate-06-Verification`
- `/audit` → `Gate-06-Verification`
- `/signoff` → `Gate-07-Signoff`
- `/merge` → `Gate-08-Merge`
- `/release` → `Gate-09-Release`

## Repository Enforcement Rules
1. **Implicit Halt:** If a command lacks a declared Quality Gate, execution must halt.
2. **Atomic Failure:** If a gate fails, the command fails. AI must log the failure to `History.md` and stop.
3. **No Bypassing:** Governance overrides cannot bypass Quality Gates. The gate itself must be updated if the architecture changes.

## Validation Matrix
| Gate | Primary Target | Key Validation |
|---|---|---|
| Gate-01 | Runtime | Cleanliness, Tracker presence |
| Gate-02 | Planning | Scope, Requirements, Gap Analysis |
| Gate-03 | Architecture | LLD, HLD, Clean Architecture |
| Gate-04 | Implementation | DoR, Branch, Phase definitions |
| Gate-05 | Testing | Coverage, Builds, Integrations |
| Gate-06 | Verification | Trackers, Manifest, Documentation |
| Gate-07 | Signoff | Audit passing, Verification complete |
| Gate-08 | Merge | PR checks, Branch Strategy |
| Gate-09 | Release | Changelogs, Dashboards, Versions |

## Failure Matrix
| Failure Type | Required Action |
|---|---|
| Missing Inputs | Request inputs from user |
| Compilation Error | Drop back to Implementation phase |
| Architecture Violation | Halt execution, request review |
| Tracker Desync | Run `/sync` or `/cleanup` |

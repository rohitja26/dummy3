# DevOS Workflow Engine Specification

## 1. Workflow Engine Overview
The Workflow Engine is the orchestration layer of DevOS. While commands execute atomic operations (e.g., `/implement`, `/verify`), workflows orchestrate these commands into deterministic, end-to-end execution pipelines representing the full lifecycle of a business process. The Engine prevents manual sequencing errors, enforces Quality Gates, and guarantees automatic updates to the Runtime State and Trackers.

## 2. Workflow Index
| Workflow Name | Purpose | Commands | Quality Gates | Inputs | Outputs | Expected Duration |
|---|---|---|---|---|---|---|
| `Workflow-Implement-Module` | Canonical implementation | `/bootstrap` → ... → `/cleanup` | Gates 01-09 | Requirements, ERP Blueprint | Implemented Module | Long |
| `Workflow-Verify-Module` | Verification of existing logic | `/bootstrap` → `/verify` → `/test` → `/audit` → `/signoff` | Gates 01, 05, 06, 07 | Source Code | Signoff Report | Medium |
| `Workflow-Documentation` | Syncing docs without code changes | `/bootstrap` → `/docs` → `/audit` → `/cleanup` | Gates 01, 06, 07 | Source Code, Trackers | Updated Context | Short |
| `Workflow-Architecture-Review` | Pre-implementation plan check | `/bootstrap` → `/review` → `/analyze` → `/audit` | Gates 01, 02, 03 | Impl. Plan | Architecture Review | Short |
| `Workflow-Bugfix` | Patching defective logic | `/bootstrap` → `/analyze` → `/implement` → `/verify` → `/test` → `/merge` → `/cleanup` | Gates 01, 03, 04, 05, 06, 08 | Bug Report | Merged Fix | Medium |
| `Workflow-Hotfix` | Emergency patching | `/bootstrap` → `/implement` → `/verify` → `/test` → `/merge` → `/release` | Gates 01, 04, 05, 06, 08, 09 | Critical Bug Report | Released Hotfix | Urgent |
| `Workflow-Release` | Cutting a formal version | `/bootstrap` → `/verify` → `/test` → `/signoff` → `/merge` → `/release` → `/cleanup` | Gates 01, 05, 06, 07, 08, 09 | Verified Code | Release Tag | Short |

## 3. Workflow State Machine
Workflows operate as state machines enforcing legal progression.

### Legal Transitions
`Planning` ↓ `Implementation` ↓ `Verification` ↓ `Testing` ↓ `Merge` ↓ `Release`

### Illegal Transitions
- `Planning` ↓ `Testing` (Code must be implemented first)
- `Implementation` ↓ `Merge` (Must pass Verification and Testing)
- `Testing` ↓ `Implementation` (Must revert to Planning/Analyze to re-execute)

## 4. Command Mapping Matrix
Workflows NEVER duplicate command logic. They orchestrate by explicitly pointing to `development/Commands/[command].md`.
- `Workflow-Implement-Module` executes all 13 core commands in sequence.
- `Workflow-Hotfix` bypasses `/plan` and `/review` for speed, relying solely on `/implement` and `/test`.

## 5. Runtime Mapping Matrix
Every workflow automatically updates:
1. `Runtime-State.md` (Current Phase, Current Status, Current Blockers)
2. `Development-Manifest.md`
3. `Repository-Dashboard.md`
4. Trackers (`Submodule-Tracker.md`, `Feature-Tracker.md`)
5. History (`History.md`)

## 6. Quality Gate Mapping Matrix
Workflows map to Quality Gates implicitly via the commands they orchestrate.
- If a workflow orchestrates `/test`, `Gate-05-Testing.md` is strictly enforced.
- Execution halts instantly if any command's gate fails during the workflow pipeline.

## 7. Failure Recovery Guide
If a workflow encounters a failure or blockade:
- **Workflow Pause:** AI updates `Runtime-State.md` with `Current Status: Paused` and logs the blocker.
- **Workflow Resume:** User resolves blocker, AI runs `/bootstrap` to read `Runtime-State.md` and resumes the active command.
- **Workflow Retry:** AI reverts the working tree, drops back one state transition, and re-executes the command.
- **Workflow Abort:** Execution is halted. `/cleanup` must be run manually to archive the dead branch.
- **Rollback Strategy:** Discard local commits, revert `Runtime-State.md` to the last known good state from `History.md`.

## 8. Workflow Naming Standard
Workflows must be named using the `Workflow-[Action]-[Subject].md` standard.
- Valid: `Workflow-Verify-Module.md`
- Invalid: `Verify.md`, `ModuleWorkflow.md`

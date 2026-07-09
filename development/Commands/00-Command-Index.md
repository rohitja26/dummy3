# DevOS Command Index

## Purpose
This master index documents the deterministic execution engine for DevOS. Every command acts as an isolated executable contract that transitions the repository from one valid state to the next without relying on conversational context.

## Git Pre-flight
- [ ] Current branch matches the Development Manifest.
- [ ] Parent branch exists.
- [ ] Merge target is valid.
- [ ] Working tree is clean (unless explicitly allowed).
- [ ] Current phase is valid for this branch.
- [ ] Repository state is synchronized with the Manifest.
- [ ] Required dependencies are merged.
*If any check fails, execution must stop immediately.*
## Execution Order
`/bootstrap` ↓  
`/plan` ↓  
`/review` ↓  
`/analyze` ↓  
`/implement` ↓  
`/verify` ↓  
`/test` ↓  
`/docs` ↓  
`/audit` ↓  
`/signoff` ↓  
`/merge` ↓  
`/release` ↓  
`/cleanup` ↓  
`/sync`

## Command Matrix

| Command | Purpose | Inputs | Outputs | Dependencies | Next Command |
|---|---|---|---|---|---|
| **`/bootstrap`** | Initialize execution | None | Bootstrapped context | Manifest, Constitution | `/plan` |
| **`/plan`** | Create implementation plans | Requirements, Arch | Implementation Plan, Phases | Manifest, Templates | `/review` |
| **`/review`** | Architectural review | Impl. Plan, ERP Blueprint | Architecture Review | `context/*` | `/analyze` |
| **`/analyze`** | Determine implementation delta | Arch Review, `src/` | Gap Analysis | None | `/implement` |
| **`/implement`** | Execute active phase | Active Phase, Gap Analysis | Source Code, Trackers | `Templates/Execution/` | `/verify` |
| **`/verify`** | Verify implementation | Code, Requirements, Arch | Verification Checklist | `Templates/Verification/` | `/test` |
| **`/test`** | Run testing workflow | Source Code, Tests | Testing Report | `tests/*` | `/docs` |
| **`/docs`** | Sync documentation | Source Code, Planning docs | Synchronized Docs | `context/*` | `/audit` |
| **`/audit`** | Independent governance audit | Entire Submodule, Governance | Audit Report | `Standards/*`, `context/*` | `/signoff` |
| **`/signoff`** | Generate formal signoff | Audit Report, Tests, Sync logs | Signoff Report | `AI-CONSTITUTION.md` | `/merge` |
| **`/merge`** | Prepare repository merge | Signoff, Source Control | Merge Authorization | `Merge-Standards.md` | `/release` |
| **`/release`** | Prepare release | Merged code, Commits | Updated Changelog/Dashboards | `Release-Standards.md` | `/cleanup` |
| **`/cleanup`** | Housekeeping | Trackers, Manifest | Repository Ready Report | `Development-Manifest.md` | `/sync` |
| **`/sync`** | Global synchronization | Source Code, Governance, Docs | Synchronization Report | `AI-CONSTITUTION.md` | None |

## Allowed Transitions
- You may only execute the command explicitly targeted by the `Development-Manifest.md`.
- You may re-run the *current* command if failure conditions are met.

## Blocked Transitions
- Never skip a command.
- Never execute multiple commands concurrently.
- Never transition to the next command until the current Definition of Done is fully satisfied.

# /bootstrap

## Purpose
Initialize DevOS execution by establishing baseline context.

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
At the absolute beginning of any new execution session or when switching contexts.

## Required Quality Gate
- Gate-01-Repository-Ready.md

## Preconditions
- AI session has started.
- Repository is accessible.

## Inputs
- None

## Dependencies
- `AI-CONSTITUTION.md`
- `GEMINI.md`
- `Development-Manifest.md`

## Execution Rules
- Load only required documents.
- Never load the entire repository.
- Acknowledge the active feature, module, phase, branch, and version.

## Expected Outputs
- Bootstrapped AI context.

## Files Allowed To Modify
- None

## Files Forbidden To Modify
- All files.

## Validation Checklist
- [ ] Read `AI-CONSTITUTION.md`
- [ ] Read `GEMINI.md`
- [ ] Read `Development-Manifest.md`

## Definition of Ready
- [ ] AI is online and connected to the repository.

## Definition of Done
- [ ] Context is fully loaded and AI understands the active state.

## Failure Conditions
- `Development-Manifest.md` is missing or corrupted.
- Version mismatch detected.

## Tracker Updates
- None

## Manifest Updates
- None

## History Updates
- None

## Next Command
`/plan`

## Related Commands
- `/sync`

## Example Invocation
`/bootstrap`

## Notes
Never proceed with execution if bootstrapping fails.


# Gate-01: Repository Ready

## Purpose
Ensure the repository environment is fully prepared and clean before any new execution cycle begins.

## Required Commands
`/bootstrap`, `/plan`

## Inputs
- `Runtime-State.md`
- `Development-Manifest.md`

## Dependencies
- DevOS Scaffold

## Required Documents
- `AI-CONSTITUTION.md`
- `GEMINI.md`
- `Runtime-State.md`

## Required Outputs
- Validated state

## Validation Rules
1. Validate `Runtime-State.md` is well-formed.
2. Validate `Development-Manifest.md` is present.
3. Validate active Branch exists.
4. Validate Trackers are initialized.
5. Validate Repository Cleanliness (no detached states).

## Pass Criteria
- All DevOS core files exist and are readable.
- Only one feature/module is marked active in the Runtime State.

## Fail Criteria
- Missing core documents.
- Multiple active modules detected.

## Blocking Conditions
- Corrupted `Runtime-State.md`.

## Definition of Ready
- [ ] AI session is active.

## Definition of Done
- [ ] Gate-01 passed.

## Next Gate
`Gate-02-Planning.md`

## Examples
- **Pass:** `Runtime-State.md` points to `Student-Documents`.
- **Fail:** `Runtime-State.md` points to `Student-Documents` AND `Teacher-Payroll`.

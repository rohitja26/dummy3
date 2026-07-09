# Gate-04: Implementation

## Purpose
Ensure the active phase is strictly bounded and ready for physical code generation.

## Required Commands
`/implement`

## Inputs
- Active Phase Document
- Gap Analysis

## Dependencies
- `Gate-03-Architecture.md`

## Required Documents
- `Phase-XX.md`
- `Branch.md`

## Required Outputs
- Code artifacts

## Validation Rules
1. Validate Definition of Ready is satisfied in the Phase document.
2. Validate target Branch is checked out.
3. Validate Phase dependencies are complete.
4. Validate Scope is strictly bounded.
5. Validate Files Allowed matrix is explicitly stated.

## Pass Criteria
- Target files are isolated and safe to modify.

## Fail Criteria
- Definition of Ready fails.
- Phase attempts to modify global governance.

## Blocking Conditions
- Upstream phases are not marked complete.

## Definition of Ready
- [ ] Architecture Review is signed off.

## Definition of Done
- [ ] Gate-04 passed.

## Next Gate
`Gate-05-Testing.md`

## Examples
- **Pass:** Modifying `src/Domain/Student.cs` as instructed.
- **Fail:** Modifying `src/Domain/Teacher.cs` when phase is `Student-Documents`.

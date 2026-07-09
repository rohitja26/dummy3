# Validation Test Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Specifically tests FluentValidation rules to ensure that all structural constraints on incoming Commands are properly enforced.

## When to Use
For every Validator created in the Application layer.

## When NOT to Use
N/A

## Dependencies
- `xUnit`
- `FluentValidation.TestHelper`

## Required Standards
- Must use `validator.TestValidate(command)` provided by the TestHelper.

## Naming Convention
`[ValidatorName]Tests.cs`

## Folder Location
`tests/Classivo.Application.UnitTests/Features/[FeatureName]/Commands/`

## Implementation Rules
- Test both the "Happy Path" (all inputs valid) and all failure modes (missing names, invalid dates).

## Coding Rules
- Use `.ShouldHaveValidationErrorFor(x => x.Property)`.

## Definition of Ready
- [ ] Validator is implemented.

## Definition of Done
- [ ] 100% of validation rules are explicitly tested.

## Common Mistakes
- Writing manual `try/catch` logic instead of using the FluentValidation TestHelper extension methods.

## Repository Constraints
- Validation tests must remain perfectly isolated and extremely fast.

## Quality Gates
- `Gate-05-Testing`

## Canonical Repository Example
**Location:** `tests/Classivo.Application.UnitTests/Features/Students/Commands/CreateStudentCommandValidatorTests.cs` *(Reference location)*  
**Purpose:** Tests the student creation rules.  
**Why:** Demonstrates exhaustive coverage of structural input rules.

## Related Patterns
- [Validator Pattern](../Application/Validator-Pattern.md)

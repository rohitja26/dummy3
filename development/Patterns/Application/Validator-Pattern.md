# Validator Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Separates structural input validation from business logic orchestration using FluentValidation.

## When to Use
For every Command that accepts user input.

## When NOT to Use
For pure domain invariants (e.g., preventing a student from enrolling in the past). Domain invariants belong in the Domain Entity.

## Dependencies
- `FluentValidation`

## Required Standards
- Must inherit from `AbstractValidator<TCommand>`.
- Must validate inputs before the Command reaches the Handler (handled via MediatR Pipeline Behavior).

## Naming Convention
`[CommandName]Validator.cs`

## Folder Location
Next to the Command: `src/Classivo.Application/Features/[FeatureName]/Commands/[Action][FeatureName]/`

## Implementation Rules
- Check for required fields, max lengths, valid email formats, and number ranges.
- DO NOT perform database calls inside validators unless absolutely necessary (e.g., checking uniqueness is generally better handled in the Handler or via Db constraints, but lightweight checks are acceptable).

## Coding Rules
- Chain validation rules fluently in the constructor.

## Definition of Ready
- [ ] Command Pattern is implemented.

## Definition of Done
- [ ] Validator rules cover all required properties of the Command.

## Common Mistakes
- Performing heavy database logic in the validator, slowing down the request pipeline.

## Repository Constraints
- Validators automatically hook into the MediatR pipeline. Do not call `.Validate()` manually in the handler.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Application/Features/Students/Commands/CreateStudent/CreateStudentCommandValidator.cs`  
**Purpose:** Ensures first name, last name, and dates are valid before processing a student creation.  
**Why:** Clean, fluent rule configuration separating structural integrity from orchestration.

## Related Patterns
- [Command Pattern](Command-Pattern.md)

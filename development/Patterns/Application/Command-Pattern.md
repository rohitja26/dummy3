# Command Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Encapsulates all data required to perform a state-mutating operation (Create, Update, Delete) in a single request object, enforcing CQRS separation.

## When to Use
Any time a business operation mutates data in the system.

## When NOT to Use
For read-only operations (Use [Query Pattern](Query-Pattern.md) instead).

## Dependencies
- `MediatR`
- `ICommand<T>` (Custom interface from `Classivo.Application.Common.CQRS`)

## Required Standards
- Must be a C# `record`.
- Must implement `ICommand<TResponse>`.
- Must be strictly immutable (`init` properties).

## Naming Convention
`[Action][Entity]Command.cs` (e.g., `CreateStudentCommand.cs`)

## Folder Location
`src/Classivo.Application/Features/[FeatureName]/Commands/[Action][FeatureName]/`

## Implementation Rules
- Commands must not contain any business logic or methods.
- Commands must only carry raw inputs, primitive types, or simple DTOs.

## Coding Rules
- Do not inject services or repositories into a Command.

## Definition of Ready
- [ ] Business logic requirement dictates state mutation.

## Definition of Done
- [ ] Command is implemented as an immutable record.

## Common Mistakes
- Using a `class` with public setters instead of a `record` with `init`.

## Repository Constraints
- Commands must reside entirely within the `Classivo.Application` layer.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Application/Features/Students/Commands/CreateStudent/CreateStudentCommand.cs`  
**Purpose:** Carries the data required to create a new student and enroll them.  
**Why:** Clean C# 9 record implementation demonstrating immutability and explicit CQRS boundaries.

## Related Patterns
- [Command Handler Pattern](CommandHandler-Pattern.md)
- [Validator Pattern](Validator-Pattern.md)

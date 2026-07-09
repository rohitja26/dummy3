# Command Handler Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Contains the orchestration logic for executing a Command, applying business rules, and persisting changes via the DbContext.

## When to Use
Required for every Command in the system.

## When NOT to Use
For read operations (Use [Query Handler Pattern](QueryHandler-Pattern.md)).

## Dependencies
- `MediatR`
- `ICommandHandler<TCommand, TResponse>`

## Required Standards
- Must implement `ICommandHandler<T, R>`.
- Must return `Result<T>` from `Classivo.Domain.Shared`.
- Must rely on Dependency Injection for DbContext and other services.

## Naming Convention
`[Action][Entity]CommandHandler.cs`

## Folder Location
Next to the Command: `src/Classivo.Application/Features/[FeatureName]/Commands/[Action][FeatureName]/`

## Implementation Rules
- Validate inputs structurally using FluentValidation (Validator Pattern), NOT inside the Handler.
- The handler orchestrates the domain (fetching entities, calling domain methods, saving changes). It does NOT hold core domain rules.

## Coding Rules
- Ensure `CancellationToken` is passed to all async methods (e.g., `SaveChangesAsync(cancellationToken)`).

## Definition of Ready
- [ ] Command Pattern is implemented.

## Definition of Done
- [ ] Handler executes the state mutation and returns a `Result`.

## Common Mistakes
- Putting structural validation (`if string.IsNullOrEmpty`) inside the handler instead of the Validator.

## Repository Constraints
- Handlers are internal to the Application layer and never called directly by Controllers (MediatR handles routing).

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Application/Features/Students/Commands/CreateStudent/CreateStudentCommandHandler.cs`  
**Purpose:** Orchestrates the creation of a Student entity and enrolls them via the DbContext.  
**Why:** Demonstrates clean dependency injection, mapping to domain objects, and utilizing `Result.Success()`.

## Related Patterns
- [Command Pattern](Command-Pattern.md)
- [Result Pattern](Result-Pattern.md)

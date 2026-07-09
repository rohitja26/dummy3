# Query Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Encapsulates all parameters required to fetch data from the system, enforcing CQRS separation without mutating state.

## When to Use
Any time a business operation reads data (e.g., GET requests, dropdown populations).

## When NOT to Use
If the operation alters data (Use [Command Pattern](Command-Pattern.md)).

## Dependencies
- `MediatR`
- `IQuery<T>` (Custom interface from `Classivo.Application.Common.CQRS`)

## Required Standards
- Must be a C# `record`.
- Must implement `IQuery<TResponse>`.
- Must be strictly immutable (`init` properties).

## Naming Convention
`Get[Entity]ByIdQuery.cs` or `Get[Entities]Query.cs`

## Folder Location
`src/Classivo.Application/Features/[FeatureName]/Queries/[QueryName]/`

## Implementation Rules
- Queries should return DTOs or ViewModels, never domain Entities directly.

## Coding Rules
- Include pagination/filtering parameters directly in the record if applicable.

## Definition of Ready
- [ ] API endpoint read contract is defined.

## Definition of Done
- [ ] Query is implemented as an immutable record returning a DTO.

## Common Mistakes
- Returning `Student` (domain entity) instead of `StudentDto`.

## Repository Constraints
- Queries must reside entirely within the `Classivo.Application` layer.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Application/Features/Students/Queries/GetStudentById/GetStudentByIdQuery.cs`  
**Purpose:** Fetches a single student's details.  
**Why:** Simple, clear contract that expects a `Guid Id` and returns a `Result<StudentDto>`.

## Related Patterns
- [Query Handler Pattern](QueryHandler-Pattern.md)
- [DTO Pattern](DTO-Pattern.md)

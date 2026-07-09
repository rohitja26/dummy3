# Query Handler Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Contains the logic for reading data from the data store and mapping it to a DTO for a specific Query.

## When to Use
Required for every Query in the system.

## When NOT to Use
For mutating state (Use [Command Handler Pattern](CommandHandler-Pattern.md)).

## Dependencies
- `MediatR`
- `IQueryHandler<TQuery, TResponse>`
- AutoMapper or Mapster (optional, or manual projection)

## Required Standards
- Must implement `IQueryHandler<T, R>`.
- Must return `Result<T>` containing a DTO.

## Naming Convention
`[QueryName]QueryHandler.cs`

## Folder Location
Next to the Query: `src/Classivo.Application/Features/[FeatureName]/Queries/[QueryName]/`

## Implementation Rules
- Queries should be optimized for read access. Use `.AsNoTracking()` in EF Core to bypass change tracking overhead.

## Coding Rules
- Pass `CancellationToken` to all asynchronous operations.
- Avoid pulling full entities into memory; project directly to the DTO using `.Select()` or `ProjectTo()`.

## Definition of Ready
- [ ] Query Pattern is implemented.

## Definition of Done
- [ ] Handler retrieves and maps the data, returning a `Result`.

## Common Mistakes
- Forgetting `.AsNoTracking()`, causing unnecessary memory overhead.

## Repository Constraints
- Handlers are internal to the Application layer.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Application/Features/Students/Queries/GetStudentById/GetStudentByIdQueryHandler.cs`  
**Purpose:** Retrieves a student from the database and maps it to `StudentDto`.  
**Why:** Demonstrates fast, read-only data access returning a standardized DTO via MediatR.

## Related Patterns
- [Query Pattern](Query-Pattern.md)
- [DTO Pattern](DTO-Pattern.md)

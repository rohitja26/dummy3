# DbContext Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Orchestrates the EF Core session, acts as the Unit of Work, and applies global query filters automatically.

## When to Use
Core configuration of the data access layer.

## When NOT to Use
Do not inject `DbContext` directly into Controllers. Use CQRS Handlers instead.

## Dependencies
- EF Core
- Entity Configuration classes

## Required Standards
- Must implement `IApplicationDbContext` interface for abstraction.
- Must handle auditing (`CreatedBy`, `LastModifiedBy`) on `SaveChanges`.

## Naming Convention
`ApplicationDbContext.cs`

## Folder Location
`src/Classivo.Persistence/`

## Implementation Rules
- Use `builder.ApplyConfigurationsFromAssembly` in `OnModelCreating` to keep the context clean.
- Automatically dispatch Domain Events before/after saving changes (if applicable in architecture).

## Coding Rules
- Declare `DbSet<T>` for aggregate roots.

## Definition of Ready
- [ ] Global query filters are defined.

## Definition of Done
- [ ] Context builds without errors and applies all configurations.

## Common Mistakes
- Bloating `OnModelCreating` with manual table mapping.

## Repository Constraints
- Access to the context must be scoped to the request lifecycle.

## Quality Gates
- `Gate-03-Architecture`

## Canonical Repository Example
**Location:** `src/Classivo.Persistence/ApplicationDbContext.cs`  
**Purpose:** The central database context for Classivo.  
**Why:** Demonstrates `ApplyConfigurationsFromAssembly` and the injection of auditing services.

## Related Patterns
- [Entity Configuration Pattern](EntityConfiguration-Pattern.md)
- [Soft Delete Pattern](SoftDelete-Pattern.md)

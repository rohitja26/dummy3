# Entity Configuration Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Separates Entity Framework Core (EF Core) database mapping configuration from the pure domain entities.

## When to Use
For every entity added to the domain that requires database persistence.

## When NOT to Use
For pure DTOs or ViewModels that are not tracked by EF Core.

## Dependencies
- `Microsoft.EntityFrameworkCore`
- `Microsoft.EntityFrameworkCore.Metadata.Builders`

## Required Standards
- Must implement `IEntityTypeConfiguration<TEntity>`.
- Must configure `Id` as primary key unless overridden.
- Max lengths and required fields must be explicitly stated.

## Naming Convention
`[EntityName]Configuration.cs`

## Folder Location
`src/Classivo.Persistence/Configurations/`

## Implementation Rules
- Domain objects must never contain `[Required]` or `[MaxLength]` attributes. All database constraints must exist here via Fluent API.
- Must configure foreign keys and cascade delete rules explicitly (default to `Restrict` for Classivo to prevent accidental deletions).

## Coding Rules
- Ensure `builder.ToTable("TableName");` is explicitly defined.
- Enums should be configured to store as strings if readability is prioritized, or ints if speed is required (follow existing conventions).

## Definition of Ready
- [ ] Domain Entity is implemented.

## Definition of Done
- [ ] Configuration is wired up in `ApplicationDbContext` via `ApplyConfigurationsFromAssembly`.

## Common Mistakes
- Putting configurations directly into `OnModelCreating` in the `DbContext` rather than separate classes.

## Repository Constraints
- Configurations must live in `Classivo.Persistence`.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Persistence/Configurations/StudentConfiguration.cs`  
**Purpose:** Maps the `Student` entity to the `Students` table.  
**Why:** Cleanly uses Fluent API to restrict column lengths, configure the `Gender` enum, and set up the foreign key to `School`.

## Related Patterns
- [Entity Pattern](../Domain/Entity-Pattern.md)
- [DbContext Pattern](DbContext-Pattern.md)

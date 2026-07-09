# Entity Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Defines an object that is fundamentally defined by its identity (a unique key) rather than its attributes, tracking its state over time.

## When to Use
For any domain object that has a distinct lifecycle and identity (e.g., `ClassRoom`, `Section`).

## When NOT to Use
For objects defined solely by their values without identity (use ValueObject instead).

## Dependencies
- `BaseEntity` or `SoftDeletableEntity` (from `Classivo.Domain.Common`)

## Required Standards
- Must possess a `Guid Id` property inherited from the base class.

## Naming Convention
Singular noun, e.g., `Parent.cs`.

## Folder Location
`src/Classivo.Domain/Entities/`

## Implementation Rules
- Must contain domain logic and validation invariants.
- Cannot contain infrastructure or database concerns.

## Coding Rules
- Use `Guid` for IDs.
- Nullable reference types must be explicitly handled (e.g., `string Name { get; set; } = null!;`).

## Definition of Ready
- [ ] Domain logic is defined in requirements.

## Definition of Done
- [ ] Entity class created inheriting from `BaseEntity`.

## Common Mistakes
- Putting data annotations (e.g., `[Required]`, `[Table]`) on the entity instead of using Fluent API in Persistence.

## Repository Constraints
- Domain entities must be pure C# classes (POCOs).

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Domain/Entities/Parent.cs`  
**Purpose:** Represents a parent/guardian in the system.  
**Why:** Clean POCO implementation relying purely on domain logic, inheriting `SoftDeletableEntity`.

## Related Patterns
- [Aggregate Pattern](Aggregate-Pattern.md)
- [Entity Configuration Pattern](../Persistence/EntityConfiguration-Pattern.md)

# Multi-Tenant Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Guarantees strict data isolation between different tenants (Schools) within a single shared database.

## When to Use
Applied to all entities that belong to a specific school (e.g., `Student`, `Section`, `ClassRoom`).

## When NOT to Use
For global administration tables (e.g., `Tenant`, `Role` if roles are global).

## Dependencies
- `ISchoolEntity`
- `ICurrentUserService`

## Required Standards
- Entities must implement `ISchoolEntity` containing `SchoolId`.
- Global Query Filter must be applied in DbContext to automatically filter by the current user's `SchoolId`.

## Naming Convention
N/A

## Folder Location
Across `Classivo.Domain`, `Classivo.Infrastructure`, and `Classivo.Persistence`.

## Implementation Rules
- Handlers should NEVER manually filter by `SchoolId`. The DbContext Global Query Filter must handle this automatically to prevent security breaches.

## Coding Rules
- On Insert, the DbContext should automatically assign the current user's `SchoolId` if it is not provided.

## Definition of Ready
- [ ] The entity is scoped to a school.

## Definition of Done
- [ ] Query filter intercepts all queries successfully.

## Common Mistakes
- Manually writing `.Where(x => x.SchoolId == currentSchool)` in queries, duplicating the global filter.

## Repository Constraints
- A tenant cannot see data from another tenant under any circumstances.

## Quality Gates
- `Gate-03-Architecture`

## Canonical Repository Example
**Location:** `src/Classivo.Domain/Common/ISchoolEntity.cs`  
**Purpose:** Forces the implementation of `SchoolId`.  
**Why:** Enforces the architectural invariant at the compiler level for all domain objects.

## Related Patterns
- [DbContext Pattern](DbContext-Pattern.md)

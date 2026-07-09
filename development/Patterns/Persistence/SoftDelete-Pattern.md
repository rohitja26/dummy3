# Soft Delete Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Ensures that deleted records are hidden rather than permanently removed from the database, protecting historical data integrity.

## When to Use
Applied globally to all core business entities.

## When NOT to Use
For linking tables (e.g., `StudentParent`) where a hard delete of the relationship is appropriate.

## Dependencies
- `SoftDeletableEntity` base class.

## Required Standards
- Entity must implement `ISoftDelete` (or inherit `SoftDeletableEntity`).
- DbContext must apply a Global Query Filter `e => !e.IsDeleted`.

## Naming Convention
N/A

## Folder Location
Implemented across `Classivo.Domain` and `Classivo.Persistence`.

## Implementation Rules
- Intercept `SaveChanges` in the DbContext. When state is `Deleted`, change to `Modified` and set `IsDeleted = true`.

## Coding Rules
- Never use `context.Remove()` in handlers unless you explicitly intend a hard delete on a non-soft-deletable entity. Use standard remove logic; DbContext interception handles the rest.

## Definition of Ready
- [ ] Entity requires historical preservation.

## Definition of Done
- [ ] Global query filter is confirmed working.

## Common Mistakes
- Forgetting to apply the Global Query Filter in the Configuration class, causing deleted items to appear in GET requests.

## Repository Constraints
- Auditing must track WHO performed the soft delete.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Domain/Common/SoftDeletableEntity.cs`  
**Purpose:** Base class providing `IsDeleted` and `DeletedAt` fields.  
**Why:** Centralized logic applied cleanly to entities like `Student` and `Parent`.

## Related Patterns
- [DbContext Pattern](DbContext-Pattern.md)

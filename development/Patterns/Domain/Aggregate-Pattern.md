# Aggregate Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Defines the transaction boundary for a cluster of associated domain objects that are treated as a single unit for data changes.

## When to Use
When you have a root entity that strictly controls the lifecycle and invariants of child entities (e.g., `Student` controls `StudentEnrollment`).

## When NOT to Use
For simple, standalone lookup tables or join tables.

## Dependencies
- `BaseEntity` or `SoftDeletableEntity`

## Required Standards
- Must inherit from `IAggregateRoot` (if implemented in the domain framework).
- All state changes must occur through explicit domain methods, not public setters.

## Naming Convention
`[SubjectName].cs`

## Folder Location
`src/Classivo.Domain/Entities/`

## Implementation Rules
- The Aggregate Root is the ONLY entity allowed to be referenced directly by repositories.
- Child entities must be accessed/modified through the Aggregate Root.

## Coding Rules
- Properties should have `private set` or `init`.
- Navigation properties should be `IReadOnlyCollection<T>`.

## Definition of Ready
- [ ] Domain boundaries are approved in the LLD.

## Definition of Done
- [ ] Aggregate Root is implemented with encapsulated state.

## Common Mistakes
- Exposing `List<ChildEntity>` directly with a public setter.
- Using primitive obsession instead of Value Objects inside the aggregate.

## Repository Constraints
- Aggregates must be isolated from the persistence framework (no EF Core attributes).

## Quality Gates
- `Gate-03-Architecture`

## Canonical Repository Example
**Location:** `src/Classivo.Domain/Entities/Student.cs`  
**Purpose:** Acts as the aggregate root for student enrollments and parent relationships.  
**Why:** Demonstrates inheritance from `SoftDeletableEntity` and encapsulation of the student lifecycle.

## Related Patterns
- [Entity Pattern](Entity-Pattern.md)

# Enumeration Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Provides strongly-typed definitions for discrete, finite sets of values within the domain.

## When to Use
When a property can only contain a specific set of known values (e.g., `Gender`, `StudentStatus`).

## When NOT to Use
For data that expands dynamically at runtime (use lookup tables/entities instead).

## Dependencies
- None

## Required Standards
- Standard C# `enum` unless a smart enum pattern is explicitly requested by architecture.

## Naming Convention
Singular noun for standard enums. Plural for `[Flags]` enums. Example: `StudentStatus.cs`.

## Folder Location
`src/Classivo.Domain/Enums/`

## Implementation Rules
- Must not be tied to database ID values explicitly unless bridging a legacy system. Let EF Core handle enum string/int conversion via configuration.

## Coding Rules
- Avoid explicitly numbering standard enums unless required for specific backwards compatibility.

## Definition of Ready
- [ ] Allowed values are finalized in business requirements.

## Definition of Done
- [ ] Enum is implemented in the `Enums` folder.

## Common Mistakes
- Adding business logic extension methods inside the entity instead of on the enum.

## Repository Constraints
- Enums must reside globally in the Domain layer so Application and API layers can utilize them.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Domain/Enums/Gender.cs`  
**Purpose:** Defines the allowed values for gender assignment on a Student.  
**Why:** Simple, clear, pure C# enum used globally across Domain, DTOs, and DbContext mapping.

## Related Patterns
- [Value Object Pattern](ValueObject-Pattern.md) (When behavior is needed)

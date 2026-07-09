# DTO Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Defines flattened, data-transfer-only representations of domain entities optimized for serialization and API consumption.

## When to Use
As the return type for all Application layer Queries.

## When NOT to Use
For passing data into the system (use Commands instead).

## Dependencies
- None

## Required Standards
- Must be a C# `class` or `record`.
- Must contain no behavior or logic.

## Naming Convention
`[EntityName]Dto.cs` or `[EntityName]SummaryDto.cs`

## Folder Location
`src/Classivo.Application/Features/[FeatureName]/DTOs/`

## Implementation Rules
- Never expose Domain Entities directly via the API. Always map to a DTO.
- Only include properties the client actually needs.

## Coding Rules
- Use `init` properties if using records, or `set` for classes (depending on mapping library constraints).

## Definition of Ready
- [ ] Query Pattern requires output shape.

## Definition of Done
- [ ] DTO maps cleanly from Domain Entity without exposing sensitive data.

## Common Mistakes
- Returning `User` entity directly, exposing password hashes to the frontend.

## Repository Constraints
- DTOs exist exclusively in the Application layer.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Application/Features/Students/DTOs/StudentDto.cs`  
**Purpose:** Formats student information for API consumption.  
**Why:** Safely strips internal tracking properties and flattens relationships.

## Related Patterns
- [Query Handler Pattern](QueryHandler-Pattern.md)

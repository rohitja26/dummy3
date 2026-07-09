# Swagger Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Ensures auto-generated API documentation accurately reflects the required inputs, outputs, and authorization constraints of the system.

## When to Use
Any time a new API endpoint is created.

## When NOT to Use
For internal-only debugging endpoints (should be excluded via `[ApiExplorerSettings(IgnoreApi = true)]`).

## Dependencies
- `Swashbuckle.AspNetCore`

## Required Standards
- Must decorate endpoints with `[ProducesResponseType]`.
- Must document the expected HTTP status codes (200, 400, 401, 404).

## Naming Convention
N/A

## Folder Location
Attributes applied inside `src/Classivo.Api/Controllers/v1/`

## Implementation Rules
- Keep documentation up-to-date with actual DTO models.

## Coding Rules
- Add XML comments if public API documentation is required by business rules.

## Definition of Ready
- [ ] Endpoint implemented.

## Definition of Done
- [ ] Swagger UI correctly generates schema definitions for the endpoint.

## Common Mistakes
- Forgetting to add `ProducesResponseType` for the 400 Bad Request error format.

## Repository Constraints
- Documentation must not leak internal Domain entity structures.

## Quality Gates
- `Gate-06-Verification`

## Canonical Repository Example
**Location:** `src/Classivo.Api/Controllers/v1/SectionsController.cs`  
**Purpose:** Documents Section endpoints.  
**Why:** Demonstrates proper usage of `ProducesResponseType` to generate accurate OpenAPI specs.

## Related Patterns
- [Endpoint Pattern](Endpoint-Pattern.md)

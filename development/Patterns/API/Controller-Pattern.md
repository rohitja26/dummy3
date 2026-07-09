# Controller Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Acts as the entry point for HTTP requests, delegating all business logic to the Application layer via MediatR, and mapping `Result` responses to standard HTTP status codes.

## When to Use
To expose Application features via REST APIs.

## When NOT to Use
Do not put business logic, validation, or database calls directly in controllers.

## Dependencies
- `MediatR`
- `ApiControllerBase`

## Required Standards
- Must inherit from `ApiControllerBase`.
- Must route actions via `_sender.Send(command)`.
- Must translate `Result` to HTTP Codes (e.g., 200 OK, 400 Bad Request).

## Naming Convention
`[Feature]Controller.cs`

## Folder Location
`src/Classivo.Api/Controllers/v1/`

## Implementation Rules
- Keep controllers extremely thin. Usually 1-3 lines of code per endpoint.

## Coding Rules
- Use `[HttpPost]`, `[HttpGet]`, `[HttpPut]`, `[HttpDelete]`.
- Provide `ProducesResponseType` attributes for Swagger documentation.

## Definition of Ready
- [ ] Command/Query Handlers are implemented.

## Definition of Done
- [ ] Endpoint is accessible and returns expected HTTP codes.

## Common Mistakes
- Injecting `ApplicationDbContext` into a Controller.

## Repository Constraints
- Controllers reside entirely in `Classivo.Api`.

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Api/Controllers/v1/StudentsController.cs`  
**Purpose:** Exposes student management REST endpoints.  
**Why:** Demonstrates perfectly thin controllers mapping `CreateStudentCommand` straight to MediatR.

## Related Patterns
- [Endpoint Pattern](Endpoint-Pattern.md)
- [Command Pattern](../Application/Command-Pattern.md)

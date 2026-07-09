# Controller Test Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Verifies that the API layer correctly maps HTTP requests to MediatR commands and correctly translates `Result` objects into HTTP status codes.

## When to Use
For every Controller endpoint.

## When NOT to Use
Do not test business logic here (that belongs in handler unit tests or full integration tests).

## Dependencies
- `xUnit`
- `Moq`
- `Microsoft.AspNetCore.Mvc`

## Required Standards
- Mock the `ISender` (MediatR).
- Do not spin up a `TestServer` (that is for Integration Tests).

## Naming Convention
`[ControllerName]Tests.cs`

## Folder Location
`tests/Classivo.Api.UnitTests/Controllers/`

## Implementation Rules
- Assert that `OkObjectResult`, `BadRequestObjectResult`, or `NotFoundResult` are returned based on the mocked MediatR response.

## Coding Rules
- Ensure you verify that `_sender.Send` was called exactly once with the expected command.

## Definition of Ready
- [ ] Controller is implemented.

## Definition of Done
- [ ] All HTTP code paths are tested for the endpoint.

## Common Mistakes
- Testing the actual DbContext behavior inside a Controller test.

## Repository Constraints
- Controller tests must mock the Application layer completely.

## Quality Gates
- `Gate-05-Testing`

## Canonical Repository Example
**Location:** `tests/Classivo.Api.UnitTests/Controllers/StudentsControllerTests.cs` *(Reference location)*  
**Purpose:** Verifies REST routing for the Students API.  
**Why:** Cleanly mocks MediatR and verifies correct HTTP translation.

## Related Patterns
- [Controller Pattern](../API/Controller-Pattern.md)

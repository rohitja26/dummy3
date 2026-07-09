# Result Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Provides a standardized wrapper for all Application layer responses, explicitly communicating success, failure, and error messages without throwing exceptions for expected business rule violations.

## When to Use
As the return type for EVERY Command and Query Handler.

## When NOT to Use
For catastrophic system failures (e.g., database connection lost). Let exceptions bubble up to the global middleware.

## Dependencies
- `Result` and `Result<T>` classes from `Classivo.Domain.Shared`

## Required Standards
- Return `Result.Success()` or `Result.Success(data)`.
- Return `Result.Failure(error)` on business logic violations or "Not Found" scenarios.

## Naming Convention
N/A

## Folder Location
`src/Classivo.Domain/Shared/`

## Implementation Rules
- API Controllers must inspect `result.IsSuccess` and map failures to appropriate HTTP status codes (e.g., 400 Bad Request, 404 Not Found).

## Coding Rules
- Do not throw `Exception` for invalid user input. Return `Result.Failure`.

## Definition of Ready
- [ ] Handler implementation begins.

## Definition of Done
- [ ] All code paths return a valid `Result` object.

## Common Mistakes
- Throwing `NotFoundException` instead of returning `Result.Failure(Error.NotFound)`.

## Repository Constraints
- The `Result` object defines the contract between the Application and API layers.

## Quality Gates
- `Gate-03-Architecture`

## Canonical Repository Example
**Location:** `src/Classivo.Domain/Shared/Result.cs`  
**Purpose:** Global success/failure wrapper.  
**Why:** Replaces exception-driven flow control with explicit, functional-style error handling.

## Related Patterns
- [Command Handler Pattern](CommandHandler-Pattern.md)
- [Query Handler Pattern](QueryHandler-Pattern.md)

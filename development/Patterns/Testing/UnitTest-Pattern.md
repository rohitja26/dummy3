# Unit Test Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Ensures that isolated business logic, specifically within Domain Entities and pure Application services, operates correctly independent of external dependencies.

## When to Use
To test Domain entities, value objects, domain events, and handlers with mocked dependencies.

## When NOT to Use
For testing database queries or endpoints.

## Dependencies
- `xUnit`
- `Moq`
- `FluentAssertions`

## Required Standards
- Must follow the Arrange-Act-Assert (AAA) pattern.
- Must not communicate with a real database or network.

## Naming Convention
`[ClassName]Tests.cs`

## Folder Location
`tests/Classivo.Application.UnitTests/` or `tests/Classivo.Domain.UnitTests/`

## Implementation Rules
- Name methods using the `Method_Scenario_ExpectedResult` format.

## Coding Rules
- Mock all `IApplicationDbContext` calls or utilize an in-memory substitute for purely logic-driven tests.

## Definition of Ready
- [ ] Code is implemented.

## Definition of Done
- [ ] Test passes locally and coverage is maintained.

## Common Mistakes
- Coupling unit tests to EF Core database configurations.

## Repository Constraints
- Unit tests must execute in less than 50ms per test.

## Quality Gates
- `Gate-05-Testing`

## Canonical Repository Example
**Location:** `tests/Classivo.Application.UnitTests/Features/Students/Commands/CreateStudentCommandHandlerTests.cs` *(Reference location)*  
**Purpose:** Verifies that a valid student creation command correctly invokes the DbContext and returns success.  
**Why:** Demonstrates fast, isolated testing of handler logic using Moq.

## Related Patterns
- [Validation Test Pattern](ValidationTest-Pattern.md)

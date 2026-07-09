# Gap Analysis
---
Purpose: Analyze repository state to determine the delta between current implementation and the plan for Student Bulk Import.
Status: Completed
---

## 1. Domain
- **Existing:** `Student`, `StudentEnrollment`, and `User` entities are fully modeled and capable of supporting this workflow. `Role` constants (e.g. `RoleConstants.Student`) exist.
- **Missing:** None.
- **Risk:** No domain-level risks identified.

## 2. Infrastructure
- **Existing:** EF Core context is fully capable of bulk inserts via `AddRange()` and `SaveChangesAsync()`. `IPasswordHasher` exists in `Classivo.Application.Common.Interfaces` and is implemented in `Classivo.Infrastructure`.
- **Missing:** None.
- **Risk:** High memory usage on large file uploads, but typical school CSVs are very small.

## 3. Application
- **Existing:** CQRS architecture is established.
- **Missing:** 
    - `BulkImportStudentsCommand`
    - `StudentImportDto`
    - `BulkImportStudentsCommandHandler`
    - `BulkImportStudentsCommandValidator`
- **Risk:** Proper validation of foreign keys (SectionId, AcademicYearId) is essential to avoid constraint violations.

## 4. API
- **Existing:** `StudentsController` exists and supports basic operations.
- **Missing:** 
    - `POST /bulk-import` endpoint receiving `IFormFile`.
    - CSV Parsing logic (via `CsvHelper` NuGet package to be installed in `Classivo.API`).
- **Risk:** Proper file stream disposal.

## 5. Testing
- **Existing:** `MockQueryable.NSubstitute` and test helpers.
- **Missing:** 
    - `BulkImportStudentsCommandHandlerTests`

## 6. Required Action Plan
We will execute standard implementations for Application and API. Domain and Infrastructure phases will be trivial "pass-throughs" as no structural changes are required.

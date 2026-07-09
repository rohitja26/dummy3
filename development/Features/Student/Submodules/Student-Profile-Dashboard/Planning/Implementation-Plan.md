# Implementation Plan: Student Profile Dashboard

## 1. Scope
Provide an aggregate dashboard view of a student's profile.

## 2. Steps
1. **Phase 01 & 02:** Empty, as Domain and Infrastructure are unaffected. We will query `StudentDocuments` separately in the handler.
2. **Phase 03 (Application):**
   - Create `StudentDashboardDto.cs` (and nested DTOs).
   - Create `GetStudentDashboardQuery.cs` returning `Result<StudentDashboardDto>`.
   - Create `GetStudentDashboardQueryHandler.cs` which aggregates data from `Students`, `StudentEnrollments`, `MedicalProfiles`, and `StudentDocuments`.
3. **Phase 04 (API):**
   - Create `[HttpGet("{id:guid}/dashboard")]` in `StudentsController`.
4. **Phase 05 (Testing):**
   - Write integration tests in `GetStudentDashboardQueryHandlerTests.cs` verifying the data aggregation.

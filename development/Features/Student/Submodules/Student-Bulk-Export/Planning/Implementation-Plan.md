# Implementation Plan: Student Bulk Export

## 1. Scope
Export a list of students to a CSV file.

## 2. Steps
1. **Phase 01 & 02:** Empty, as Domain and Infrastructure are unaffected.
2. **Phase 03 (Application):**
   - Create `StudentExportDto.cs`.
   - Create `GetStudentsExportQuery.cs` returning `Result<byte[]>`.
   - Create `GetStudentsExportQueryHandler.cs` using `CsvHelper` to generate a CSV `byte[]`.
3. **Phase 04 (API):**
   - Create `[HttpGet("bulk-export")]` in `StudentsController` returning a `FileResult` (`text/csv`).
4. **Phase 05 (Testing):**
   - Write integration tests in `GetStudentsExportQueryHandlerTests.cs` verifying CSV header and row generation.

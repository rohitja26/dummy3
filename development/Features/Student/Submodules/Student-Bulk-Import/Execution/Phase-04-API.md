# Phase 04: API Execution

## Inputs
- Gap-Analysis.md
- Phase-03-Application.md

## Outputs
- `StudentsController.cs` updates
- `Classivo.API.csproj` updates

## Tasks
1. Add `CsvHelper` NuGet package to `Classivo.API`.
2. Add `[HttpPost("bulk-import")]` to `StudentsController`.
3. Implement `CsvHelper` parsing on the `IFormFile` stream.
4. Dispatch `BulkImportStudentsCommand`.

## Checklist
- [x] API endpoint implemented.
- [x] `CsvHelper` dependency added.
- [x] Compilation succeeds.

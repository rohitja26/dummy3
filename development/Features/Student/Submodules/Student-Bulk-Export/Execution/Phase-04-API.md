# Phase 04: API Execution

## Inputs
- Gap-Analysis.md
- Phase-03-Application.md

## Outputs
- `StudentsController.cs` updates

## Tasks
1. Add `[HttpGet("bulk-export")]` to `StudentsController`.
2. Dispatch `GetStudentsExportQuery`.
3. Return `File(result.Value, "text/csv", "students_export.csv")`.

## Checklist
- [x] API endpoint implemented.
- [x] Compilation succeeds.

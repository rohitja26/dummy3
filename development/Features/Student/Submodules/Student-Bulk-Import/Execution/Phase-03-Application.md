# Phase 03: Application Execution

## Inputs
- Gap-Analysis.md
- Phase-01-Domain.md
- Phase-02-Infrastructure.md

## Outputs
- `BulkImportStudentsCommand.cs`
- `StudentImportDto.cs`
- `BulkImportStudentsCommandHandler.cs`
- `BulkImportStudentsCommandValidator.cs`

## Tasks
1. Create `StudentImportDto` matching CSV payload.
2. Create `BulkImportStudentsCommand` wrapping the DTO list.
3. Create `BulkImportStudentsCommandValidator` to ensure lists are not empty and properties are present.
4. Implement `BulkImportStudentsCommandHandler`:
   - Iterate over DTOs.
   - For each DTO, create a `User` using `IPasswordHasher` (e.g. AdmissionNumber as password), assigning the Student Role.
   - For each DTO, create a `Student`.
   - Link the `UserId` to the `Student` (if applicable, else just use standard creation).
   - Create the `StudentEnrollment` for the student.
   - Save via `_context.SaveChangesAsync()`.

## Checklist
- [x] Command, DTO, Validator, and Handler implemented.
- [x] Auto-creation of User accounts with hashed passwords implemented.
- [x] Compilation succeeds.

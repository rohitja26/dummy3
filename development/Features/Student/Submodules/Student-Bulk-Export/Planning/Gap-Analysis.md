# Gap Analysis: Student Bulk Export

## 1. Domain Layer
- No changes required.

## 2. Infrastructure Layer
- No changes required.

## 3. Application Layer
- Need `GetStudentsExportQuery` and `GetStudentsExportQueryHandler`.
- Need `StudentExportDto`.

## 4. API Layer
- Need `[HttpGet("bulk-export")]` endpoint in `StudentsController` returning a `FileResult`.

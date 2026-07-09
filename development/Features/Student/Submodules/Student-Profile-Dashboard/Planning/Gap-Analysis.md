# Gap Analysis: Student Profile Dashboard

## 1. Domain Layer
- The `Student` entity navigation property for `StudentDocument` is missing (though `StudentDocument` has `StudentId`). We might need to add it if we want to `Include` it easily, or just query `_context.StudentDocuments.Where(x => x.StudentId == studentId)`. We will just use the query approach to avoid modifying Domain unnecessarily.

## 2. Infrastructure Layer
- No changes required.

## 3. Application Layer
- Need `StudentDashboardDto` which contains basic info, `ActiveEnrollmentDto`, `MedicalSummaryDto`, and `DocumentSummaryDto`.
- Need `GetStudentDashboardQuery` and `GetStudentDashboardQueryHandler`.

## 4. API Layer
- Need `[HttpGet("{id:guid}/dashboard")]` endpoint in `StudentsController`.

# Architecture Review: Student Profile Dashboard

## 1. Feature Description
Provide an aggregate dashboard view of a student's profile, including active enrollment, medical summary, and documents.

## 2. Dependencies
- MediatR (GetStudentDashboardQuery)
- AutoMapper (Optional, but mapping will be manual if not used). We will map manually in the Handler.
- Existing Entities: `Student`, `StudentEnrollment`, `MedicalProfile`, `StudentDocument`.

# Phase 02: Implementation & Audit
---
Phase: 02
Module: Student Documents
Status: Not Started
---
## Tasks
- Add explicit file validation (Size < 5MB, Type: PDF/JPG/PNG) to `UploadStudentDocumentCommand`.
- Audit TenantId and SchoolId scoping in CQRS Handlers.
- Ensure LocalStorageService uses secure, scoped directories.
- Commit all staged files.

## Definition of Done
- [ ] API validation added.
- [ ] Tenant scoping verified.
- [ ] Code committed to `feat/03-student-documents`.

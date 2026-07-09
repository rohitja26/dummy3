# Phase-05-API
---
Purpose: Expose Student Document operations to clients
Scope: `Classivo.API`
Inputs: `Implementation-Plan.md`, `Gap-Analysis.md`
Outputs: `StudentDocumentsController.cs`
Dependencies: Phase 04 (Persistence)
Consumers: Web App, Mobile App
Version: 1.0.0
Status: In Progress
---
## 1. Definition of Ready
- [x] Phase 04 completed
- [x] Application layer handles CQRS for documents

## 2. Document Body
**Files to Modify/Create:**
- `src/Classivo.API/Controllers/v1/StudentDocumentsController.cs` [NEW]

**Requirements:**
- Expose `POST /api/v1/students/{studentId}/documents` for uploading.
- Expose `GET /api/v1/students/{studentId}/documents` for listing.
- Expose `GET /api/v1/students/{studentId}/documents/{id}/download` for downloading files.
- Expose `DELETE /api/v1/students/{studentId}/documents/{id}` for deletion.
- Map incoming standard HTTP files (IFormFile) to `Stream` for CQRS commands.

## 3. Validation Checklist
- [ ] Code compiles
- [ ] Endpoints structured as RESTful routes

## 4. Completion Checklist
- [ ] Output generated
- [ ] Trackers updated

## 5. Next Step
- **Next Document:** Phase-06-Testing.md

## 6. Related Documents
- [Implementation-Plan](file:///d:/Classivo/Classivo-Backend/development/Features/Student/Submodules/Student-Documents/Planning/Implementation-Plan.md)

## 7. Change History
| Date | Version | Author | Changes |
|---|---|---|---|
| 2026-07-05 | 1.0.0 | AI | Initial creation and execution |

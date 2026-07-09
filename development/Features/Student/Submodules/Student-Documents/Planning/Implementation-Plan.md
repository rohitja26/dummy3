# Implementation Plan: Student Documents

## Phase 01: Domain
**Goal:** Define the `StudentDocument` entity and related core domain components.
- Create `StudentDocument` entity inheriting `ISchoolEntity`, `SoftDeletableEntity`, and `AuditableEntity`.
- Create `DocumentType` enum (e.g., BirthCertificate, TransferCertificate, MedicalRecord, Other).
- Define Domain Events: `StudentDocumentUploadedEvent`, `StudentDocumentDeletedEvent`.

## Phase 02: Infrastructure (Storage)
**Goal:** Introduce file storage capabilities.
- Create `IStorageService` in Application/Common/Interfaces.
- Implement `LocalStorageService` in Infrastructure for MVP file storage.
- Update `IApplicationDbContext` to include `DbSet<StudentDocument>`.

## Phase 03: Application (CQRS)
**Goal:** Implement business logic for documents.
- Command: `UploadStudentDocumentCommand` (handles file metadata and storage delegation).
- Command: `DeleteStudentDocumentCommand` (soft-deletes entity, optionally delegates to storage service to remove file).
- Query: `GetStudentDocumentsQuery` (lists all documents for a student).
- Query: `DownloadStudentDocumentQuery` (retrieves the physical file stream/bytes).

## Phase 04: Persistence
**Goal:** Apply database schema updates.
- Create EntityTypeConfiguration for `StudentDocument` to enforce tenant filters and constraints.
- Generate EF Core Migration for `StudentDocuments`.

## Phase 05: API
**Goal:** Expose endpoints for the client.
- Create/Update `StudentDocumentsController`.
- Implement `POST /api/students/{studentId}/documents` (multipart/form-data).
- Implement `GET /api/students/{studentId}/documents`.
- Implement `GET /api/students/{studentId}/documents/{id}/download`.
- Implement `DELETE /api/students/{studentId}/documents/{id}`.

## Phase 06: Testing
**Goal:** Ensure correctness and tenant isolation.
- Write Unit Tests for CQRS Handlers.
- Write Integration Tests for `IStorageService` and `StudentDocumentsController`.
- Verify cross-tenant data leakage prevention.

## Phase 07: Documentation & Verification
**Goal:** Finalize module delivery.
- Update Postman Collection / Swagger.
- Update DevOS Trackers.
- Run `/verify` command sequence.
- Obtain sign-off.

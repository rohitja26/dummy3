# Architecture Review: Student Documents

## 1. Architectural Alignment
The proposed Student Documents module aligns with the ERP Master Blueprint and the overarching Clean Architecture principles of DevOS.

- **Domain Layer:** Will introduce a new `StudentDocument` entity implementing `ISchoolEntity` and `SoftDeletableEntity`.
- **Application Layer:** Will implement CQRS using MediatR for all document operations (Upload, Delete, Get).
- **Infrastructure Layer:** Requires an implementation for file storage (e.g., `IStorageService`).
- **API Layer:** Will expose RESTful endpoints under the Student controller or a dedicated Document controller, protected by JWT and tenant-aware middleware.

## 2. Data Tenancy
- The `StudentDocument` entity will implicitly inherit the `TenantId` via `ISchoolEntity`.
- EF Core Global Query Filters will ensure tenant isolation at the database level.
- Blob storage keys MUST include the `TenantId` in their path structure to prevent cross-tenant access to physical files (e.g., `tenant-{TenantId}/students/{StudentId}/documents/{DocumentId}`).

## 3. Auditing & Security
- Operations will trigger domain events that hook into the central `AuditLog` system.
- File uploads must validate MIME types (e.g., allow PDF, JPG, PNG; reject EXE, JS) before processing.

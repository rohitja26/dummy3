# Overview: Student Documents

## Purpose
The Student Documents module is part of the Student Ecosystem epic (Module 03). It provides the capability for School Admins and Receptionists to upload, manage, and verify student-related documents (e.g., birth certificates, transfer certificates, medical records) while strictly maintaining tenant isolation.

## Scope
**In Scope:**
- Uploading student documents to a secure storage mechanism.
- Storing document metadata in the database linked to the `Student` entity.
- Retrieving and viewing uploaded documents.
- Soft-deleting/archiving documents.
- Managing document categories/types.

**Out of Scope:**
- Staff/Teacher document management.
- Parent-uploaded documents (unless specified in requirements, assuming Admin only for MVP based on BRD FR-STU-04).
- OCR or automated document verification.

## Risk Register
| Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|
| Tenant Data Leakage | High | Low | Enforce `TenantId` filtering on all DB queries and strictly partition blob storage paths by `TenantId`. |
| Large File Uploads | Medium | Medium | Implement strict file size limits and allowed MIME types at the API Gateway/Controller level. |
| Storage Costs | Low | High | Implement document retention policies and compress images if necessary. |

## Open Questions
1. **Storage Mechanism:** Are we using Azure Blob Storage, AWS S3, or local file storage for the physical files? (Assuming a generic `IStorageService` interface for now).
2. **Virus Scanning:** Do we need to integrate a virus scanner for uploaded files?
3. **Document Retention:** What happens to the physical files when a `StudentDocument` entity is soft-deleted? Do we delete the blob or keep it?

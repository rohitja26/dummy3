# Requirements: Student Documents

## 1. Business Requirements
- **FR-STU-04:** School Admin/Receptionist can upload and manage student documents (birth certificate, previous transfer certificate, etc.).

## 2. Functional Requirements
- **Upload Document:** Authorized users can upload a file and associate it with a specific student and document type.
- **List Documents:** Authorized users can view all documents associated with a student.
- **Download Document:** Authorized users can download or view the physical document file.
- **Delete Document:** Authorized users can soft-delete a document record.
- **Document Types:** System should support various document types (e.g., Birth Certificate, Transfer Certificate, Medical Report, ID Proof).

## 3. Non-Functional Requirements
- **Security:** Documents must be strictly isolated by Tenant. A user from Tenant A must never access a document from Tenant B.
- **Performance:** Document upload/download should handle files up to 5MB efficiently.
- **Audit:** All create, update, and delete actions on documents must be logged via the standard Audit Logging mechanism.

## 4. Permissions
- `Permissions.StudentDocuments.View`
- `Permissions.StudentDocuments.Create`
- `Permissions.StudentDocuments.Update`
- `Permissions.StudentDocuments.Delete`

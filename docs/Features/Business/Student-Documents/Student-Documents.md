# Feature: Student Documents
---
Module: 03-Student-Documents
Epic: Student Ecosystem
Status: In Progress
---
## Overview
Enables secure upload, retrieval, and management of student-related documents (e.g., ID proofs, medical records, past academic records).

## Requirements
- Tenant and School isolation for all documents.
- Support for PDF, JPG, PNG formats.
- Maximum file size: 5MB.
- Local storage for MVP.

## Endpoints
- `POST /api/v1/students/{studentId}/documents` (Upload)
- `GET /api/v1/students/{studentId}/documents` (List)
- `GET /api/v1/students/{studentId}/documents/{id}/download` (Download)
- `DELETE /api/v1/students/{studentId}/documents/{id}` (Delete)

## Business Rules
- Only authorized school staff or the specific parent can access documents.
- Deleted documents are soft-deleted from the database, but files may be physically removed or archived depending on compliance.

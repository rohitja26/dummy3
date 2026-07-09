# Gap Analysis: Student Documents

## 1. Current State vs Required State
| Requirement | Current Repository State | Gap |
|---|---|---|
| Entity to store document metadata | Not Present | Need `StudentDocument` entity inheriting `ISchoolEntity`. |
| Physical file storage capability | Not Present | Need an `IStorageService` abstraction and at least a local implementation for development. |
| Upload API handling | Not Present | Need an API endpoint capable of processing `multipart/form-data` and passing streams/bytes to the Application layer safely. |
| Integration with Audit Log | Central mechanism exists | Need to ensure `StudentDocumentCreatedEvent` and `StudentDocumentDeletedEvent` are dispatched. |

## 2. Documentation Drift
- No documentation drift detected since this is a net-new module under the Student Ecosystem.

## 3. Required Database Changes
- Add `StudentDocuments` table.
- Define foreign key relationship with `Students` table.
- Required properties: `Id`, `TenantId`, `StudentId`, `DocumentType`, `FileName`, `FilePath`, `ContentType`, `FileSize`, `UploadedAt`, `UploadedBy`.

## 4. Risks & Blockers
- **Risk:** Implementing file uploads securely without exhausting server memory. (Mitigation: Use streamed uploads or strict file size limits in ASP.NET Core).
- **Blocker:** None currently.

## 5. Required Decisions
- How should we implement `IStorageService` initially? Local file system mapping is recommended for MVP, with the ability to inject Cloud Storage later.

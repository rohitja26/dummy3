# Audit Logging Design Document
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 03-LLD, 04-Database-Design
**Referenced By:** None

---

## 1. Purpose

This document defines the complete audit logging architecture: how audit entries are generated, what they contain, where they're stored, who can see them, and how they are searched. It is the authoritative reference for implementing the `AuditLoggingHandler` and the `GET /api/v1/audit-logs` query chain.

---

## 2. Architecture (Structural Guarantee Model)

### 2.1 Core Design Principle

Audit logging in this system is a **structural guarantee**, not a developer discipline:

```mermaid
flowchart LR
    CMD["Command Handler<br/>(any module)"]
    DE["Domain Event<br/>(e.g. StudentCreatedEvent)"]
    ALH["AuditLoggingHandler<br/>(single universal subscriber)"]
    ADB["AuditLogs table<br/>(insert-only)"]

    CMD -->|"raises on every mutation"| DE
    DE -->|"MediatR INotification"| ALH
    ALH -->|"INSERT — never UPDATE/DELETE"| ADB
```

The `AuditLoggingHandler` subscribes to the base `IDomainEvent` interface — not individual event types. This means every new Command Handler that follows the domain event pattern (LLD Section 2.5) is automatically covered by audit logging with zero additional wiring required. There is no "remember to add audit logging" checklist item.

### 2.2 Execution Order & Transaction Boundary

```mermaid
sequenceDiagram
    participant H as Command Handler
    participant UoW as Unit of Work
    participant MED as DomainEventDispatchBehavior
    participant ALH as AuditLoggingHandler

    H->>H: Mutate entities, raise domain events
    H->>UoW: SaveChangesAsync() — business data commits
    UoW-->>H: Committed
    H-->>MED: Return result
    MED->>MED: Collect domain events raised during handling
    MED->>ALH: Publish each IDomainEvent
    ALH->>ALH: Build AuditLog entry
    ALH->>ADB: INSERT AuditLog (separate write — intentionally outside the business transaction)
```

**Critical decision:** The audit log write is **outside** the business transaction, not wrapped in it. This is intentional:

- **Rationale:** If the audit INSERT fails, the business transaction should not be rolled back. A fee payment that was successfully recorded must not be reversed because the audit log table was momentarily unreachable. The audit failure is logged to a structured application log as a high-severity alert, but it does not fail the user's request.
- **Tradeoff:** Extremely rare scenario where a business action succeeds but no audit record exists for it.
- **Mitigation:** The database-level INSERT-only permission grant on `AuditLogs` (DB Design Section 7) and the health-check monitoring (09-Deployment-DevOps) reduce the probability of audit write failure to near-zero in practice; this is a tolerated residual risk, not an ignored one.

---

## 3. Audit Log Data Model

From 04-Database-Design Section 4.10, reproduced and annotated here for operational clarity:

| Column | Type | Rules | Notes |
|---|---|---|---|
| `Id` | GUID | PK, insert-only | `NEWSEQUENTIALID()` — ordered for efficient time-range queries |
| `SchoolId` | GUID | Nullable FK → Schools | `NULL` for platform-level actions (vendor team actions on `admin.smsplatform.com`) |
| `UserId` | GUID | NOT NULL FK → Users | Actor who performed the action |
| `RoleId` | GUID | Nullable FK → Roles | Role at time of action; nullable because a user could theoretically be in a transitional state |
| `RoleNameSnapshot` | NVARCHAR(100) | NOT NULL | Immutable text copy of the role name at the time of the action — survives role renames |
| `Action` | NVARCHAR(100) | NOT NULL | Structured action string: `Entity.Verb` format (see Section 4) |
| `EntityName` | NVARCHAR(100) | NOT NULL | Name of the entity type affected (e.g., `Student`, `FeePayment`) |
| `EntityId` | GUID | NOT NULL | ID of the specific entity affected |
| `OldValue` | NVARCHAR(MAX) | Nullable | JSON snapshot of the entity's state *before* the action |
| `NewValue` | NVARCHAR(MAX) | Nullable | JSON snapshot of the entity's state *after* the action |
| `IPAddress` | NVARCHAR(50) | NOT NULL | Extracted from `HttpContext.Connection.RemoteIpAddress` after reverse-proxy forwarding headers |
| `UserAgent` | NVARCHAR(500) | Nullable | `User-Agent` header |
| `CreatedAt` | DATETIME2 | NOT NULL, `SYSUTCDATETIME()` | Always UTC; no standard audit columns on this table itself |

**No `RowVersion`, no `IsDeleted`, no `UpdatedAt`/`UpdatedBy`:** this table intentionally omits all mutable columns from the `[StandardAuditColumns]` template. An audit log row is created once and never modified.

### 3.1 OldValue / NewValue Serialization

Both are serialized as JSON objects containing only **non-sensitive fields** — password hashes, MFA secrets, and raw tokens are **never** included in audit log snapshots.

For scalar changes (e.g., correcting an attendance status):
```json
// OldValue
{ "status": 2, "correctionReason": null }

// NewValue
{ "status": 4, "correctionReason": "Student had documented medical appointment" }
```

For creation events, `OldValue = null`. For deletion (soft-delete) events, `NewValue = null` (no state to snapshot after deletion). For complex entities (Student profile update), only changed fields are included in `NewValue`, not the full object — this keeps `NVARCHAR(MAX)` storage reasonable and focuses audit search on what actually changed.

### Decision Block: Full Object Snapshot vs. Changed Fields Only

- **Assumption:** For a solo developer, full-object snapshots are simpler to implement (serialize the whole entity before and after) but create disproportionately large audit records for entities with many fields (Student, School).
- **Design Decision:** For **create/delete** events, include full entity snapshot (since it's the complete record). For **update** events, include only the changed fields detected by EF Core's change tracker (`ChangeTracker.Entries()` delta comparison).
- **Tradeoffs:** Requires slightly more implementation logic on the update path; payoff is audit records that are dramatically easier to read (a "2 fields changed" record vs. a 40-field dump where you must diff manually).
- **Alternatives Considered:** External diff library — rejected as an unnecessary dependency; EF Core's own change tracker already exposes original/current values per property.

---

## 4. Action String Catalogue

All `Action` values follow the `Entity.Verb` convention. This is the complete MVP catalogue:

### 4.1 Authentication Actions
```
Auth.LoginSuccess
Auth.LoginFailed
Auth.Logout
Auth.MfaEnabled
Auth.MfaDisabled
Auth.MfaChallengeFailed
Auth.PasswordResetRequested
Auth.PasswordResetCompleted
Auth.AccountActivated
Auth.AccountLocked
Auth.TokenRefreshed
```

### 4.2 Platform Actions
```
Platform.SchoolOnboarded
Platform.SchoolUpdated
Platform.SchoolActivated
Platform.SchoolDeactivated
Platform.SubscriptionTransitioned
Platform.ServiceAdded
Platform.ServiceRemoved
Platform.AdminCreated
Platform.AdminUpdated
Platform.AdminDeactivated
Platform.PlatformAccessedSchoolData    -- elevated platform-user access to school data
```

### 4.3 School Actions
```
School.ProfileUpdated
School.BrandingUpdated
```

### 4.4 User & RBAC Actions
```
User.Created
User.Updated
User.Deactivated
User.RoleAssigned
User.RoleRemoved
User.PasswordChanged
```

### 4.5 Academic Structure Actions
```
AcademicYear.Created
AcademicYear.Updated
AcademicYear.SetActive
AcademicYear.Closed
ClassRoom.Created
ClassRoom.Updated
ClassRoom.Archived
Section.Created
Section.Updated
Subject.Created
Subject.Updated
Subject.Deactivated
```

### 4.6 People Actions
```
Student.Created
Student.Updated
Student.Deactivated
Student.Promoted
Student.DocumentUploaded
Student.DocumentRemoved
Teacher.Created
Teacher.Updated
Teacher.Deactivated
Teacher.SubjectAssigned
Teacher.SubjectUnassigned
Parent.Created
Parent.Updated
Parent.Invited
Parent.AccountActivated
Parent.StudentLinked
```

### 4.7 Academic Operations Actions
```
Attendance.Marked               -- bulk; EntityId = SectionId; NewValue = count of records
Attendance.Corrected            -- EntityId = Attendance.Id; OldValue/NewValue = status delta
Exam.Created
Exam.Updated
Marks.Entered                   -- EntityId = ExamSubject.Id; bulk marks
Marks.Revised                   -- EntityId = Mark.Id; revision with reason
ReportCard.Generated
Assignment.Created
Assignment.Updated
Assignment.Submitted
LeaveRequest.Submitted
LeaveRequest.Approved
LeaveRequest.Rejected
```

### 4.8 Financial Actions
```
FeeStructure.Created
FeeStructure.Updated
FeeInstallments.Generated
Fee.PaymentRecorded             -- highest compliance importance
Fee.ReceiptGenerated
```

---

## 5. Audit Log Generator — Implementation

### 5.1 IDomainEvent Interface

```csharp
public interface IDomainEvent : INotification
{
    Guid EntityId       { get; }
    string EntityName   { get; }
    string Action       { get; }
    object? OldValue    { get; }   // nullable — null on Create events
    object? NewValue    { get; }   // nullable — null on Delete events
}
```

### 5.2 Example Domain Event

```csharp
public record StudentCreatedEvent : IDomainEvent
{
    public Guid EntityId    => Student.Id;
    public string EntityName => "Student";
    public string Action    => "Student.Created";
    public object? OldValue => null;
    public object? NewValue => new {
        Student.FirstName, Student.LastName, Student.AdmissionNumber
    };

    public Student Student { get; init; }
}
```

### 5.3 AuditLoggingHandler

```csharp
public class AuditLoggingHandler : INotificationHandler<IDomainEvent>
{
    private readonly AppDbContext _db;
    private readonly ICurrentUserService _currentUser;  // resolves UserId, RoleId, SchoolId, IP, UserAgent from HttpContext

    public AuditLoggingHandler(AppDbContext db, ICurrentUserService currentUser)
    {
        _db = db;
        _currentUser = currentUser;
    }

    public async Task Handle(IDomainEvent notification, CancellationToken ct)
    {
        try
        {
            var auditLog = new AuditLog
            {
                Id               = Guid.NewGuid(),
                SchoolId         = _currentUser.SchoolId,        // null for Platform users
                UserId           = _currentUser.UserId,
                RoleId           = _currentUser.RoleId,
                RoleNameSnapshot = _currentUser.RoleName,        // snapshot at time of action
                Action           = notification.Action,
                EntityName       = notification.EntityName,
                EntityId         = notification.EntityId,
                OldValue         = notification.OldValue is null ? null
                                   : JsonSerializer.Serialize(notification.OldValue),
                NewValue         = notification.NewValue is null ? null
                                   : JsonSerializer.Serialize(notification.NewValue),
                IPAddress        = _currentUser.IpAddress,
                UserAgent        = _currentUser.UserAgent,
                CreatedAt        = DateTime.UtcNow
            };

            // Direct context write — bypass UoW to avoid entanglement with business transaction
            await _db.AuditLogs.AddAsync(auditLog, ct);
            await _db.SaveChangesAsync(ct);
        }
        catch (Exception ex)
        {
            // Audit failure must NOT propagate — log at Error severity and continue
            // Business transaction has already committed at this point
            Log.Error(ex, "AUDIT WRITE FAILURE — Action: {Action}, EntityId: {EntityId}",
                notification.Action, notification.EntityId);
            // In production: emit a high-severity metric/alert (09-Deployment-DevOps)
        }
    }
}
```

### 5.4 ICurrentUserService

```csharp
public interface ICurrentUserService
{
    Guid UserId          { get; }
    Guid? SchoolId       { get; }   // null for Platform users
    Guid? RoleId         { get; }
    string RoleName      { get; }   // snapshot — from permission cache
    string IpAddress     { get; }
    string? UserAgent    { get; }
    string TenantType    { get; }   // "Platform" | "School"
}
```

Implemented in Infrastructure layer, resolves from `IHttpContextAccessor`. This is the same service that `TenantAuthorizationBehavior` uses (LLD Section 2.2) — single source of truth for caller context.

---

## 6. Storage Strategy

| Aspect | MVP Decision | Future Path |
|---|---|---|
| Database | Same SQL Server instance as business data (`SMS_PROD`) | Separate `AUDIT_DB` or dedicated Audit Service (per DB Architecture Decisions v1.0 Section 8) |
| Table | `AuditLogs` — insert-only, no FK dependents | Same table can be migrated as-is; zero coupling means no business schema changes required |
| Application SQL login | `INSERT`, `SELECT` only on `AuditLogs` — no `UPDATE`/`DELETE` | Same permission model applies in any target datastore |
| Write pattern | Synchronous, post-commit, in `AuditLoggingHandler` | Could move to async queue (SQS/ServiceBus) if volume demands it |
| Partitioning | None for MVP | Add monthly partition function on `CreatedAt` when table exceeds 10M rows |
| Backups | Covered by the database-level backup strategy (09-Deployment-DevOps) | Separate backup job if audit table moves to its own DB |

---

## 7. Retention Strategy

- **MVP:** Indefinite retention. No automatic purge. No archival job. Acceptable at <100 schools with <500 auditable-event users.
- **First review trigger:** When `AuditLogs` exceeds 5 million rows or 10 GB, whichever comes first — review in Platform Portal analytics dashboard.
- **Future archival policy (if triggered):** Rows older than 2 years are moved to a cold-storage table (`AuditLogs_Archive`) or exported to Azure Blob/S3 as JSONL files by a scheduled job. The policy is *archive*, never *delete* (FR-AUD-03 prohibits deletion).
- **Legal note (traced to NFR-13):** Any retention policy must be evaluated against applicable data protection obligations before implementation. This document reserves the architectural path; legal review is out of scope for MVP.

---

## 8. Visibility Rules & Query Design

### 8.1 Visibility by Role

| Role | Visible scope |
|---|---|
| `Super Admin` | All rows (no `SchoolId` filter) |
| `Admin` | All rows (no `SchoolId` filter, accessed via `Platform.ViewAnySchool`) |
| `Support Executive` | All rows, read-only (no modification ever possible) |
| `School Admin` | Only rows where `SchoolId = caller.SchoolId` |
| All other school roles | No access to audit logs |

This is enforced by the API permission + EF Core Global Query Filter combination (HLD Section 6.3). The Global Query Filter applies `SchoolId = caller.SchoolId` automatically for School Portal queries; Platform Portal queries use `IPlatformQueryService` which can scope to any school or query across all schools.

### 8.2 Query Handler Design

```csharp
// School portal audit query
public record GetSchoolAuditLogsQuery(
    int Page, int PageSize,
    DateTime? FromDate, DateTime? ToDate,
    Guid? UserId, string? EntityName, Guid? EntityId, string? Action
) : IQuery<PagedResult<AuditLogResponse>>;
```

```csharp
// Platform portal audit query — can specify SchoolId or leave null for all schools
public record GetPlatformAuditLogsQuery(
    int Page, int PageSize,
    Guid? SchoolId,                // null = all schools
    DateTime? FromDate, DateTime? ToDate,
    Guid? UserId, string? EntityName, Guid? EntityId, string? Action
) : IQuery<PagedResult<AuditLogResponse>>;
```

### 8.3 Search & Filtering

Full-text search on `OldValue`/`NewValue` is **not** required for MVP (SQL Server full-text indexing has setup overhead). The following indexed filters are sufficient:

```
SchoolId + CreatedAt DESC         (primary index — time-range drill-down)
EntityName + EntityId             (secondary index — "show me all audit events for student X")
```

Plus query-time filtering on `Action` and `UserId` (non-indexed, but with `SchoolId` + date range already narrowing the row set, these are fast enough at MVP scale).

### 8.4 AuditLogResponse DTO

```typescript
interface AuditLogResponse {
  id: string;
  schoolId: string | null;
  userId: string;
  userEmail: string;             // joined from Users table at query time
  roleName: string;              // from RoleNameSnapshot (not joined)
  action: string;
  entityName: string;
  entityId: string;
  oldValue: object | null;       // deserialized JSON
  newValue: object | null;
  ipAddress: string;
  userAgent: string | null;
  createdAt: string;             // ISO 8601 UTC
  // Computed by backend for display:
  actionLabel: string;           // Human-readable: "Student Created" vs "Student.Created"
}
```

---

## 9. Audit Log UI Design (cross-reference to 06-Frontend-Architecture)

### Platform Portal Audit Page

- Searchable by: date range, school (dropdown), entity type, action, user.
- Sortable by: `createdAt` only (the most useful sort for investigation).
- Drill-down: clicking a row shows expanded `OldValue`/`NewValue` side-by-side diff.
- No export in MVP (audit logs are for internal investigation, not school-facing reports). Revisit if a compliance use case requires it.

### School Portal Audit Page

- School Admin only (enforced by `Audit.ViewSchool` permission).
- Same filter options but scoped to own school automatically.
- No school-selection dropdown (scoped by auth, not by choice).

---

## 10. Special Audit Scenarios

### 10.1 Authentication Events

Authentication events fire in the `LoginCommandHandler` (before or after the handler finishes) because there's no "business entity" being mutated — the `User.FailedLoginCount` change is a side effect, not the primary event. Authentication events raise their own `IDomainEvent` subclasses (`LoginSuccessEvent`, `LoginFailedEvent`) with `EntityName = "User"` and `EntityId = user.Id`.

For failed logins where the user is not found (email doesn't exist in the school), `UserId` is set to a system-sentinel GUID and `EntityId` is set to `Guid.Empty`, with `NewValue = { "email": "attempted@email.com" }`. This enables a "failed login attempt" investigation query without storing a valid UserId.

### 10.2 Bulk Operations

Attendance marking (a bulk operation for a whole section) produces one `Attendance.Marked` event with:
- `EntityId = sectionId` (not individual student IDs — there could be 60)
- `NewValue = { "date": "2026-06-21", "studentCount": 45, "presentCount": 42, "summary": {...} }`

Individual student attendance records are queryable via the `GET /api/v1/attendance` endpoint with student-level filtering. The audit event captures the *operation*, not the complete record-level delta.

### 10.3 Marks Revision

Marks revision is the highest-stakes individual audit record in the system. It always includes:
- `OldValue = { "obtainedMarks": 72.0, "enteredBy": "teacher-uuid" }`
- `NewValue = { "obtainedMarks": 88.5, "enteredBy": "teacher-uuid", "revisedBy": "teacher-uuid", "revisionReason": "..." }`

The handler enforces that `RevisionReason` is non-null before accepting the command (LLD Section 3.6 `Mark.Revise()` domain method) — the audit record then inherits this guarantee.

### 10.4 Platform-Elevated Access

Every call to `IPlatformQueryService` to read a specific school's data (from Admin/Support Executive) generates a `Platform.PlatformAccessedSchoolData` audit entry with:
- `SchoolId` = the school being accessed
- `UserId` = the platform user accessing it
- `NewValue = { "queriedResource": "Students", "schoolId": "..." }`

This creates a complete access trail for vendor-team activity on tenant data, satisfying both internal governance and any future compliance audit requirement.

---

## 11. Risks

| Risk | Mitigation |
|---|---|
| Audit write failure silently drops coverage | `AuditLoggingHandler` catch block emits a structured log at `Error` severity + metric alert (see 09-Deployment-DevOps); a dashboard alert fires if error count > 0 in any hour |
| `OldValue`/`NewValue` JSON includes PII fields that should not be in audit logs | An explicit field exclusion list (`AuditSafeSerializer`) is used instead of raw entity serialization; `PasswordHash`, `MfaSecret`, `RefreshTokenHash` are unconditionally excluded |
| Very high-frequency audit writes (100 schools × 500 users × high-activity day) overload the shared SQL Server | Audit table `SchoolId + CreatedAt` index is the primary protection; if write throughput becomes an issue, extract `AuditLoggingHandler` to publish to a queue (SQS/ServiceBus) with a background consumer — no domain event shape changes required |
| `EntityId = Guid.Empty` for failed-login-user-not-found records makes index lookup ambiguous | Filtering by `Action = 'Auth.LoginFailed'` and `EntityId = Guid.Empty` gives a clean "unknown user login attempt" query; documented as a known convention, not a bug |

---

## 12. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial Audit Logging Design Document |

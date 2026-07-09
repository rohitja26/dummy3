# RBAC & Permission Design
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 03-LLD, 04-Database-Design
**Referenced By:** 06-Frontend-Architecture, 07-API-Design

---

## 1. Purpose

This document defines the complete role catalogue, permission catalogue, permission matrix, and authorization enforcement strategy for both portals. It is the single source of truth for what every role can do — consuming documents (frontend routing, API endpoint guards) reference this rather than defining their own authorization logic.

---

## 2. Authorization Model

The system implements **Permission-Based Access Control (PBAC) on top of RBAC scaffolding**:

- A **Role** is a named bundle of **Permissions** stored in the database.
- All authorization checks — in the UI (hiding/disabling elements) and at the API (rejecting unauthorized calls) — evaluate **Permission strings**, never role names.
- This distinction is what satisfies FR-RBAC-01/02 and makes future custom roles (BRD Section 9) additive: a new role is a new row with a new bundle, no code change.

### Permission String Format

```
Resource.Action
```

Examples: `Student.View`, `Student.Create`, `Fee.RecordPayment`, `Audit.ViewSchool`, `Platform.ManageSchools`.

Both `Resource` and `Action` are stored as discrete columns in the `Permissions` table with a `Code` computed column (04-Database-Design Section 4.1) — this satisfies Open Item #2 from that document: the separate columns enable a future role-builder UI to group permissions by `Resource` without parsing the `Code` string.

---

## 3. Role Catalogue

### 3.1 Platform Portal Roles (TenantType = Platform)

| Role | System Name | IsSystemRole | Max Count | Description |
|---|---|---|---|---|
| Super Admin | `SuperAdmin` | Yes | 2 | Absolute platform authority. Full access to all capabilities including school activation/deactivation and platform settings. |
| Admin | `Admin` | Yes | Unlimited | Vendor operations staff. Manages school onboarding, subscriptions, and support escalations. No platform-config access. |
| Support Executive | `SupportExecutive` | Yes | Unlimited | Read-only support access. Can view school data and logs for troubleshooting. No billing or configuration write access. |

### 3.2 School Portal Roles (TenantType = School)

| Role | System Name | IsSystemRole | Description |
|---|---|---|---|
| School Admin | `SchoolAdmin` | Yes | Full operational authority within their own school. Cannot touch platform-level data. |
| Teacher | `Teacher` | Yes | Manages attendance, assignments, and marks for assigned classes/subjects only. |
| Accountant | `Accountant` | Yes | Fee collection, receipts, installment management, and financial reporting. |
| Receptionist | `Receptionist` | Yes | Student registration and records. No academic or financial access. |
| Parent | `Parent` | Yes | Read-only view of their linked student(s) data. |
| Student | `Student` | Yes | Read-only view of own assignments, results, and attendance. |

---

## 4. Permission Catalogue

### Decision Block: Granularity Level

- **Assumption:** Too coarse (e.g., a single `Fee.Access` permission) forces all fee staff into one bucket. Too granular (e.g., `Fee.ViewInstallmentLineItem`) creates an unusable matrix of 200+ permissions.
- **Design Decision:** Permissions are defined at the **operation level** — one permission per meaningful user action, grouped by resource. The result is ~65 permissions for MVP, expandable per module.
- **Alternatives Considered:** Field-level permissions (rejected — enormous complexity for no MVP requirement); page-level permissions (rejected — too coarse to support the Teacher-can-only-see-assigned-classes scoping requirement from FR-TCH-03).

### 4.1 Platform Permissions (Resource prefix: `Platform`)

| Code | Description |
|---|---|
| `Platform.ManageSuperAdmins` | Create/update/deactivate Super Admin accounts |
| `Platform.ManageAdmins` | Create/update/deactivate Admin and Support Executive accounts |
| `Platform.OnboardSchool` | Create new school tenants |
| `Platform.UpdateSchool` | Update school profile and configuration |
| `Platform.ActivateSchool` | Activate a deactivated school |
| `Platform.DeactivateSchool` | Deactivate an active school |
| `Platform.ManageSubscriptions` | Create, update, and transition subscription state |
| `Platform.ManageServices` | Add/remove services on a school's subscription |
| `Platform.ViewAnalytics` | View platform-wide analytics dashboard |
| `Platform.ViewSettings` | View platform configuration settings |
| `Platform.UpdateSettings` | Update platform configuration settings |

### 4.2 Audit Permissions

| Code | Description |
|---|---|
| `Audit.ViewSchool` | View audit logs scoped to own school (School Admin) |
| `Audit.ViewAnySchool` | View audit logs for any specific school (Admin) |
| `Audit.ViewAll` | View entire platform audit history (Super Admin) |

### 4.3 School Management Permissions

| Code | Description |
|---|---|
| `School.ViewProfile` | View school profile and branding |
| `School.UpdateProfile` | Update school name, address, contact |
| `School.UpdateBranding` | Update logo and theme color |

### 4.4 User Management Permissions

| Code | Description |
|---|---|
| `User.View` | View user list and profiles within school |
| `User.Create` | Create new school user accounts |
| `User.Update` | Update existing user accounts |
| `User.Deactivate` | Deactivate user accounts |
| `User.AssignRole` | Assign or change user roles |

### 4.5 Student Permissions

| Code | Description |
|---|---|
| `Student.View` | View student list and profiles |
| `Student.Create` | Register new students |
| `Student.Update` | Update student profiles |
| `Student.Deactivate` | Deactivate student records |
| `Student.Promote` | Promote students to next academic year |
| `Student.ViewOwn` | View own student profile (Student role) |
| `Student.ManageDocuments` | Upload and manage student documents |

### 4.6 Parent Permissions

| Code | Description |
|---|---|
| `Parent.View` | View parent accounts and student links |
| `Parent.Create` | Create parent accounts |
| `Parent.Update` | Update parent profiles |
| `Parent.Invite` | Send parent invitation emails |
| `Parent.ViewLinkedStudents` | View own linked students' data (Parent role) |

### 4.7 Teacher Permissions

| Code | Description |
|---|---|
| `Teacher.View` | View teacher list and profiles |
| `Teacher.Create` | Create teacher accounts |
| `Teacher.Update` | Update teacher profiles |
| `Teacher.Deactivate` | Deactivate teacher accounts |
| `Teacher.AssignSubject` | Assign subjects and classes to teachers |

### 4.8 Academic Structure Permissions

| Code | Description |
|---|---|
| `AcademicYear.View` | View academic years |
| `AcademicYear.Manage` | Create, update, set active academic year |
| `ClassRoom.View` | View classes and sections |
| `ClassRoom.Manage` | Create, update, archive classes and sections |
| `Subject.View` | View subjects |
| `Subject.Manage` | Create, update, deactivate subjects |

### 4.9 Attendance Permissions

| Code | Description |
|---|---|
| `Attendance.Mark` | Mark daily attendance for a class/section |
| `Attendance.Correct` | Correct previously submitted attendance (with reason) |
| `Attendance.ViewClass` | View attendance for any class in the school |
| `Attendance.ViewOwn` | View own attendance (Student role) |
| `Attendance.ViewLinked` | View attendance for linked students (Parent role) |

### 4.10 Examination Permissions

| Code | Description |
|---|---|
| `Exam.View` | View exam list |
| `Exam.Create` | Create exams |
| `Exam.Update` | Update exam details |
| `Exam.EnterMarks` | Enter marks for assigned subjects |
| `Exam.ReviseMarks` | Revise submitted marks (with reason) |
| `Exam.ViewResults` | View marks and results for any student in school |
| `Exam.ViewOwnResults` | View own results (Student role) |
| `Exam.ViewLinkedResults` | View linked student results (Parent role) |
| `Exam.GenerateReportCard` | Generate individual/bulk report cards |
| `Exam.ViewReportCard` | View any student's report card |
| `Exam.ViewOwnReportCard` | View own report card (Student role) |
| `Exam.ViewLinkedReportCard` | View linked student report card (Parent role) |

### 4.11 Fee Permissions

| Code | Description |
|---|---|
| `Fee.ViewStructure` | View fee structures |
| `Fee.ManageStructure` | Define and update fee structures |
| `Fee.ViewInstallments` | View fee installments for any student |
| `Fee.RecordPayment` | Record fee payments (cash/UPI) |
| `Fee.ViewPaymentHistory` | View payment history |
| `Fee.ViewOwnFees` | View own fee dues and history (Student via Parent portal) |
| `Fee.ViewLinkedFees` | View linked student fees (Parent role) |
| `Fee.ViewReports` | View financial reports (collections, defaulters) |
| `Fee.ExportReports` | Export financial reports |

### 4.12 Assignment Permissions

| Code | Description |
|---|---|
| `Assignment.Create` | Create assignments |
| `Assignment.Update` | Update assignments |
| `Assignment.ViewClass` | View all assignments for a class |
| `Assignment.ViewOwn` | View own assignments (Student role) |
| `Assignment.TrackSubmissions` | View submission status across a class |

### 4.13 Leave Permissions

| Code | Description |
|---|---|
| `Leave.Request` | Submit leave requests |
| `Leave.Approve` | Approve or reject leave requests |
| `Leave.View` | View all leave requests in school |
| `Leave.ViewOwn` | View own leave requests |

### 4.14 Communication Permissions

| Code | Description |
|---|---|
| `Notification.View` | View own notifications |
| `Notification.Send` | Send notifications to users (future) |

### 4.15 Reporting Permissions

| Code | Description |
|---|---|
| `Report.ViewStudentList` | View and export student list |
| `Report.ViewAttendance` | View and export attendance reports |
| `Report.ViewExam` | View and export exam reports |
| `Report.ViewFinancial` | View and export financial reports (Accountant/School Admin) |

---

## 5. Permission Matrix

Legend: **✓** = granted, **—** = not granted, **~** = own/linked data only

### 5.1 Platform Portal Matrix

| Permission | SuperAdmin | Admin | SupportExec |
|---|:---:|:---:|:---:|
| `Platform.ManageSuperAdmins` | ✓ | — | — |
| `Platform.ManageAdmins` | ✓ | — | — |
| `Platform.OnboardSchool` | ✓ | ✓ | — |
| `Platform.UpdateSchool` | ✓ | ✓ | — |
| `Platform.ActivateSchool` | ✓ | ✓ | — |
| `Platform.DeactivateSchool` | ✓ | — | — |
| `Platform.ManageSubscriptions` | ✓ | ✓ | — |
| `Platform.ManageServices` | ✓ | ✓ | — |
| `Platform.ViewAnalytics` | ✓ | ✓ | — |
| `Platform.ViewSettings` | ✓ | ✓ | — |
| `Platform.UpdateSettings` | ✓ | — | — |
| `Audit.ViewAll` | ✓ | — | — |
| `Audit.ViewAnySchool` | ✓ | ✓ | ✓ |

### 5.2 School Portal Matrix

| Permission | SchoolAdmin | Teacher | Accountant | Receptionist | Parent | Student |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| `School.ViewProfile` | ✓ | ✓ | ✓ | ✓ | — | — |
| `School.UpdateProfile` | ✓ | — | — | — | — | — |
| `School.UpdateBranding` | ✓ | — | — | — | — | — |
| `User.View` | ✓ | — | — | — | — | — |
| `User.Create` | ✓ | — | — | — | — | — |
| `User.Update` | ✓ | — | — | — | — | — |
| `User.Deactivate` | ✓ | — | — | — | — | — |
| `User.AssignRole` | ✓ | — | — | — | — | — |
| `Student.View` | ✓ | ✓ | ✓ | ✓ | — | — |
| `Student.Create` | ✓ | — | — | ✓ | — | — |
| `Student.Update` | ✓ | — | — | ✓ | — | — |
| `Student.Deactivate` | ✓ | — | — | — | — | — |
| `Student.Promote` | ✓ | — | — | — | — | — |
| `Student.ViewOwn` | — | — | — | — | — | ✓ |
| `Student.ManageDocuments` | ✓ | — | — | ✓ | — | — |
| `Parent.View` | ✓ | — | — | ✓ | — | — |
| `Parent.Create` | ✓ | — | — | ✓ | — | — |
| `Parent.Update` | ✓ | — | — | — | — | — |
| `Parent.Invite` | ✓ | — | — | ✓ | — | — |
| `Parent.ViewLinkedStudents` | — | — | — | — | ✓ | — |
| `Teacher.View` | ✓ | — | — | — | — | — |
| `Teacher.Create` | ✓ | — | — | — | — | — |
| `Teacher.Update` | ✓ | — | — | — | — | — |
| `Teacher.Deactivate` | ✓ | — | — | — | — | — |
| `Teacher.AssignSubject` | ✓ | — | — | — | — | — |
| `AcademicYear.View` | ✓ | ✓ | ✓ | ✓ | — | — |
| `AcademicYear.Manage` | ✓ | — | — | — | — | — |
| `ClassRoom.View` | ✓ | ✓ | ✓ | ✓ | — | — |
| `ClassRoom.Manage` | ✓ | — | — | — | — | — |
| `Subject.View` | ✓ | ✓ | — | — | — | — |
| `Subject.Manage` | ✓ | — | — | — | — | — |
| `Attendance.Mark` | ✓ | ✓ | — | — | — | — |
| `Attendance.Correct` | ✓ | ✓ | — | — | — | — |
| `Attendance.ViewClass` | ✓ | ✓ | — | — | — | — |
| `Attendance.ViewOwn` | — | — | — | — | — | ✓ |
| `Attendance.ViewLinked` | — | — | — | — | ✓ | — |
| `Exam.View` | ✓ | ✓ | — | — | — | — |
| `Exam.Create` | ✓ | — | — | — | — | — |
| `Exam.Update` | ✓ | — | — | — | — | — |
| `Exam.EnterMarks` | ✓ | ✓ | — | — | — | — |
| `Exam.ReviseMarks` | ✓ | ✓ | — | — | — | — |
| `Exam.ViewResults` | ✓ | ✓ | — | — | — | — |
| `Exam.ViewOwnResults` | — | — | — | — | — | ✓ |
| `Exam.ViewLinkedResults` | — | — | — | — | ✓ | — |
| `Exam.GenerateReportCard` | ✓ | ✓ | — | — | — | — |
| `Exam.ViewReportCard` | ✓ | ✓ | — | — | — | — |
| `Exam.ViewOwnReportCard` | — | — | — | — | — | ✓ |
| `Exam.ViewLinkedReportCard` | — | — | — | — | ✓ | — |
| `Fee.ViewStructure` | ✓ | — | ✓ | — | — | — |
| `Fee.ManageStructure` | ✓ | — | ✓ | — | — | — |
| `Fee.ViewInstallments` | ✓ | — | ✓ | — | — | — |
| `Fee.RecordPayment` | ✓ | — | ✓ | — | — | — |
| `Fee.ViewPaymentHistory` | ✓ | — | ✓ | — | — | — |
| `Fee.ViewLinkedFees` | — | — | — | — | ✓ | — |
| `Fee.ViewReports` | ✓ | — | ✓ | — | — | — |
| `Fee.ExportReports` | ✓ | — | ✓ | — | — | — |
| `Assignment.Create` | ✓ | ✓ | — | — | — | — |
| `Assignment.Update` | ✓ | ✓ | — | — | — | — |
| `Assignment.ViewClass` | ✓ | ✓ | — | — | — | — |
| `Assignment.ViewOwn` | — | — | — | — | — | ✓ |
| `Assignment.TrackSubmissions` | ✓ | ✓ | — | — | — | — |
| `Leave.Request` | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| `Leave.Approve` | ✓ | — | — | — | — | — |
| `Leave.View` | ✓ | — | — | — | — | — |
| `Leave.ViewOwn` | — | ✓ | ✓ | ✓ | ✓ | — |
| `Notification.View` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `Report.ViewStudentList` | ✓ | ✓ | ✓ | ✓ | — | — |
| `Report.ViewAttendance` | ✓ | ✓ | — | — | — | — |
| `Report.ViewExam` | ✓ | ✓ | — | — | — | — |
| `Report.ViewFinancial` | ✓ | — | ✓ | — | — | — |
| `Audit.ViewSchool` | ✓ | — | — | — | — | — |

---

## 6. Portal Access Matrix

```mermaid
flowchart LR
    subgraph Platform["admin.smsplatform.com"]
        SA[Super Admin]
        A[Admin]
        SE[Support Executive]
    end
    subgraph School["schoolname.smsplatform.com"]
        SCA[School Admin]
        T[Teacher]
        AC[Accountant]
        R[Receptionist]
        P[Parent]
        ST[Student]
    end

    SA -->|"TenantType=Platform"| Platform
    A -->|"TenantType=Platform"| Platform
    SE -->|"TenantType=Platform"| Platform
    SCA -->|"TenantType=School"| School
    T -->|"TenantType=School"| School
    AC -->|"TenantType=School"| School
    R -->|"TenantType=School"| School
    P -->|"TenantType=School"| School
    ST -->|"TenantType=School"| School
```

**Rule:** A user with `TenantType=Platform` who attempts to access `schoolname.smsplatform.com` receives a 401. A user with `TenantType=School` who attempts to access `admin.smsplatform.com` receives a 401. This check is in the `TenantAuthorizationBehavior` pipeline step (LLD Section 2.2), before any permission check.

---

## 7. Route Authorization Strategy (Frontend)

Full implementation detail in **06-Frontend-Architecture**; the authorization contract defined here is:

```typescript
// Permission-checking hook — the ONLY authorization primitive used in UI code.
// Role names NEVER appear in component logic.
const { hasPermission } = usePermissions();

// Usage examples:
hasPermission('Student.Create')       // show/hide "Register Student" button
hasPermission('Fee.RecordPayment')    // show/hide payment form
hasPermission('Audit.ViewSchool')     // show/hide audit log menu item
```

The full permission set for the logged-in user is fetched once at login from `GET /api/v1/auth/me` (which returns `{ user, role, permissions: string[] }`) and stored in the Redux auth slice. No frontend code queries the database or re-evaluates permissions per-render — it reads the in-memory permission array.

### Route Guard Pattern

```typescript
// Every protected route is wrapped in PermissionGuard:
<PermissionGuard requires="Student.View" fallback={<Navigate to="/unauthorized" />}>
  <StudentsPage />
</PermissionGuard>

// For "own data only" permissions (Student, Parent):
// The API enforces the scope — the frontend simply calls the same endpoint.
// Example: GET /api/v1/students/me  (returns own record only)
// vs       GET /api/v1/students     (returns all — requires Student.View)
```

---

## 8. API Authorization Strategy (Backend)

### 8.1 PermissionAuthorizationBehavior

Every Command and Query carries a `RequiredPermission` attribute:

```csharp
[RequiresPermission("Student.Create")]
public record CreateStudentCommand(...) : ICommand<Guid>;
```

The `PermissionAuthorizationBehavior` (LLD Section 2.2, step 3 in the pipeline) reads this attribute, fetches the caller's permission set from the in-memory cache, and short-circuits with `Result.Failure(ErrorType.Forbidden)` if the permission is absent — before the handler ever executes.

### 8.2 Data Scoping vs. Permission Granting

Permission grants entry to a resource. Data scoping narrows **which records** within that resource are visible. Both are enforced server-side:

| Role | Permission | Scope enforcement |
|---|---|---|
| Teacher | `Attendance.Mark` | Handler checks `TeacherSubjectAssignments` to confirm teacher is assigned to the requested `ClassRoomId` (FR-TCH-03) |
| Parent | `Parent.ViewLinkedStudents` | EF Core query joins through `ParentStudents` filtered to `ParentId = caller.ParentId` |
| Student | `Student.ViewOwn` | Handler returns only the `Student` record where `UserId = caller.UserId` |
| School Admin | `Audit.ViewSchool` | `AuditLog` query filtered to `SchoolId = caller.SchoolId` (EF Global Filter handles this automatically) |

### 8.3 Super Admin Scope Override

Platform users accessing a specific school's data (e.g., Admin viewing a school's audit logs) pass a `schoolId` query parameter. The `IPlatformQueryService` (HLD Section 6.3, Layer 5) applies this as an explicit filter rather than the Global Query Filter tenant scope. Every such elevated access is itself audit-logged with `Action = "PlatformAccessedSchoolData"`.

### 8.4 Controller Attribute Pattern

```csharp
[ApiController]
[Route("api/v1/students")]
[Authorize]  // JWT required — all routes
public class StudentsController : ControllerBase
{
    // Permission check is in the Command/Query handler pipeline, not here.
    // Controller only maps HTTP → Command → HTTP.

    [HttpPost]
    public async Task<IActionResult> Create(CreateStudentRequest request)
        => (await _mediator.Send(request.ToCommand())).ToHttpResult();

    [HttpGet]
    public async Task<IActionResult> List([FromQuery] GetStudentsQuery query)
        => (await _mediator.Send(query)).ToHttpResult();
}
```

No `[Authorize(Roles = "...")]` or `[Authorize(Policy = "...")]` decorators on individual actions — the permission enforcement lives exclusively in the MediatR pipeline, ensuring it cannot be accidentally skipped by adding a new endpoint without the attribute.

---

## 9. Database Seed: System Roles & Permissions

This section defines the exact seed data to be applied on first migration. These rows must be inserted before any user can authenticate.

### 9.1 Roles Seed (TenantId = NULL, SchoolId = NULL for all — system roles)

```sql
INSERT INTO Roles (Id, TenantId, SchoolId, Name, IsSystemRole, RecordStatus)
VALUES
  (NEWID(), NULL, NULL, 'SuperAdmin',       1, 1),
  (NEWID(), NULL, NULL, 'Admin',            1, 1),
  (NEWID(), NULL, NULL, 'SupportExecutive', 1, 1),
-- School roles
  (NEWID(), NULL, NULL, 'SchoolAdmin',      1, 1),
  (NEWID(), NULL, NULL, 'Teacher',          1, 1),
  (NEWID(), NULL, NULL, 'Accountant',       1, 1),
  (NEWID(), NULL, NULL, 'Receptionist',     1, 1),
  (NEWID(), NULL, NULL, 'Parent',           1, 1),
  (NEWID(), NULL, NULL, 'Student',          1, 1);
```

### 9.2 Permissions Seed (Resource + Action — Code is computed)

```sql
INSERT INTO Permissions (Id, Resource, Action) VALUES
-- Platform
  (NEWID(), 'Platform', 'ManageSuperAdmins'),
  (NEWID(), 'Platform', 'ManageAdmins'),
  (NEWID(), 'Platform', 'OnboardSchool'),
  (NEWID(), 'Platform', 'UpdateSchool'),
  (NEWID(), 'Platform', 'ActivateSchool'),
  (NEWID(), 'Platform', 'DeactivateSchool'),
  (NEWID(), 'Platform', 'ManageSubscriptions'),
  (NEWID(), 'Platform', 'ManageServices'),
  (NEWID(), 'Platform', 'ViewAnalytics'),
  (NEWID(), 'Platform', 'ViewSettings'),
  (NEWID(), 'Platform', 'UpdateSettings'),
-- Audit
  (NEWID(), 'Audit', 'ViewSchool'),
  (NEWID(), 'Audit', 'ViewAnySchool'),
  (NEWID(), 'Audit', 'ViewAll'),
-- School
  (NEWID(), 'School', 'ViewProfile'),
  (NEWID(), 'School', 'UpdateProfile'),
  (NEWID(), 'School', 'UpdateBranding'),
-- User, Student, Parent, Teacher, Academic, Attendance,
-- Exam, Fee, Assignment, Leave, Notification, Report
-- (full list follows same pattern as Section 4 above — omitted here for brevity
--  but must be inserted in full before role-permission mapping below)
;
```

### 9.3 RolePermissions Seed (abbreviated — full set implied by Section 5 matrix)

```sql
-- Super Admin gets every Platform.* and Audit.ViewAll permission
INSERT INTO RolePermissions (RoleId, PermissionId, CreatedBy)
SELECT r.Id, p.Id, '00000000-0000-0000-0000-000000000001'  -- system user
FROM Roles r, Permissions p
WHERE r.Name = 'SuperAdmin'
  AND (p.Resource = 'Platform' OR p.Code IN ('Audit.ViewAll', 'Audit.ViewAnySchool'));

-- Admin gets Platform.* except ManageSuperAdmins, UpdateSettings, DeactivateSchool
INSERT INTO RolePermissions (RoleId, PermissionId, CreatedBy)
SELECT r.Id, p.Id, '00000000-0000-0000-0000-000000000001'
FROM Roles r, Permissions p
WHERE r.Name = 'Admin'
  AND p.Resource = 'Platform'
  AND p.Action NOT IN ('ManageSuperAdmins', 'UpdateSettings', 'DeactivateSchool')
UNION ALL
SELECT r.Id, p.Id, '00000000-0000-0000-0000-000000000001'
FROM Roles r, Permissions p
WHERE r.Name = 'Admin' AND p.Code = 'Audit.ViewAnySchool';

-- (Remaining roles follow same SELECT-based pattern derived from Section 5 matrix)
```

---

## 10. Future Custom Roles (Deferred — Architecture Ready)

When the custom role builder UI ships (BRD Section 9), the only new work is:

1. A School Admin UI to create a `Role` row with `TenantId = caller.TenantId`, `SchoolId = caller.SchoolId`, `IsSystemRole = false`.
2. A permission-picker UI (grouped by `Resource` using the separate `Resource`/`Action` columns from Section 4) to populate `RolePermissions`.
3. An `AssignRole` flow linking a `User` to the custom role.

No schema changes. No backend authorization changes. The `PermissionAuthorizationBehavior` already resolves permissions dynamically per user regardless of whether the role is a system role or a custom one.

---

## 11. Risks

| Risk | Mitigation |
|---|---|
| A developer adds a new Command without a `RequiredPermission` attribute, making it implicitly public | Architecture test (see 09-Deployment-DevOps) asserts every `ICommand` and `IQuery` implementation has the attribute present at CI time |
| Permission cache TTL (60s from HLD Section 7.2) means a role change takes up to 60s to propagate | Documented tradeoff (HLD Section 7.2); for immediate effect on security-critical changes (e.g., revoking School Admin after a breach), a manual cache-invalidation endpoint (`POST /api/v1/admin/cache/invalidate`) is available to Super Admin only |
| Seed script drift — code evolves and permission strings diverge from what's in the database | `Permissions` table is seeded via EF Core `HasData` migrations, not a standalone SQL script, so any code-side permission string addition that lacks a migration entry fails at startup rather than silently at runtime |

---

## 12. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial RBAC & Permission Design from BRD v1.0 |

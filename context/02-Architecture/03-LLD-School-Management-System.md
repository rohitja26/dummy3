# Low Level Design (LLD)
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD
**Referenced By:** 04-Database-Design, 05-RBAC-Permissions, 07-API-Design

---

## 1. Purpose & Relationship to HLD

The HLD established *where* things live (modules, layers, deployment). This document establishes *how* things work inside those boundaries: domain entities and their behavior, the request-handling pattern every feature follows, and the sequence of operations for the system's most architecturally significant flows. Every class and sequence here is implementable as-is by a developer (or an AI coding assistant) without further design ambiguity. Physical database schema (tables, indexes, constraints) is intentionally deferred to **04-Database-Design**; this document models domain behavior, not storage.

---

## 2. Conventions & Patterns Used Throughout

These patterns are established once here and then assumed for every module below — they are not repeated per-module to avoid redundancy, per the BRD's "avoid generic content" directive.

### 2.1 CQRS via MediatR (not full CQRS — single database, no read-model duplication)

Every API operation is either a **Command** (mutates state, returns minimal data) or a **Query** (reads state, never mutates). Each has exactly one handler.

```
ICommand<TResponse> : IRequest<Result<TResponse>>
IQuery<TResponse>   : IRequest<Result<TResponse>>
ICommandHandler<TCommand, TResponse> : IRequestHandler<TCommand, Result<TResponse>>
IQueryHandler<TQuery, TResponse>     : IRequestHandler<TQuery, Result<TResponse>>
```

### Decision Block: CQRS-via-MediatR vs. Plain Service Classes

- **Assumption:** A solo developer using AI coding assistants benefits more from a rigid, repeatable pattern (one file per operation) than from flexible service classes where business logic placement is a judgment call each time.
- **Design Decision:** Every business operation is a `Command` or `Query` object + a single `Handler`. Controllers only dispatch via `IMediator.Send()`.
- **Tradeoffs:** More files/boilerplate per feature; in exchange, every feature is structurally identical, which is exactly what makes AI-assisted scaffolding reliable — Claude/Copilot can generate a new Command+Handler+Validator triple by pattern-matching an existing one with very low ambiguity.
- **Alternatives Considered:** (1) Fat service classes (e.g., `StudentService` with 15 methods) — rejected, becomes a God Class over time and makes cross-cutting behavior (validation, audit, authorization) harder to apply uniformly; (2) Full CQRS with separate read/write databases — rejected as over-engineering for a single shared SQL Server database at this scale.
- **Risks:** Handler-per-operation can proliferate into "anemic" command objects with logic accidentally pushed into controllers.
- **Mitigation:** Architecture tests (see 09-Deployment-DevOps CI section) assert controllers contain no business logic — only `Send()` calls and result-to-HTTP-response mapping.

### 2.2 Pipeline Behaviors (MediatR cross-cutting concerns)

Every Command/Query passes through an ordered pipeline before reaching its handler:

```mermaid
flowchart LR
    REQ["Incoming Command/Query"] --> B1["1. LoggingBehavior"]
    B1 --> B2["2. TenantAuthorizationBehavior<br/>(re-asserts SchoolId scope on the request DTO itself)"]
    B2 --> B3["3. PermissionAuthorizationBehavior<br/>(checks Resource.Action against caller's permissions)"]
    B3 --> B4["4. ValidationBehavior<br/>(FluentValidation)"]
    B4 --> B5["5. Handler executes"]
    B5 --> B6["6. DomainEventDispatchBehavior<br/>(publishes events raised during handling, post-commit)"]
    B6 --> RESP["Result<T> returned to Controller"]
```

This pipeline is **the** structural enforcement of NFR-01 (tenant isolation), FR-RBAC-02 (server-side authorization), and NFR-07 (audit coverage) at the request level — it is not optional per-handler behavior, it wraps every single Command and Query in the system.

### 2.3 Result Pattern (no exceptions for expected business failures)

```mermaid
classDiagram
    class Result~T~ {
        +bool IsSuccess
        +T Value
        +Error Error
        +Result~T~ Success(T value)
        +Result~T~ Failure(Error error)
    }
    class Error {
        +string Code
        +string Message
        +ErrorType Type
    }
    class ErrorType {
        <<enumeration>>
        Validation
        NotFound
        Conflict
        Forbidden
        Unauthorized
    }
    Result~T~ --> Error
    Error --> ErrorType
```

Exceptions are reserved for truly unexpected failures (caught by `GlobalExceptionHandlerMiddleware` from the HLD). Expected business outcomes ("student not found", "duplicate subdomain", "fee already fully paid") are modeled as `Result.Failure`, mapped to HTTP status codes at the Controller boundary per the standards in **07-API-Design**.

### 2.4 Base Entity Hierarchy

```mermaid
classDiagram
    class BaseEntity {
        +Guid Id
        +DateTime CreatedAt
        +Guid CreatedBy
        +DateTime? ModifiedAt
        +Guid? ModifiedBy
        +byte[] RowVersion
    }
    class SoftDeletableEntity {
        +bool IsDeleted
        +DateTime? DeletedAt
        +Guid? DeletedBy
        +MarkDeleted(Guid userId)
    }
    class TenantEntity {
        +Guid SchoolId
    }
    BaseEntity <|-- SoftDeletableEntity
    SoftDeletableEntity <|-- TenantEntity
    TenantEntity <|-- Student
    TenantEntity <|-- Teacher
    TenantEntity <|-- Parent
    TenantEntity <|-- ClassRoom
    TenantEntity <|-- FeePayment
```

- `RowVersion` (SQL Server `rowversion`) gives every entity optimistic concurrency control for free — important for marks entry and attendance correction, where two staff members editing the same record simultaneously must not silently overwrite each other (see Section 7.3).
- `TenantEntity.SchoolId` is the field the EF Core Global Query Filter (HLD Section 6.3, Layer 4) is applied against — it exists on every business entity except platform-level entities (`School`, `Subscription`, `PlatformUser`) which are intentionally **not** `TenantEntity` subclasses, since they are platform-scoped by design.

### 2.5 Repository & Unit of Work

```mermaid
classDiagram
    class IRepository~T~ {
        <<interface>>
        +GetByIdAsync(Guid id) Task~T~
        +AddAsync(T entity) Task
        +Update(T entity)
        +Remove(T entity)
        +Query() IQueryable~T~
    }
    class IUnitOfWork {
        <<interface>>
        +SaveChangesAsync() Task~int~
        +BeginTransactionAsync() Task
        +CommitAsync() Task
        +RollbackAsync() Task
    }
    class EfRepository~T~ {
        -AppDbContext _context
    }
    IRepository~T~ <|.. EfRepository~T~
```

### Decision Block: Generic Repository vs. Direct DbContext in Handlers

- **Design Decision (Updated):** As per Project-Constitution.md and ADR-AUTH-005, the generic IRepository<T> pattern has been officially deprecated to avoid abstraction bloat. Data access is performed strictly via the IApplicationDbContext abstraction directly within MediatR handlers for both Commands and Queries.
- **Mitigation:** Rely on EF Core's native DbSet<T> and IQueryable<T> features. Ensure all persistence logic remains encapsulated inside the Application layer's handlers, keeping Controllers completely ignorant of EF Core.

---

## 3. Domain Model — Core Entities by Module

### 3.1 Identity & RBAC

```mermaid
classDiagram
    class User {
        +Guid Id
        +string Email
        +string PasswordHash
        +bool MfaEnabled
        +string? MfaSecret
        +bool IsActive
        +Guid? SchoolId
        +TenantType TenantType
        +VerifyPassword(string raw) bool
        +RecordFailedLogin()
        +ResetFailedLoginCount()
    }
    class TenantType {
        <<enumeration>>
        Platform
        School
    }
    class Role {
        +Guid Id
        +Guid? SchoolId
        +string Name
        +bool IsSystemRole
    }
    class Permission {
        +Guid Id
        +string Resource
        +string Action
        +string Code "Resource.Action"
    }
    class RolePermission {
        +Guid RoleId
        +Guid PermissionId
    }
    class UserRole {
        +Guid UserId
        +Guid RoleId
    }
    class RefreshToken {
        +Guid Id
        +Guid UserId
        +string TokenHash
        +DateTime ExpiresAt
        +bool IsRevoked
        +Revoke()
    }
    User "1" --> "*" UserRole
    Role "1" --> "*" UserRole
    Role "1" --> "*" RolePermission
    Permission "1" --> "*" RolePermission
    User "1" --> "*" RefreshToken
```

**Notes:**
- `Role.IsSystemRole = true` for the 9 predefined roles (Super Admin, Admin, Support Executive, School Admin, Teacher, Parent, Student, Accountant, Receptionist) — these cannot be deleted, only their permission bundles adjusted by a Super Admin, which is itself audit-logged. `Role.SchoolId = null` for system roles shared across all tenants; populated only for future custom per-school roles (BRD Section 9).
- `Permission.Code` is the exact string referenced throughout the frontend and the `PermissionAuthorizationBehavior` (Section 2.2) — e.g. `Student.View`, `Fee.RecordPayment`, `Audit.ViewAll`.

### 3.2 Platform Management

```mermaid
classDiagram
    class School {
        +Guid Id
        +string Name
        +string Subdomain
        +string? LogoUrl
        +string? ThemeColor
        +bool IsActive
        +Activate()
        +Deactivate(string reason)
    }
    class Subscription {
        +Guid Id
        +Guid SchoolId
        +SubscriptionPlanType PlanType
        +SubscriptionStatus Status
        +DateTime StartDate
        +DateTime ExpiryDate
        +decimal StorageQuotaGb
        +TransitionTo(SubscriptionStatus next, string reason, Guid actorId)
    }
    class SubscriptionPlanType {
        <<enumeration>>
        Trial
        Monthly
        Yearly
    }
    class SubscriptionStatus {
        <<enumeration>>
        Trial
        Active
        GracePeriod
        Suspended
        Deactivated
        Expired
    }
    class SchoolService {
        +Guid Id
        +Guid SchoolId
        +Guid ServiceId
        +DateTime AddedAt
    }
    class Service {
        +Guid Id
        +string Name
        +decimal Price
        +bool IsCore
    }
    School "1" --> "1" Subscription
    School "1" --> "*" SchoolService
    Service "1" --> "*" SchoolService
```

`Subscription.TransitionTo()` is the single method that enforces the state machine from HLD/BRD Section 6.2 — it rejects illegal transitions (e.g., `Deactivated → Active` must go through a fresh `Activate()` workflow, not a direct status flip), keeping the lifecycle rules in the domain model rather than scattered across handlers.

### 3.3 School Academic Structure

```mermaid
classDiagram
    class AcademicYear {
        +Guid Id
        +Guid SchoolId
        +string Label "e.g. 2026-2027"
        +DateTime StartDate
        +DateTime EndDate
        +bool IsActive
        +CloseYear()
    }
    class ClassRoom {
        +Guid Id
        +Guid SchoolId
        +Guid AcademicYearId
        +string Name "e.g. Grade 8"
    }
    class Section {
        +Guid Id
        +Guid ClassRoomId
        +string Name "e.g. A"
        +int Capacity
    }
    class Subject {
        +Guid Id
        +Guid SchoolId
        +string Name
        +string Code
    }
    class ClassSubject {
        +Guid ClassRoomId
        +Guid SubjectId
    }
    AcademicYear "1" --> "*" ClassRoom
    ClassRoom "1" --> "*" Section
    ClassRoom "1" --> "*" ClassSubject
    Subject "1" --> "*" ClassSubject
```

### 3.4 People — Student, Parent, Teacher

```mermaid
classDiagram
    class Student {
        +Guid Id
        +Guid SchoolId
        +string FirstName
        +string LastName
        +DateTime DateOfBirth
        +string AdmissionNumber
        +StudentStatus Status
        +Deactivate(string reason)
    }
    class StudentEnrollment {
        +Guid Id
        +Guid SchoolId
        +Guid StudentId
        +Guid AcademicYearId
        +Guid ClassRoomId
        +Guid SectionId
        +Guid? PreviousEnrollmentId
        +string EnrollmentNumber
        +EnrollmentStatus Status
        +EnrollmentType Type
        +Promote(Guid nextAcademicYearId, Guid nextClassRoomId, Guid nextSectionId) StudentEnrollment
        +Transfer(string reason)
    }
    class StudentStatus {
        <<enumeration>>
        Active
        Alumni
        Withdrawn
        Inactive
    }
    class EnrollmentStatus {
        <<enumeration>>
        Active
        Promoted
        Transferred
        Graduated
        Withdrawn
        Suspended
        Completed
        Archived
    }
    class StudentDocument {
        +Guid Id
        +Guid StudentId
        +string DocumentType
        +string FileUrl
    }
    class Parent {
        +Guid Id
        +Guid SchoolId
        +Guid UserId
        +string FullName
        +string Phone
    }
    class ParentStudent {
        +Guid ParentId
        +Guid StudentId
        +string Relationship "Father/Mother/Guardian"
    }
    class Teacher {
        +Guid Id
        +Guid SchoolId
        +Guid UserId
        +string FullName
        +bool IsActive
    }
    class TeacherSubjectAssignment {
        +Guid Id
        +Guid TeacherId
        +Guid ClassRoomId
        +Guid SubjectId
    }
    Student "1" --> "*" StudentDocument
    Parent "1" --> "*" ParentStudent
    Student "1" --> "*" ParentStudent
    Student "1" --> "*" StudentEnrollment
    Teacher "1" --> "*" TeacherSubjectAssignment
```

`Parent.UserId` and `Teacher.UserId` link 1:1 to the `User` entity from Section 3.1 — `User` holds login credentials and role; `Parent`/`Teacher`/`Student` hold domain-specific profile data. (Whether `Student` itself has a `User` login is decided here: **yes**, since FR-STU and the Student role both require students to log in — `Student.UserId` follows the same pattern, omitted above for diagram brevity, confirmed in 04-Database-Design.)

### 3.5 Attendance

```mermaid
classDiagram
    class Attendance {
        +Guid Id
        +Guid SchoolId
        +Guid StudentId
        +Guid SectionId
        +DateTime Date
        +AttendanceStatus Status
        +AttendanceSource Source
        +Guid MarkedBy
        +string? CorrectionReason
        +MarkCorrected(AttendanceStatus newStatus, string reason, Guid actorId)
    }
    class AttendanceStatus {
        <<enumeration>>
        Present
        Absent
        Late
        Excused
    }
    class AttendanceSource {
        <<enumeration>>
        Manual
        QR
        RFID
        Biometric
    }
```

`AttendanceSource` defaults to `Manual` for every MVP record — this is the exact reserved extension point from BRD Section 9; no schema change is needed to support QR/RFID/Biometric later, only a new value population path.

### 3.6 Examination

```mermaid
classDiagram
    class Exam {
        +Guid Id
        +Guid SchoolId
        +Guid AcademicYearId
        +Guid ClassRoomId
        +string Name
        +ExamType Type
        +DateTime ExamDate
    }
    class ExamType {
        <<enumeration>>
        Unit
        MidTerm
        Final
        Other
    }
    class ExamSubject {
        +Guid Id
        +Guid ExamId
        +Guid SubjectId
        +decimal MaxMarks
        +decimal Weightage
    }
    class Mark {
        +Guid Id
        +Guid ExamSubjectId
        +Guid StudentId
        +decimal ObtainedMarks
        +Guid EnteredBy
        +string? RevisionReason
        +Revise(decimal newMarks, string reason, Guid actorId)
    }
    class ReportCard {
        +Guid Id
        +Guid StudentId
        +Guid AcademicYearId
        +string Term
        +decimal? OverallPercentage
        +string? Grade
        +string GeneratedFileUrl
        +DateTime GeneratedAt
    }
    Exam "1" --> "*" ExamSubject
    ExamSubject "1" --> "*" Mark
    Student "1" --> "*" ReportCard
```

### 3.7 Fee Management

```mermaid
classDiagram
    class FeeStructure {
        +Guid Id
        +Guid SchoolId
        +Guid ClassRoomId
        +Guid AcademicYearId
        +string Name
        +decimal TotalAmount
    }
    class FeeStructureItem {
        +Guid Id
        +Guid FeeStructureId
        +string Component "Tuition/Transport/etc"
        +decimal Amount
    }
    class FeeInstallment {
        +Guid Id
        +Guid StudentId
        +Guid FeeStructureId
        +int InstallmentNumber
        +decimal AmountDue
        +DateTime DueDate
        +decimal AmountPaid
        +InstallmentStatus Status
    }
    class InstallmentStatus {
        <<enumeration>>
        Pending
        PartiallyPaid
        Paid
        Overdue
    }
    class FeePayment {
        +Guid Id
        +Guid SchoolId
        +Guid FeeInstallmentId
        +decimal Amount
        +PaymentMode Mode
        +string? GatewayTransactionId "reserved, null in MVP"
        +DateTime PaidAt
        +Guid RecordedBy
        +GenerateReceipt() Receipt
    }
    class PaymentMode {
        <<enumeration>>
        Cash
        UPI
    }
    class Receipt {
        +Guid Id
        +Guid FeePaymentId
        +string ReceiptNumber
        +string FileUrl
    }
    FeeStructure "1" --> "*" FeeStructureItem
    FeeStructure "1" --> "*" FeeInstallment
    FeeInstallment "1" --> "*" FeePayment
    FeePayment "1" --> "1" Receipt
```

`FeePayment.GatewayTransactionId` is the BRD Section 9 reserved hook for the future payment gateway — nullable, unused in MVP, populated only once gateway integration begins.

### 3.8 Assignment & Leave

```mermaid
classDiagram
    class Assignment {
        +Guid Id
        +Guid SchoolId
        +Guid ClassRoomId
        +Guid SubjectId
        +Guid CreatedByTeacherId
        +string Title
        +string Instructions
        +DateTime DueDate
        +string? AttachmentUrl
    }
    class AssignmentSubmission {
        +Guid Id
        +Guid AssignmentId
        +Guid StudentId
        +SubmissionStatus Status
        +DateTime? SubmittedAt
    }
    class LeaveRequest {
        +Guid Id
        +Guid SchoolId
        +Guid RequestedByUserId
        +LeaveRequestType RequestType
        +Guid? StudentId "populated only if RequestType = StudentLeave"
        +DateTime FromDate
        +DateTime ToDate
        +string Reason
        +LeaveStatus Status
        +Guid? ApprovedBy
        +Approve(Guid approverId)
        +Reject(Guid approverId, string reason)
    }
    Assignment "1" --> "*" AssignmentSubmission
```

### 3.9 Communication & Audit

```mermaid
classDiagram
    class Notification {
        +Guid Id
        +Guid SchoolId
        +Guid RecipientUserId
        +string Title
        +string Body
        +NotificationChannel Channel
        +bool IsRead
        +DateTime SentAt
    }
    class NotificationChannel {
        <<enumeration>>
        InApp
        Email
        SMS
        WhatsApp
    }
    class AuditLog {
        +Guid Id
        +Guid? SchoolId "null for platform-level actions"
        +Guid UserId
        +string RoleAtTimeOfAction
        +DateTime Timestamp
        +string Action
        +string EntityName
        +Guid EntityId
        +string? OldValueJson
        +string? NewValueJson
        +string IpAddress
        +string UserAgent
    }
```

`AuditLog` has **no update/delete methods** by design — it is append-only at the domain model level, reinforcing NFR-07/FR-AUD-03 (immutability) as a code-level guarantee, not just a permission rule.

### 3.10 Student Medical Management

```mermaid
classDiagram
    class MedicalProfile {
        +Guid Id
        +Guid SchoolId
        +Guid StudentId
        +string BloodGroup
        +decimal? Height
        +decimal? Weight
        +string? EmergencyMedicalContactName
        +string? EmergencyMedicalContactPhone
        +SynchronizeAllergies(IEnumerable~Allergy~ updatedAllergies)
        +SynchronizeConditions(IEnumerable~MedicalCondition~ updatedConditions)
    }
    class Allergy {
        +Guid Id
        +Guid MedicalProfileId
        +string Allergen
        +SeverityLevel Severity
        +string? Reaction
        +string? TreatmentPlan
    }
    class MedicalCondition {
        +Guid Id
        +Guid MedicalProfileId
        +string ConditionName
        +DateTime? DiagnosisDate
        +ConditionStatus Status
        +string? Notes
    }
    MedicalProfile "1" --> "*" Allergy
    MedicalProfile "1" --> "*" MedicalCondition
```

**Design Principles (DDD & CQRS Constraints):**
- **Aggregate Root**: `MedicalProfile` serves as the strict Aggregate Root for all student medical data.
- **Child Entities**: `Allergy` and `MedicalCondition` are owned by the `MedicalProfile`. They are not exposed via independent CRUD API endpoints or independent CQRS commands.
- **Synchronization Strategy**: The `SynchronizeAllergies` and `SynchronizeConditions` methods encapsulate the 3-way synchronization logic (Add/Update/Remove) based on immutable IDs. This enforces cross-aggregate reference isolation and duplicate ID constraints at the domain level.
- **Audit Integration**: Instead of reintroducing `IAuditableRequest` (deprecated in Blocker 1), modifications to the medical profile emit a single `MedicalRecordUpdatedEvent` spanning the entire aggregate transaction, which the centralized `AuditLoggingHandler` captures.

---

## 4. Module Service Interactions — Key Sequence Diagrams

### 4.1 Authentication: Login with Conditional MFA

```mermaid
sequenceDiagram
    participant SPA
    participant Ctrl as AuthController
    participant Med as MediatR Pipeline
    participant H as LoginCommandHandler
    participant Repo as UserRepository
    participant Tok as TokenService

    SPA->>Ctrl: POST /api/v1/auth/login {email, password}
    Ctrl->>Med: Send(LoginCommand)
    Med->>H: (after Logging/Validation behaviors)
    H->>Repo: GetByEmailAsync(email, tenantContext)
    Repo-->>H: User
    H->>H: user.VerifyPassword(password)
    alt invalid credentials
        H->>H: user.RecordFailedLogin()
        H-->>Med: Result.Failure(Unauthorized)
    else valid credentials, MFA enabled
        H-->>Med: Result.Success(MfaChallengeRequired)
    else valid credentials, no MFA
        H->>Tok: IssueTokens(user)
        Tok-->>H: AccessToken, RefreshToken
        H-->>Med: Result.Success(TokenPair)
    end
    Med->>Med: DomainEventDispatchBehavior publishes LoginAttemptedEvent
    Med-->>Ctrl: Result
    Ctrl-->>SPA: 200 + tokens, or 200 + MFA challenge, or 401
```

`LoginAttemptedEvent` fires on **every** attempt, success or failure — this is what satisfies FR-AUTH-08 (all auth events audit-logged) without the handler needing to call an audit service explicitly.

### 4.2 Student Registration

```mermaid
sequenceDiagram
    participant SPA
    participant Ctrl as StudentController
    participant Pipe as MediatR Pipeline
    participant H as CreateStudentCommandHandler
    participant Val as CreateStudentValidator
    participant Repo as IRepository~Student~
    participant DB as AppDbContext

    SPA->>Ctrl: POST /api/v1/students {studentData}
    Ctrl->>Pipe: Send(CreateStudentCommand)
    Pipe->>Pipe: TenantAuthorizationBehavior: confirm SchoolId matches caller's tenant
    Pipe->>Pipe: PermissionAuthorizationBehavior: require Student.Create
    Pipe->>Val: Validate (admission number unique within school, section has capacity, etc.)
    alt validation fails
        Val-->>Pipe: Errors
        Pipe-->>Ctrl: Result.Failure(Validation)
    else valid
        Pipe->>H: Handle(command)
        H->>H: new Student(...) — domain constructor enforces invariants
        H->>Repo: AddAsync(student)
        Repo->>DB: Track entity
        H->>H: student.RaiseEvent(StudentCreatedEvent)
        H->>DB: SaveChangesAsync() (Unit of Work commit)
        DB-->>H: success
        H-->>Pipe: Result.Success(StudentId)
        Pipe->>Pipe: DomainEventDispatchBehavior: publish StudentCreatedEvent
        Note over Pipe: AuditLoggingHandler subscribed to StudentCreatedEvent<br/>writes AuditLog entry (FR-AUD-01)
    end
    Pipe-->>Ctrl: Result
    Ctrl-->>SPA: 201 Created
```

### 4.3 Attendance Marking with Correction

```mermaid
sequenceDiagram
    participant Teacher as Teacher (SPA)
    participant Ctrl as AttendanceController
    participant H1 as MarkAttendanceCommandHandler
    participant H2 as CorrectAttendanceCommandHandler
    participant Repo as IRepository~Attendance~

    Teacher->>Ctrl: POST /api/v1/attendance/bulk {sectionId, date, [studentId: status]}
    Ctrl->>H1: Send(MarkAttendanceCommand)
    H1->>H1: Permission check: Attendance.Create<br/>Scope check: teacher assigned to this section/subject
    H1->>Repo: AddRangeAsync(attendanceRecords)
    H1->>H1: Raise AttendanceMarkedEvent (one per student, batched)
    H1-->>Ctrl: Result.Success

    Note over Teacher,Repo: --- Later: correction needed ---
    Teacher->>Ctrl: PATCH /api/v1/attendance/{id} {newStatus, reason}
    Ctrl->>H2: Send(CorrectAttendanceCommand)
    H2->>Repo: GetByIdAsync(id)
    Repo-->>H2: Attendance (with RowVersion)
    H2->>H2: attendance.MarkCorrected(newStatus, reason, actorId)
    Note over H2: Domain method requires non-empty reason;<br/>throws DomainException otherwise (caught, mapped to Validation error)
    H2->>Repo: Update(attendance) — RowVersion checked by EF Core
    alt concurrent edit detected (RowVersion mismatch)
        Repo-->>H2: DbUpdateConcurrencyException
        H2-->>Ctrl: Result.Failure(Conflict, "Record was modified by another user")
    else success
        H2->>H2: Raise AttendanceCorrectedEvent {oldStatus, newStatus, reason}
        H2-->>Ctrl: Result.Success
    end
```

This directly satisfies FR-ATT-02 (corrections require a logged reason, original + corrected value captured) — the domain method `MarkCorrected` makes it structurally impossible to correct a record without supplying a reason, and `AttendanceCorrectedEvent` carries both old and new values into the audit log.

### 4.4 Exam Marks Entry → Report Card Generation

```mermaid
sequenceDiagram
    participant Teacher
    participant Ctrl as ExamController
    participant H1 as EnterMarksCommandHandler
    participant Job as ReportCardGenerationJob
    participant H2 as GenerateReportCardCommandHandler
    participant Repo as Repositories
    participant Files as IFileStorageService

    Teacher->>Ctrl: POST /api/v1/exams/{examId}/marks {studentId, obtainedMarks}
    Ctrl->>H1: Send(EnterMarksCommand)
    H1->>H1: Permission check: Exam.EnterMarks<br/>Scope: teacher owns this ExamSubject
    H1->>Repo: AddOrUpdate Mark
    H1->>H1: Raise MarksEnteredEvent
    H1-->>Ctrl: Result.Success

    Note over Teacher,Files: --- After all subjects' marks entered for the term ---
    Teacher->>Ctrl: POST /api/v1/students/{studentId}/report-card/generate?term=Term1
    Ctrl->>H2: Send(GenerateReportCardCommand)
    H2->>Repo: Fetch all Marks for student+term
    H2->>H2: Compute OverallPercentage, Grade (domain service: GradingService)
    H2->>Files: Render PDF, store
    Files-->>H2: FileUrl
    H2->>Repo: Save ReportCard entity
    H2->>H2: Raise ReportCardGeneratedEvent
    H2-->>Ctrl: Result.Success(ReportCardId)
    Note over Job: Bulk generation (whole class) runs via background job<br/>(HLD Section 8.4) to avoid blocking request threads
```

### 4.5 Fee Payment Recording → Receipt

```mermaid
sequenceDiagram
    participant Accountant
    participant Ctrl as FeeController
    participant H as RecordPaymentCommandHandler
    participant Repo as Repositories
    participant Files as IFileStorageService
    participant Notif as INotificationProvider

    Accountant->>Ctrl: POST /api/v1/fee-installments/{id}/payments {amount, mode}
    Ctrl->>H: Send(RecordPaymentCommand)
    H->>Repo: GetByIdAsync(FeeInstallment)
    H->>H: Validate amount <= AmountDue - AmountPaid
    H->>H: new FeePayment(...)
    H->>H: installment.ApplyPayment(payment) → updates AmountPaid, Status
    H->>H: payment.GenerateReceipt()
    H->>Files: Store receipt PDF
    H->>Repo: Save FeePayment, Receipt, updated FeeInstallment
    H->>H: Raise FeePaidEvent
    H-->>Ctrl: Result.Success(ReceiptId)
    Note over H: AuditLoggingHandler logs FeePaidEvent (FR-AUD-01)
    Note over Notif: NotificationDispatchHandler (subscribed to FeePaidEvent)<br/>sends email to linked Parent(s) (FR-COM-01)
```

### 4.6 Parent Invitation & Activation

```mermaid
sequenceDiagram
    participant Admin as School Admin
    participant Ctrl as ParentController
    participant H1 as InviteParentCommandHandler
    participant Mail as Email Adapter
    participant Parent
    participant H2 as ActivateParentAccountCommandHandler

    Admin->>Ctrl: POST /api/v1/parents/invite {email, studentIds[]}
    Ctrl->>H1: Send(InviteParentCommand)
    H1->>H1: Create User (IsActive=false) + Parent + ParentStudent links
    H1->>H1: Generate time-limited activation token
    H1->>Mail: Send invitation email with activation link
    H1-->>Ctrl: Result.Success

    Parent->>Ctrl: GET /activate?token=...
    Parent->>Ctrl: POST /api/v1/auth/activate {token, newPassword}
    Ctrl->>H2: Send(ActivateParentAccountCommand)
    H2->>H2: Validate token not expired/used
    H2->>H2: Set password hash, User.IsActive = true
    H2->>H2: Raise ParentAccountActivatedEvent
    H2-->>Ctrl: Result.Success
```

### 4.7 Subscription State Transition (Platform Portal)

```mermaid
sequenceDiagram
    participant Admin as Vendor Admin
    participant Ctrl as PlatformController
    participant H as TransitionSubscriptionCommandHandler
    participant Sub as Subscription (domain)
    participant Repo as Repositories

    Admin->>Ctrl: POST /api/v1/platform/schools/{id}/subscription/transition {newStatus, reason}
    Ctrl->>H: Send(TransitionSubscriptionCommand)
    H->>H: Permission check: Subscription.Manage (Admin/Super Admin only)
    H->>Repo: GetByIdAsync(Subscription)
    H->>Sub: TransitionTo(newStatus, reason, actorId)
    alt illegal transition (e.g. Deactivated→Active directly)
        Sub-->>H: throws InvalidTransitionException
        H-->>Ctrl: Result.Failure(Validation, "Illegal state transition")
    else legal transition
        Sub->>Sub: Raise SubscriptionStatusChangedEvent
        H->>Repo: Update(Subscription)
        H-->>Ctrl: Result.Success
        alt newStatus == Deactivated
            Note over H: SchoolDeactivationHandler (subscribed to event)<br/>immediately revokes all active sessions for that School (FR-PLAT-11)
        end
    end
```

---

## 5. Module Design Summary Table

| Module | Key Commands | Key Queries | Key Domain Events |
|---|---|---|---|
| Identity | LoginCommand, RefreshTokenCommand, EnableMfaCommand, ResetPasswordCommand | GetCurrentUserQuery | LoginAttemptedEvent, PasswordResetEvent, MfaEnabledEvent |
| PlatformManagement | OnboardSchoolCommand, TransitionSubscriptionCommand, ConfigureServicesCommand | GetPlatformAnalyticsQuery, GetSchoolListQuery | SchoolOnboardedEvent, SubscriptionStatusChangedEvent |
| SchoolManagement | UpdateSchoolProfileCommand, UpdateBrandingCommand | GetSchoolProfileQuery | SchoolProfileUpdatedEvent |
| Academics — Student | CreateStudentCommand, PromoteStudentCommand, DeactivateStudentCommand | GetStudentListQuery, GetStudentProfileQuery | StudentCreatedEvent, StudentPromotedEvent |
| Academics — Parent | InviteParentCommand, ActivateParentAccountCommand, LinkStudentCommand | GetParentDashboardQuery | ParentInvitedEvent, ParentAccountActivatedEvent |
| Academics — Teacher | CreateTeacherCommand, AssignSubjectCommand | GetTeacherWorkloadQuery | TeacherCreatedEvent, SubjectAssignedEvent |
| Academics — Class/Subject | CreateClassCommand, CreateSubjectCommand, SetActiveAcademicYearCommand | GetClassListQuery | AcademicYearActivatedEvent |
| Attendance | MarkAttendanceCommand, CorrectAttendanceCommand | GetAttendanceSummaryQuery | AttendanceMarkedEvent, AttendanceCorrectedEvent |
| Examination | CreateExamCommand, EnterMarksCommand, ReviseMarksCommand, GenerateReportCardCommand | GetResultsQuery, GetReportCardQuery | MarksEnteredEvent, MarksRevisedEvent, ReportCardGeneratedEvent |
| Fees | DefineFeeStructureCommand, RecordPaymentCommand | GetFeeDueQuery, GetDefaulterListQuery | FeePaidEvent, InstallmentOverdueEvent |
| Assignment | CreateAssignmentCommand, SubmitAssignmentCommand | GetAssignmentListQuery | AssignmentCreatedEvent, AssignmentSubmittedEvent |
| Leave | RequestLeaveCommand, ApproveLeaveCommand, RejectLeaveCommand | GetLeaveRequestsQuery | LeaveRequestedEvent, LeaveApprovedEvent |
| Communication | (internal — triggered by other modules' events, not directly user-invoked) | GetNotificationsQuery | NotificationSentEvent |
| Reporting | ExportReportCommand | — | ReportExportedEvent |
| Audit | (no commands — write-only via event subscription) | GetAuditLogsQuery (scoped per Section 8 visibility rules) | — |

---

## 6. Domain Event → Handler Map (Audit & Notification Fan-Out)

```mermaid
flowchart LR
    EV["Any Domain Event<br/>(StudentCreatedEvent, FeePaidEvent,<br/>AttendanceCorrectedEvent, etc.)"]
    EV --> AUD["AuditLoggingHandler<br/>(subscribes to ALL events — universal)"]
    EV -->|"only for: FeePaidEvent, ParentInvitedEvent,<br/>LeaveApprovedEvent, ReportCardGeneratedEvent"| NOTIF["NotificationDispatchHandler"]
    EV -->|"only for: SubscriptionStatusChangedEvent"| DEACT["SchoolDeactivationHandler"]
```

`AuditLoggingHandler` is registered against the base `IDomainEvent` interface rather than each concrete event type — this is the structural mechanism (referenced in HLD Section 8.1) that guarantees a newly added event type is audited automatically, with zero extra wiring required by the developer who adds it.

---

## 7. Decision Blocks — LLD-Level

### 7.1 Optimistic Concurrency via RowVersion

- **Assumption:** Marks and attendance are the two entities most likely to be edited near-simultaneously by different staff (e.g., two teachers, or a teacher and a School Admin correcting the same record).
- **Design Decision:** Every entity carries `RowVersion` (SQL Server `rowversion`/`timestamp`); EF Core's built-in concurrency token support rejects a save if the row changed since it was read.
- **Tradeoffs:** Occasional `Conflict` responses requiring the user to refresh and retry, versus silent last-write-wins data loss.
- **Alternatives Considered:** Pessimistic locking (row locks) — rejected, unnecessary contention overhead for a system with low concurrent-edit frequency per record; last-write-wins (no concurrency control) — rejected outright given FR-ATT-02/FR-EXM-05's explicit requirement to preserve correction history accurately.
- **Risks:** Increases conflict-handling code on the frontend.
- **Mitigation:** Standardized `Conflict` error type (Section 2.3) with a consistent frontend pattern ("This record was updated by someone else — reload and try again"), defined once in 06-Frontend-Architecture.

### 7.2 Domain Constructors Enforce Invariants

- **Design Decision:** Entities like `Student`, `Subscription`, `Attendance` do not expose public setters for critical fields — state changes happen only through named domain methods (`Promote()`, `TransitionTo()`, `MarkCorrected()`) that enforce business rules (e.g., a non-empty correction reason) at the object level, not just in the Command Handler or database constraint.
- **Why this matters for an AI-assisted solo developer:** it prevents a future AI-generated handler from accidentally bypassing a business rule by directly setting a property — the compiler/domain model itself closes that door.

### 7.3 Soft Delete Enforcement

- **Design Decision:** `SoftDeletableEntity.IsDeleted` is enforced by a second EF Core Global Query Filter, layered with the tenant filter from HLD Section 6.3 (`WHERE SchoolId = @tenant AND IsDeleted = 0`). No repository or handler needs to remember to filter deleted records manually.
- **Risk:** A developer needing to query *including* deleted records (e.g., an audit/history view) must explicitly call `.IgnoreQueryFilters()` — a deliberate, visible code action, not an accidental default.

---

## 8. Risks (LLD-Level)

| Risk | Mitigation |
|---|---|
| Domain event handler chain silently fails to publish (e.g., exception inside `AuditLoggingHandler`) and swallows the error | `DomainEventDispatchBehavior` wraps event publishing in its own try/catch that logs failures to a separate fallback log and does **not** roll back the already-committed business transaction, but does alert via a high-severity log entry — audit failure must never block a parent from being notified their fee was paid |
| Proliferation of near-identical Command/Query classes makes the codebase large | Accepted tradeoff per Section 2.1 decision block — mitigated by strict naming conventions and folder-per-module structure keeping each module's surface area small and locatable |
| RowVersion conflicts confuse non-technical school staff (Accountant, Receptionist) | Frontend messaging standardized per Section 7.1 mitigation; kept in scope for 06-Frontend-Architecture |

---

## 9. Open Items for 04-Database-Design

1. Exact column types/lengths, nullable constraints, and check constraints for every entity above.
2. Composite index design for `(SchoolId, ...)` prefixed lookups (e.g., `(SchoolId, Subdomain)` unique on `School`, `(SchoolId, AdmissionNumber)` unique on `Student`).
3. Whether `AuditLog` lives in the same database/table set as business data for MVP, or a separate table group from day one in anticipation of the Section 9 (HLD) extraction path.
4. Cascade delete vs. restrict rules for soft-deleted parent records with active children (e.g., deactivating a `ClassRoom` with active `Student` records).

---

## 10. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial LLD drafted from HLD v1.0 |


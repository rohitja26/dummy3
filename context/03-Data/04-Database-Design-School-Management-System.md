# Database Design Document
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 03-LLD
**Referenced By:** 05-RBAC-Permissions, 07-API-Design, 08-Audit-Logging-Design

---

## 1. Purpose & Binding Inputs

This document defines the physical SQL Server schema for the SMS platform. It is constrained by two upstream documents that carry different authority:

- **03-LLD-School-Management-System.md** — the domain model (entities, behavior, invariants). Non-binding on exact column names; binding on entity existence, relationships, and business rules.
- **Database Architecture Decisions v1.0 (Approved)** — supplied directly by the architecture owner with `Status: Approved`. **Binding.** Where this document conflicts with LLD naming or assumptions, the Approved decisions doc wins, and the conflict is resolved explicitly in Section 1.1 below rather than silently.

### 1.1 Reconciliation Notes (LLD vs. Approved Decisions)

| Topic | LLD said | Approved Decisions doc says | Resolution |
|---|---|---|---|
| Audit timestamp/actor naming | `ModifiedAt` / `ModifiedBy` | `UpdatedAt` / `UpdatedBy` | **Adopt `UpdatedAt`/`UpdatedBy`** (approved doc is binding). Flag as an action item: 03-LLD's `BaseEntity` property names should be renamed to match before implementation, to avoid an EF Core property-to-column name mismatch requiring extra `.HasColumnName()` mapping noise. |
| Entity state representation | Domain-specific enums per entity (`StudentStatus`, `SubscriptionStatus`, `AttendanceStatus`, etc.) | Generic 4-value lifecycle: `1=Active, 2=Inactive, 3=Archived, 4=Deleted` | **Both, scoped differently.** Entities with BRD-documented business state machines (Student, Subscription, Attendance, FeeInstallment, LeaveRequest, AssignmentSubmission) keep their richer domain-specific `TINYINT` enums — collapsing `Subscription.Status` (Trial/Active/GracePeriod/Suspended/Deactivated/Expired) into a generic 4-value scheme would lose business meaning the BRD explicitly requires (Section 6.2). The generic `RecordStatus` (Active/Inactive/Archived) pattern is used for simple reference/master-data entities with no documented richer lifecycle: `Teacher`, `ClassRoom`, `Section`, `Subject`, `Role`, `Service`. **The 4th generic value, `Deleted`, is never used** — deletion is handled exclusively by `IsDeleted` (Section 6) to avoid two competing "this record is gone" signals on the same table. |
| AuditLog actor role | `RoleAtTimeOfAction` (string snapshot) | `RoleId` (FK) | **Both.** `RoleId` is kept as specified (enables joins/filtering by role). A `RoleNameSnapshot NVARCHAR(100)` column is added so an audit record remains meaningful in plain text even if a role is later renamed — audit immutability (FR-AUD-03) means the record shouldn't change *meaning* just because the `Roles` table changes after the fact. |
| Unique constraint behavior for soft-deleted rows | Not addressed | `UNIQUE(SchoolId, AdmissionNumber)` etc. | **Refined to filtered unique indexes** (`WHERE IsDeleted = 0`). A plain unique constraint would permanently block reuse of an admission number, employee number, or subdomain after the original record is soft-deleted, which contradicts the soft-delete philosophy itself. See Section 6. |
| Storage quota tracking (BRD FR-PLAT-12) | Not addressed | Not addressed | **New table added** (`SchoolStorageUsage`, Section 4.11) — required to satisfy BRD FR-PLAT-12 and HLD Section 10; not a conflict, just a gap the Approved doc didn't cover. |

All other decisions in the Approved doc (GUID PKs with `NEWSEQUENTIALID()`, shared-DB/shared-schema, `SchoolId`-first composite indexing, no cascade delete, RowVersion concurrency) are adopted as-is with no modification.

---

## 2. Schema-Wide Conventions

### 2.1 Primary Keys

```sql
Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY
```

### Decision Block: NEWSEQUENTIALID() Tradeoff (carried forward, not re-litigated)

- **Accepted as-is per Approved doc.** Noted for implementation awareness: `NEWSEQUENTIALID()` values are sequential-ish (tied to host MAC address and time), which is what reduces clustered-index fragmentation — but it also means they are **not** cryptographically unguessable in the way `NEWID()` values are. This is fine because the Approved doc's "prevents enumeration attacks" argument rests on GUIDs vs. sequential integers, not on `NEWSEQUENTIALID()` vs. `NEWID()`. **Action item carried to 07-API-Design:** primary keys are still not to be treated as a secrecy boundary — authorization (Section 6.3 of HLD) is what actually prevents unauthorized access, not GUID unpredictability.

### 2.2 Standard Audit Columns (applied to every business table unless noted)

```sql
CreatedAt   DATETIME2         NOT NULL DEFAULT (SYSUTCDATETIME()),
CreatedBy   UNIQUEIDENTIFIER  NOT NULL,
UpdatedAt   DATETIME2         NULL,
UpdatedBy   UNIQUEIDENTIFIER  NULL,
DeletedAt   DATETIME2         NULL,
DeletedBy   UNIQUEIDENTIFIER  NULL,
IsDeleted   BIT               NOT NULL DEFAULT (0),
RowVersion  ROWVERSION        NOT NULL
```

Referred to below as **`[StandardAuditColumns]`** to avoid repetition; every `CREATE TABLE` in Section 4 includes these unless explicitly marked otherwise (junction tables, `AuditLogs` itself).

### 2.3 Tenant Isolation Rule

Every business entity except the platform-root tables (`Schools`, `Subscriptions`, `Services`) carries:

```sql
SchoolId UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id)
```

This is the column the EF Core Global Query Filter (HLD Section 6.3, Layer 4) filters on. `Subscriptions.SchoolId` and `SchoolServices.SchoolId` are present too, but as an ordinary FK relationship rather than a "tenant isolation" column, since `Subscription`/`SchoolService` rows are only ever read in a Platform-Portal context where the elevated `IPlatformQueryService` (HLD Section 6.3, Layer 5) already applies, not the tenant-scoped filter.

### 2.4 Naming Conventions

- Tables: plural PascalCase (`Students`, `FeePayments`).
- Primary key: always `Id`.
- Foreign keys: `<ReferencedEntitySingular>Id` (`SchoolId`, `StudentId`, `ExamId`).
- Status/enum columns: `TINYINT`, with the value mapping documented as an inline SQL comment at the point of declaration (single source of truth, avoids drift between this doc and code).

### 2.5 Delete & Foreign Key Policy

- **No `CASCADE DELETE`, anywhere, ever.** All foreign keys default to `ON DELETE NO ACTION` (the SQL Server default) unless `SET NULL` is explicitly appropriate.
- Deletion is **restricted at the application layer** before it would ever reach the database: a Command Handler attempting to deactivate a `ClassRoom` with active `Students` returns a `Conflict` `Result` (LLD Section 2.3) before any DB call is made. The database's `NO ACTION` default is the second line of defense, not the first.
- "Delete" in this system almost always means **soft delete** (`IsDeleted = 1`) per Section 6, not a SQL `DELETE` statement at all.

---

## 3. Entity-Relationship Diagrams

Grouped by module for readability — a single 36-table ER diagram would be unreadable. Cardinalities shown; soft-delete/audit columns omitted from the diagrams themselves (they're identical across every table per Section 2.2) and shown only in the DDL in Section 4.

### 3.1 Identity & RBAC

```mermaid
erDiagram
    USERS ||--o{ USER_ROLES : has
    ROLES ||--o{ USER_ROLES : "assigned to"
    ROLES ||--o{ ROLE_PERMISSIONS : has
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : "granted via"
    USERS ||--o{ REFRESH_TOKENS : issues
    SCHOOLS ||--o{ USERS : "scopes (nullable for platform users)"
    SCHOOLS ||--o{ ROLES : "scopes (nullable for system roles)"

    USERS {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK "nullable"
        nvarchar Email
        nvarchar PasswordHash
        bit MfaEnabled
        tinyint TenantType "1=Platform,2=School"
    }
    ROLES {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK "nullable"
        nvarchar Name
        bit IsSystemRole
    }
    PERMISSIONS {
        uniqueidentifier Id PK
        nvarchar Resource
        nvarchar Action
        nvarchar Code
    }
```

### 3.2 Platform & Subscription

```mermaid
erDiagram
    SCHOOLS ||--|| SUBSCRIPTIONS : has
    SCHOOLS ||--o{ SCHOOL_SERVICES : subscribes
    SERVICES ||--o{ SCHOOL_SERVICES : "offered as"

    SCHOOLS {
        uniqueidentifier Id PK
        nvarchar Name
        nvarchar Subdomain UK
        bit IsActive
    }
    SUBSCRIPTIONS {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK
        tinyint PlanType
        tinyint Status
        date ExpiryDate
    }
```

### 3.3 Academic Structure

```mermaid
erDiagram
    SCHOOLS ||--o{ ACADEMIC_YEARS : has
    ACADEMIC_YEARS ||--o{ CLASSROOMS : contains
    CLASSROOMS ||--o{ SECTIONS : contains
    CLASSROOMS ||--o{ CLASS_SUBJECTS : teaches
    SUBJECTS ||--o{ CLASS_SUBJECTS : "taught in"

    CLASSROOMS {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK
        uniqueidentifier AcademicYearId FK
        nvarchar Name
    }
    SECTIONS {
        uniqueidentifier Id PK
        uniqueidentifier ClassRoomId FK
        nvarchar Name
        int Capacity
    }
```

### 3.4 People

```mermaid
erDiagram
    SECTIONS ||--o{ STUDENT_ENROLLMENTS : enrolls
    STUDENTS ||--o{ STUDENT_ENROLLMENTS : has
    STUDENTS ||--o{ STUDENT_DOCUMENTS : has
    PARENTS ||--o{ PARENT_STUDENTS : links
    STUDENTS ||--o{ PARENT_STUDENTS : "linked by"
    TEACHERS ||--o{ TEACHER_SUBJECT_ASSIGNMENTS : assigned
    CLASSROOMS ||--o{ TEACHER_SUBJECT_ASSIGNMENTS : "taught by"
    SUBJECTS ||--o{ TEACHER_SUBJECT_ASSIGNMENTS : covers
    USERS ||--o| STUDENTS : "login for"
    USERS ||--o| PARENTS : "login for"
    USERS ||--o| TEACHERS : "login for"

    STUDENTS {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK
        uniqueidentifier UserId FK
        nvarchar AdmissionNumber
        tinyint Status
    }
    STUDENT_ENROLLMENTS {
        uniqueidentifier Id PK
        uniqueidentifier StudentId FK
        uniqueidentifier SectionId FK
        nvarchar EnrollmentNumber
        tinyint EnrollmentStatus
    }
```

### 3.5 Attendance & Examination

```mermaid
erDiagram
    SECTIONS ||--o{ ATTENDANCE : "recorded for"
    STUDENTS ||--o{ ATTENDANCE : has
    EXAMS ||--o{ EXAM_SUBJECTS : includes
    EXAM_SUBJECTS ||--o{ MARKS : scored
    STUDENTS ||--o{ MARKS : earns
    STUDENTS ||--o{ REPORT_CARDS : has

    ATTENDANCE {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK
        uniqueidentifier StudentId FK
        date AttendanceDate
        tinyint Status
        tinyint Source
    }
    MARKS {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK
        uniqueidentifier ExamSubjectId FK
        uniqueidentifier StudentId FK
        decimal ObtainedMarks
    }
```

### 3.6 Fee Management

```mermaid
erDiagram
    FEE_STRUCTURES ||--o{ FEE_STRUCTURE_ITEMS : composed_of
    FEE_STRUCTURES ||--o{ FEE_INSTALLMENTS : generates
    STUDENTS ||--o{ FEE_INSTALLMENTS : owes
    FEE_INSTALLMENTS ||--o{ FEE_PAYMENTS : "paid via"
    FEE_PAYMENTS ||--|| RECEIPTS : produces

    FEE_INSTALLMENTS {
        uniqueidentifier Id PK
        uniqueidentifier SchoolId FK
        uniqueidentifier StudentId FK
        decimal AmountDue
        decimal AmountPaid
        tinyint Status
    }
```

### 3.7 Assignment, Leave, Communication & Audit

```mermaid
erDiagram
    CLASSROOMS ||--o{ ASSIGNMENTS : "given in"
    ASSIGNMENTS ||--o{ ASSIGNMENT_SUBMISSIONS : receives
    STUDENTS ||--o{ ASSIGNMENT_SUBMISSIONS : submits
    USERS ||--o{ LEAVE_REQUESTS : files
    USERS ||--o{ NOTIFICATIONS : receives
    SCHOOLS ||--o{ AUDIT_LOGS : "scoped to (nullable)"
    USERS ||--o{ AUDIT_LOGS : performs
```

---

## 4. Complete Schema (DDL)

### 4.1 Identity & RBAC

```sql
CREATE TABLE Schools (
    Id          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    Name        NVARCHAR(200)    NOT NULL,
    Subdomain   NVARCHAR(63)     NOT NULL,
    LogoUrl     NVARCHAR(500)    NULL,
    ThemeColor  NVARCHAR(7)      NULL,           -- hex color
    IsActive    BIT              NOT NULL DEFAULT (1),
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Schools_Subdomain ON Schools(Subdomain) WHERE IsDeleted = 0;

CREATE TABLE Users (
    Id               UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId         UNIQUEIDENTIFIER NULL REFERENCES Schools(Id),   -- NULL for Platform users
    TenantType       TINYINT          NOT NULL,                     -- 1=Platform, 2=School
    Email            NVARCHAR(256)    NOT NULL,
    PasswordHash     NVARCHAR(500)    NOT NULL,
    MfaEnabled       BIT              NOT NULL DEFAULT (0),
    MfaSecret        NVARCHAR(200)    NULL,
    IsActive         BIT              NOT NULL DEFAULT (1),
    FailedLoginCount INT              NOT NULL DEFAULT (0),
    LockoutEndAt     DATETIME2        NULL,
    [StandardAuditColumns]
);
-- Composite unique: SQL Server treats two NULL SchoolId rows with the SAME email as a duplicate
-- (NULLs are equal for uniqueness purposes), which is the desired behavior for Platform user emails.
CREATE UNIQUE INDEX IX_Users_School_Email ON Users(SchoolId, Email) WHERE IsDeleted = 0;

CREATE TABLE Roles (
    Id           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    TenantId     UNIQUEIDENTIFIER NULL REFERENCES Tenants(Id),
    SchoolId     UNIQUEIDENTIFIER NULL REFERENCES Schools(Id),   -- NULL for the 9 system roles
    Name         NVARCHAR(100)    NOT NULL,
    IsSystemRole BIT              NOT NULL DEFAULT (0),
    RecordStatus TINYINT          NOT NULL DEFAULT (1),          -- 1=Active,2=Inactive,3=Archived
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Roles_School_Name ON Roles(TenantId, SchoolId, Name) WHERE IsDeleted = 0;

CREATE TABLE Permissions (
    Id       UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    Resource NVARCHAR(100) NOT NULL,
    Action   NVARCHAR(100) NOT NULL,
    Code     AS (Resource + '.' + Action) PERSISTED,             -- computed, e.g. 'Student.View'
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Permissions_Code ON Permissions(Code);

-- Pure junction tables: composite PK, minimal audit (creation only — role/permission
-- changes are themselves captured in AuditLogs at the application layer, FR-AUD-01).
CREATE TABLE RolePermissions (
    RoleId       UNIQUEIDENTIFIER NOT NULL REFERENCES Roles(Id),
    PermissionId UNIQUEIDENTIFIER NOT NULL REFERENCES Permissions(Id),
    CreatedAt    DATETIME2        NOT NULL DEFAULT (SYSUTCDATETIME()),
    CreatedBy    UNIQUEIDENTIFIER NOT NULL,
    PRIMARY KEY (RoleId, PermissionId)
);

CREATE TABLE UserRoles (
    UserId    UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    RoleId    UNIQUEIDENTIFIER NOT NULL REFERENCES Roles(Id),
    CreatedAt DATETIME2        NOT NULL DEFAULT (SYSUTCDATETIME()),
    CreatedBy UNIQUEIDENTIFIER NOT NULL,
    PRIMARY KEY (UserId, RoleId)
);

CREATE TABLE RefreshTokens (
    Id         UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    UserId     UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    TokenHash  NVARCHAR(500)    NOT NULL,        -- never store raw token
    ExpiresAt  DATETIME2        NOT NULL,
    IsRevoked  BIT              NOT NULL DEFAULT (0),
    CreatedByIp NVARCHAR(45)    NULL,
    CreatedAt  DATETIME2        NOT NULL DEFAULT (SYSUTCDATETIME())
);
CREATE INDEX IX_RefreshTokens_UserId ON RefreshTokens(UserId);
CREATE UNIQUE INDEX IX_RefreshTokens_TokenHash ON RefreshTokens(TokenHash);
```

### 4.2 Platform & Subscription

```sql
CREATE TABLE Subscriptions (
    Id              UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId        UNIQUEIDENTIFIER NOT NULL UNIQUE REFERENCES Schools(Id),  -- 1:1
    PlanType        TINYINT NOT NULL,            -- 1=Trial,2=Monthly,3=Yearly
    Status          TINYINT NOT NULL,            -- 1=Trial,2=Active,3=GracePeriod,4=Suspended,5=Deactivated,6=Expired
    StartDate       DATE    NOT NULL,
    ExpiryDate      DATE    NOT NULL,
    GracePeriodEndsAt DATE  NULL,
    StorageQuotaGb  DECIMAL(10,2) NOT NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_Subscriptions_Status_Expiry ON Subscriptions(Status, ExpiryDate);  -- drives the background expiry job (HLD 8.4)

CREATE TABLE Services (
    Id           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    Name         NVARCHAR(150) NOT NULL,
    Price        DECIMAL(10,2) NOT NULL,
    IsCore       BIT NOT NULL DEFAULT (0),
    RecordStatus TINYINT NOT NULL DEFAULT (1),
    [StandardAuditColumns]
);

CREATE TABLE SchoolServices (
    Id        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId  UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    ServiceId UNIQUEIDENTIFIER NOT NULL REFERENCES Services(Id),
    AddedAt   DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    RemovedAt DATETIME2 NULL,                    -- tracks history without deleting the row
    CreatedBy UNIQUEIDENTIFIER NOT NULL
);
CREATE UNIQUE INDEX IX_SchoolServices_Active ON SchoolServices(SchoolId, ServiceId) WHERE RemovedAt IS NULL;
```

### 4.3 Academic Structure

```sql
CREATE TABLE AcademicYears (
    Id        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId  UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    Label     NVARCHAR(20) NOT NULL,             -- e.g. '2026-2027'
    StartDate DATE NOT NULL,
    EndDate   DATE NOT NULL,
    IsActive  BIT NOT NULL DEFAULT (0),
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_AcademicYears_School_Label ON AcademicYears(SchoolId, Label) WHERE IsDeleted = 0;
CREATE INDEX IX_AcademicYears_School_Active ON AcademicYears(SchoolId, IsActive);

CREATE TABLE ClassRooms (
    Id             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId       UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    AcademicYearId UNIQUEIDENTIFIER NOT NULL REFERENCES AcademicYears(Id),
    Name           NVARCHAR(50) NOT NULL,        -- e.g. 'Grade 8'
    RecordStatus   TINYINT NOT NULL DEFAULT (1),
    [StandardAuditColumns]
);
CREATE INDEX IX_ClassRooms_School_Year ON ClassRooms(SchoolId, AcademicYearId);

CREATE TABLE Sections (
    Id          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId    UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    ClassRoomId UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    Name        NVARCHAR(20) NOT NULL,           -- e.g. 'A'
    Capacity    INT NOT NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Sections_Class_Name ON Sections(ClassRoomId, Name) WHERE IsDeleted = 0;

CREATE TABLE Subjects (
    Id           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId     UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    Name         NVARCHAR(100) NOT NULL,
    Code         NVARCHAR(20)  NOT NULL,
    RecordStatus TINYINT NOT NULL DEFAULT (1),
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Subjects_School_Code ON Subjects(SchoolId, Code) WHERE IsDeleted = 0;

CREATE TABLE ClassSubjects (
    ClassRoomId UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    SubjectId   UNIQUEIDENTIFIER NOT NULL REFERENCES Subjects(Id),
    CreatedAt   DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    CreatedBy   UNIQUEIDENTIFIER NOT NULL,
    PRIMARY KEY (ClassRoomId, SubjectId)
);
```

### 4.4 People — Student, Parent, Teacher

```sql
CREATE TABLE Students (
    Id              UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId        UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    UserId          UNIQUEIDENTIFIER NULL REFERENCES Users(Id),
    FirstName       NVARCHAR(100) NOT NULL,
    LastName        NVARCHAR(100) NOT NULL,
    DateOfBirth     DATE NOT NULL,
    Gender          TINYINT NULL,                -- 1=Male,2=Female,3=Other
    AdmissionNumber NVARCHAR(50) NOT NULL,
    Status          TINYINT NOT NULL DEFAULT (1),  -- 1=Active,2=Alumni,3=Withdrawn,4=Inactive
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Students_Admission ON Students(SchoolId, AdmissionNumber) WHERE IsDeleted = 0;

CREATE TABLE StudentEnrollments (
    Id                   UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId             UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    StudentId            UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    AcademicYearId       UNIQUEIDENTIFIER NOT NULL REFERENCES AcademicYears(Id),
    ClassRoomId          UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    SectionId            UNIQUEIDENTIFIER NOT NULL REFERENCES Sections(Id),
    PreviousEnrollmentId UNIQUEIDENTIFIER NULL REFERENCES StudentEnrollments(Id),
    AdmissionId          UNIQUEIDENTIFIER NULL,
    RollNumber           INT NULL,
    EnrollmentNumber     NVARCHAR(50) NOT NULL,
    EnrollmentStatus     TINYINT NOT NULL,
    EnrollmentType       TINYINT NOT NULL,
    StartDate            DATE NOT NULL,
    EndDate              DATE NULL,
    AdmissionDate        DATE NULL,
    PromotionDate        DATE NULL,
    TransferDate         DATE NULL,
    GraduationDate       DATE NULL,
    ExitReason           NVARCHAR(500) NULL,
    Remarks              NVARCHAR(500) NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_StudentEnrollments_EnrollmentNum ON StudentEnrollments(SchoolId, EnrollmentNumber) WHERE IsDeleted = 0;
CREATE INDEX IX_StudentEnrollments_Section ON StudentEnrollments(SchoolId, SectionId);
CREATE INDEX IX_StudentEnrollments_AcademicYear ON StudentEnrollments(SchoolId, AcademicYearId);

CREATE TABLE StudentDocuments (
    Id           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId     UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    StudentId    UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    DocumentType NVARCHAR(100) NOT NULL,
    FileUrl      NVARCHAR(500) NOT NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_StudentDocuments_Student ON StudentDocuments(SchoolId, StudentId);

CREATE TABLE Parents (
    Id        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId  UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    UserId    UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    FullName  NVARCHAR(200) NOT NULL,
    Phone     NVARCHAR(20)  NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_Parents_School ON Parents(SchoolId);

CREATE TABLE ParentStudents (
    Id           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId     UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    ParentId     UNIQUEIDENTIFIER NOT NULL REFERENCES Parents(Id),
    StudentId    UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    Relationship NVARCHAR(50) NOT NULL,           -- 'Father','Mother','Guardian'
    CreatedAt    DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    CreatedBy    UNIQUEIDENTIFIER NOT NULL
);
CREATE UNIQUE INDEX IX_ParentStudents_Pair ON ParentStudents(ParentId, StudentId);
CREATE INDEX IX_ParentStudents_Student ON ParentStudents(SchoolId, StudentId);  -- "who are this student's parents"

CREATE TABLE Teachers (
    Id             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId       UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    UserId         UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    FullName       NVARCHAR(200) NOT NULL,
    EmployeeNumber NVARCHAR(50)  NOT NULL,
    RecordStatus   TINYINT NOT NULL DEFAULT (1),  -- 1=Active,2=Inactive,3=Archived
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Teachers_EmployeeNumber ON Teachers(SchoolId, EmployeeNumber) WHERE IsDeleted = 0;

CREATE TABLE TeacherSubjectAssignments (
    Id          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId    UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    TeacherId   UNIQUEIDENTIFIER NOT NULL REFERENCES Teachers(Id),
    ClassRoomId UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    SubjectId   UNIQUEIDENTIFIER NOT NULL REFERENCES Subjects(Id),
    CreatedAt   DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    CreatedBy   UNIQUEIDENTIFIER NOT NULL
);
CREATE UNIQUE INDEX IX_TeacherSubjectAssignments_Triplet ON TeacherSubjectAssignments(TeacherId, ClassRoomId, SubjectId);
CREATE INDEX IX_TeacherSubjectAssignments_Teacher ON TeacherSubjectAssignments(SchoolId, TeacherId);  -- "what does this teacher teach" (FR-TCH-03 scope check)
```

### 4.5 Attendance

```sql
CREATE TABLE Attendance (
    Id               UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId         UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    StudentId        UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    SectionId        UNIQUEIDENTIFIER NOT NULL REFERENCES Sections(Id),
    AttendanceDate   DATE NOT NULL,
    Status           TINYINT NOT NULL,            -- 1=Present,2=Absent,3=Late,4=Excused
    Source           TINYINT NOT NULL DEFAULT (1), -- 1=Manual,2=QR,3=RFID,4=Biometric (reserved, BRD Section 9)
    MarkedBy         UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    CorrectionReason NVARCHAR(500) NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Attendance_Student_Date ON Attendance(SchoolId, StudentId, AttendanceDate) WHERE IsDeleted = 0;
CREATE INDEX IX_Attendance_Section_Date ON Attendance(SchoolId, SectionId, AttendanceDate);  -- class register view
```

### 4.6 Examination

```sql
CREATE TABLE Exams (
    Id             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId       UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    AcademicYearId UNIQUEIDENTIFIER NOT NULL REFERENCES AcademicYears(Id),
    ClassRoomId    UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    Name           NVARCHAR(150) NOT NULL,
    Type           TINYINT NOT NULL,              -- 1=Unit,2=MidTerm,3=Final,4=Other
    ExamDate       DATE NOT NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_Exams_School_Class ON Exams(SchoolId, ClassRoomId);

CREATE TABLE ExamSubjects (
    Id        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId  UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    ExamId    UNIQUEIDENTIFIER NOT NULL REFERENCES Exams(Id),
    SubjectId UNIQUEIDENTIFIER NOT NULL REFERENCES Subjects(Id),
    MaxMarks  DECIMAL(6,2) NOT NULL,
    Weightage DECIMAL(5,2) NOT NULL DEFAULT (1.0),
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_ExamSubjects_Pair ON ExamSubjects(ExamId, SubjectId) WHERE IsDeleted = 0;

CREATE TABLE Marks (
    Id              UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId        UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),  -- denormalized for direct tenant-filter + indexing (avoids join through ExamSubjects->Exams)
    ExamSubjectId   UNIQUEIDENTIFIER NOT NULL REFERENCES ExamSubjects(Id),
    StudentId       UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    ObtainedMarks   DECIMAL(6,2) NOT NULL,
    EnteredBy       UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    RevisionReason  NVARCHAR(500) NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Marks_Student_ExamSubject ON Marks(SchoolId, StudentId, ExamSubjectId) WHERE IsDeleted = 0;

CREATE TABLE ReportCards (
    Id                  UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId            UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    StudentId           UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    AcademicYearId      UNIQUEIDENTIFIER NOT NULL REFERENCES AcademicYears(Id),
    Term                NVARCHAR(50) NOT NULL,
    OverallPercentage   DECIMAL(5,2) NULL,
    Grade               NVARCHAR(10) NULL,
    GeneratedFileUrl    NVARCHAR(500) NOT NULL,
    GeneratedAt         DATETIME2 NOT NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_ReportCards_Student_Term ON ReportCards(SchoolId, StudentId, AcademicYearId, Term) WHERE IsDeleted = 0;
```

### 4.7 Fee Management

```sql
CREATE TABLE FeeStructures (
    Id             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId       UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    ClassRoomId    UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    AcademicYearId UNIQUEIDENTIFIER NOT NULL REFERENCES AcademicYears(Id),
    Name           NVARCHAR(150) NOT NULL,
    TotalAmount    DECIMAL(12,2) NOT NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_FeeStructures_School_Class_Year ON FeeStructures(SchoolId, ClassRoomId, AcademicYearId);

CREATE TABLE FeeStructureItems (
    Id              UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId        UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    FeeStructureId  UNIQUEIDENTIFIER NOT NULL REFERENCES FeeStructures(Id),
    Component       NVARCHAR(100) NOT NULL,        -- 'Tuition','Transport',...
    Amount          DECIMAL(10,2) NOT NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_FeeStructureItems_Structure ON FeeStructureItems(SchoolId, FeeStructureId);

CREATE TABLE FeeInstallments (
    Id                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId          UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    StudentId         UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    FeeStructureId    UNIQUEIDENTIFIER NOT NULL REFERENCES FeeStructures(Id),
    InstallmentNumber INT NOT NULL,
    AmountDue         DECIMAL(10,2) NOT NULL,
    DueDate           DATE NOT NULL,
    AmountPaid        DECIMAL(10,2) NOT NULL DEFAULT (0),
    Status            TINYINT NOT NULL DEFAULT (1),  -- 1=Pending,2=PartiallyPaid,3=Paid,4=Overdue
    [StandardAuditColumns],
    CONSTRAINT CK_FeeInstallments_AmountPaid CHECK (AmountPaid <= AmountDue)
);
CREATE INDEX IX_FeeInstallments_Student ON FeeInstallments(SchoolId, StudentId);
CREATE INDEX IX_FeeInstallments_Status_Due ON FeeInstallments(SchoolId, Status, DueDate);  -- defaulter list (FR-FEE-06)

CREATE TABLE FeePayments (
    Id                  UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId            UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    FeeInstallmentId    UNIQUEIDENTIFIER NOT NULL REFERENCES FeeInstallments(Id),
    Amount              DECIMAL(10,2) NOT NULL,
    Mode                TINYINT NOT NULL,            -- 1=Cash,2=UPI
    GatewayTransactionId NVARCHAR(200) NULL,          -- reserved, BRD Section 9 — null in MVP
    PaidAt              DATETIME2 NOT NULL,
    RecordedBy          UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    [StandardAuditColumns]
);
CREATE INDEX IX_FeePayments_Installment ON FeePayments(SchoolId, FeeInstallmentId);
CREATE INDEX IX_FeePayments_PaidAt ON FeePayments(SchoolId, PaidAt DESC);  -- collections-by-date-range report

CREATE TABLE Receipts (
    Id            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId      UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    FeePaymentId  UNIQUEIDENTIFIER NOT NULL UNIQUE REFERENCES FeePayments(Id),  -- 1:1
    ReceiptNumber NVARCHAR(50) NOT NULL,
    FileUrl       NVARCHAR(500) NOT NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_Receipts_School_Number ON Receipts(SchoolId, ReceiptNumber) WHERE IsDeleted = 0;
```

### 4.8 Assignment & Leave

```sql
CREATE TABLE Assignments (
    Id                 UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId           UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    ClassRoomId        UNIQUEIDENTIFIER NOT NULL REFERENCES ClassRooms(Id),
    SubjectId          UNIQUEIDENTIFIER NOT NULL REFERENCES Subjects(Id),
    CreatedByTeacherId UNIQUEIDENTIFIER NOT NULL REFERENCES Teachers(Id),
    Title              NVARCHAR(200) NOT NULL,
    Instructions       NVARCHAR(MAX) NOT NULL,
    DueDate            DATE NOT NULL,
    AttachmentUrl      NVARCHAR(500) NULL,
    [StandardAuditColumns]
);
CREATE INDEX IX_Assignments_Class ON Assignments(SchoolId, ClassRoomId, DueDate);

CREATE TABLE AssignmentSubmissions (
    Id           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId     UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    AssignmentId UNIQUEIDENTIFIER NOT NULL REFERENCES Assignments(Id),
    StudentId    UNIQUEIDENTIFIER NOT NULL REFERENCES Students(Id),
    Status       TINYINT NOT NULL DEFAULT (1),     -- 1=NotSubmitted,2=Submitted,3=Late
    SubmittedAt  DATETIME2 NULL,
    [StandardAuditColumns]
);
CREATE UNIQUE INDEX IX_AssignmentSubmissions_Pair ON AssignmentSubmissions(AssignmentId, StudentId) WHERE IsDeleted = 0;

CREATE TABLE LeaveRequests (
    Id               UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId         UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    RequestedByUserId UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    RequestType      TINYINT NOT NULL,             -- 1=StaffLeave,2=StudentLeave
    StudentId        UNIQUEIDENTIFIER NULL REFERENCES Students(Id),  -- populated only if RequestType=StudentLeave
    FromDate         DATE NOT NULL,
    ToDate           DATE NOT NULL,
    Reason           NVARCHAR(500) NOT NULL,
    Status           TINYINT NOT NULL DEFAULT (1), -- 1=Pending,2=Approved,3=Rejected
    ApprovedBy       UNIQUEIDENTIFIER NULL REFERENCES Users(Id),
    [StandardAuditColumns]
);
CREATE INDEX IX_LeaveRequests_School_Status ON LeaveRequests(SchoolId, Status);
```

### 4.9 Communication

```sql
CREATE TABLE Notifications (
    Id              UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId        UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    RecipientUserId UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    Title           NVARCHAR(200) NOT NULL,
    Body            NVARCHAR(1000) NOT NULL,
    Channel         TINYINT NOT NULL,              -- 1=InApp,2=Email,3=SMS(reserved),4=WhatsApp(reserved)
    IsRead          BIT NOT NULL DEFAULT (0),
    SentAt          DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME())
);
CREATE INDEX IX_Notifications_Recipient ON Notifications(SchoolId, RecipientUserId, IsRead);
```

### 4.10 Audit (immutable — no Standard Audit Columns; insert-only)

```sql
CREATE TABLE AuditLogs (
    Id               UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId         UNIQUEIDENTIFIER NULL REFERENCES Schools(Id),   -- NULL for platform-level actions
    UserId           UNIQUEIDENTIFIER NOT NULL REFERENCES Users(Id),
    RoleId           UNIQUEIDENTIFIER NULL REFERENCES Roles(Id),
    RoleNameSnapshot NVARCHAR(100) NOT NULL,       -- immutable text copy, survives Role rename (see Section 1.1)
    Action           NVARCHAR(100) NOT NULL,
    EntityName       NVARCHAR(100) NOT NULL,
    EntityId         UNIQUEIDENTIFIER NOT NULL,
    OldValue         NVARCHAR(MAX) NULL,
    NewValue         NVARCHAR(MAX) NULL,
    IPAddress        NVARCHAR(50) NOT NULL,
    UserAgent        NVARCHAR(500) NULL,
    CreatedAt        DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME())
);
CREATE INDEX IX_AuditLogs ON AuditLogs(SchoolId, CreatedAt DESC);     -- per Approved Decisions doc, Section 7
CREATE INDEX IX_AuditLogs_Entity ON AuditLogs(EntityName, EntityId); -- "show me this record's history" lookups
-- No UPDATE/DELETE permission is granted to the application's SQL login on this table at all (Section 7).
```

### 4.11 Storage Tracking (new — satisfies BRD FR-PLAT-12, not covered by Approved Decisions doc)

```sql
CREATE TABLE SchoolStorageUsage (
    Id            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId      UNIQUEIDENTIFIER NOT NULL UNIQUE REFERENCES Schools(Id),  -- 1 row per school, recomputed periodically
    UsedBytes     BIGINT NOT NULL DEFAULT (0),
    QuotaBytes    BIGINT NOT NULL,
    LastComputedAt DATETIME2 NOT NULL
);
```

Populated by a background job (HLD Section 8.4) that sums file sizes across `StudentDocuments`, `Assignments.AttachmentUrl`, `ReportCards.GeneratedFileUrl`, and `Receipts.FileUrl` per school — not computed on-demand per request, to keep the Platform Portal dashboard (FR-PLAT-12) fast.

---

## 5. Indexing Strategy — Consolidated

| Table | Index | Purpose |
|---|---|---|
| Schools | `UQ(Subdomain) WHERE IsDeleted=0` | Tenant resolution (HLD 6.2) — the single hottest lookup in the system |
| Users | `UQ(SchoolId, Email) WHERE IsDeleted=0` | Login lookup, per Approved Decisions doc |
| RefreshTokens | `UQ(TokenHash)`, `IX(UserId)` | Token validation on every refresh call |
| Students | `UQ(SchoolId, AdmissionNumber) WHERE IsDeleted=0`, `IX(SchoolId, SectionId)`, `IX(SchoolId, AcademicYearId)` | Admission uniqueness, class roster queries, promotion queries |
| Teachers | `UQ(SchoolId, EmployeeNumber) WHERE IsDeleted=0` | Per Approved Decisions doc |
| TeacherSubjectAssignments | `UQ(TeacherId, ClassRoomId, SubjectId)`, `IX(SchoolId, TeacherId)` | Prevent duplicate assignment; FR-TCH-03 scope checks |
| Attendance | `UQ(SchoolId, StudentId, AttendanceDate) WHERE IsDeleted=0`, `IX(SchoolId, SectionId, AttendanceDate)` | One record per student per day; class register view |
| Marks | `UQ(SchoolId, StudentId, ExamSubjectId) WHERE IsDeleted=0` | Per Approved Decisions doc, Section 7, refined to filtered-unique (one mark per student per exam subject) |
| AuditLogs | `IX(SchoolId, CreatedAt DESC)`, `IX(EntityName, EntityId)` | Per Approved Decisions doc + per-record history lookup |
| FeeInstallments | `IX(SchoolId, StudentId)`, `IX(SchoolId, Status, DueDate)` | Parent fee view; defaulter list report (FR-FEE-06) |
| FeePayments | `IX(SchoolId, FeeInstallmentId)`, `IX(SchoolId, PaidAt DESC)` | Payment history; collections report |
| ParentStudents | `UQ(ParentId, StudentId)`, `IX(SchoolId, StudentId)` | Prevent duplicate link; "who are this student's guardians" |
| Notifications | `IX(SchoolId, RecipientUserId, IsRead)` | Unread-count badge query — runs on every page load |

**Principle reaffirmed from the Approved Decisions doc, Section 7:** every tenant-scoped composite index leads with `SchoolId`, ensuring the query planner can always use the index to satisfy both the business filter and the mandatory tenant-isolation filter (HLD Section 6.3, Layer 4) in a single seek, not a scan.

---

## 6. Soft Delete Strategy (formalized)

1. **Mechanism:** `IsDeleted BIT`, `DeletedAt`, `DeletedBy` on every business table per Section 2.2. No business table in this schema permits a SQL `DELETE` statement from application code — the EF Core `SaveChanges` interceptor (LLD Section 7.3) rewrites a `Remove()` call on a soft-deletable entity into an `Update()` setting these three fields instead.
2. **Never-hard-delete list (per Approved Decisions doc, Section 3):** `Schools`, `Students`, `Teachers`, `Parents`, `ClassRooms`/`Sections`, `Subjects`, `Attendance`, `FeeInstallments`/`FeePayments`, `Exams`/`Marks`. This document extends the same rule to every other business table by default — the exception list (junction tables in Section 4) is the explicit, narrow carve-out, not the rule.
3. **Filtered unique indexes** (`WHERE IsDeleted = 0`): every uniqueness rule in this schema (`Subdomain`, `AdmissionNumber`, `EmployeeNumber`, `ReceiptNumber`, etc.) is implemented as a **filtered** index, not a plain `UNIQUE` constraint. This is the refinement noted in Section 1.1 — without the filter, soft-deleting a student would permanently lock that school out of ever reusing the admission number, which defeats the purpose of soft-delete-as-reversible-history.
4. **`RecordStatus` vs. `IsDeleted`:** for the reference-data tables that carry the generic lifecycle column (`Roles`, `ClassRooms`, `Subjects`, `Services`, `Teachers`), `RecordStatus` answers *"is this currently in active use"* (a business question — e.g., a teacher who left mid-year is `Inactive`, still fully visible in historical attendance/marks records) while `IsDeleted` answers *"should this row be hidden everywhere, full stop"* (a data-lifecycle question). These are deliberately independent: a row can be `RecordStatus = Inactive, IsDeleted = 0` (visible in history, not selectable for new assignments) — collapsing them into one flag would break exactly the historical-traceability requirement the BRD calls out (Section 7.6, FR-CLS-03).

---

## 7. Audit Strategy (formalized — full operational detail in 08-Audit-Logging-Design.md)

- **Storage (per Approved Decisions doc, Section 8):** same database (`SMS_PROD`), separate table (`AuditLogs`), separate logical service layer (the `AuditLoggingHandler` from LLD Section 6) for MVP.
- **Future evolution path (per Approved Decisions doc):** the `AuditLogs` table has zero foreign-key dependents from any other business table (nothing references `AuditLogs.Id`), which is what makes the documented future split — separate database, or a dedicated audit service — a pure data-migration exercise with no schema coupling to unwind.
- **Immutability enforcement:** beyond the absence of application-level update/delete code paths (LLD Section 3.9), the SQL login used by the API's connection string should be granted `INSERT`/`SELECT` only on `AuditLogs` — no `UPDATE`/`DELETE` grant at all. This makes immutability a database-permission guarantee, not just an application convention. (Action item for 09-Deployment-DevOps: include this in the SQL login provisioning script.)
- **Retention:** no automatic purge in MVP — audit data is retained indefinitely, consistent with NFR-13 (compliance readiness) and the small expected data volume at <100 schools. Revisit if storage cost becomes material; any future retention policy must default to *archive*, not *delete*, given FR-AUD-03.

---

## 8. Delete Behavior Rules — Mapped to Implementation

| Scenario (per Approved Decisions doc, Section 9) | How this schema enforces it |
|---|---|
| `ClassRoom` deletion blocked while active `Students` exist | Application-layer check (LLD `DeactivateClassRoomCommandHandler`) queries `Students WHERE SectionId IN (...) AND Status = Active AND IsDeleted = 0` before allowing `RecordStatus → Archived`; DB-level `FK ... ON DELETE NO ACTION` is the backstop if that check is ever bypassed |
| `Teacher` deletion blocked while `TeacherSubjectAssignments` exist | Same pattern — School Admin must reassign or the system blocks deactivation; teacher becomes `RecordStatus = Inactive` instead |
| `Exam` deletion blocked while `Marks` exist | `Marks` reference `ExamSubjects` which reference `Exams`; no cascade means a delete attempt fails at the DB level even if application logic is bypassed — exam should be archived (`RecordStatus`), never deleted |

---

## 9. Risks (Database-Level)

| Risk | Mitigation |
|---|---|
| Filtered unique index (`WHERE IsDeleted = 0`) silently omitted on a future new table by a developer following the Approved Decisions doc's simpler `UNIQUE(...)` example literally | Document this exact pattern (Section 6.3) in the team/AI-assistant coding conventions referenced by 07-API-Design and 09-Deployment-DevOps, plus a migration-review checklist item |
| `RecordStatus` and `IsDeleted` used inconsistently across tables by different contributors over time | Section 6.4's distinction is the single source of truth; reinforced by the EF Core `SoftDeletableEntity` base class (LLD Section 2.4) which exposes `MarkDeleted()` but never a raw `IsDeleted` setter |
| `Marks.SchoolId` denormalization (Section 4.6) drifts out of sync with `ExamSubjects → Exams → SchoolId` if a future migration changes exam ownership | `SchoolId` is set once at insert from the parent `Exam` and is never updated thereafter (exams don't change schools) — documented as an invariant, not runtime-enforced, acceptable given the scenario cannot occur through any exposed Command |

---

## 10. Open Items for 05-RBAC-Permissions

1. Seed data for the 9 system roles' default `RolePermissions` bundles (this document defines the table shape, not the seed values).
2. Whether `Permissions.Code` (computed column) is sufficient as the sole authorization-check key, or whether `Resource`/`Action` need independent querying for a future custom-role-builder UI's grouped permission picker.

---

## 11. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial Database Design drafted from LLD v1.0, reconciled against the Approved Database Architecture Decisions v1.0 |

# Classivo ERP Master Blueprint
## Permanent Architectural Handbook and Governance Guide

| Metadata | Details |
|---|---|
| **Document Type** | Master Architectural Blueprint & Governance Handbook |
| **System Name** | Classivo School Management System ERP |
| **Version** | 1.0 (Governance Foundation v1.0.0 Frozen) |
| **Status** | Approved & Binding |
| **Primary Reference** | Workspace Root / `ERP-Master-Blueprint.md` |
| **Enforcement Scope** | All future modules, releases, ADRs, and features |

---

## Governing Document Charter

This blueprint is the **primary architectural reference** for the entire lifetime of the Classivo School Management System ERP. Every future module, feature, Architecture Decision Record (ADR), implementation, tracker, and release **must strictly align with the principles, standards, and rules established in this document**.

### Conflict Resolution & Updates
* **Adherence:** No pull request or implementation that violates this blueprint shall be approved or merged. 
* **Correction:** If any future implementation or design is found to conflict with this blueprint, the implementation must be modified to align with the blueprint.
* **Formal Modification:** If the blueprint itself needs to evolve due to newly discovered constraints or domain realities, a new Architecture Decision Record (ADR) must be formally submitted, approved by the architecture owner, and the `ERP-Master-Blueprint.md` updated accordingly.

### Governance Foundation Integration
This blueprint forms the apex of the Classivo Governance Foundation (Frozen at v1.0.0). All AI agents and developers must interpret this document in conjunction with the **Project Constitution**, **AI Development Rulebook**, **AI Prompt Standards**, and **AI Sign-off & Repository Governance**.

---

## 1. Vision

Classivo is designed to be a highly performant, multi-tenant SaaS School Management System (SMS) ERP that enables independent schools to manage their academic, student, staff, examination, financial, and communication operations within a single, secure codebase.

### Project Goals
1. **Zero-Leakage Multi-Tenancy**: Complete data isolation between schools as a non-negotiable trust boundary.
2. **AI-Assisted Maintainability**: Scaffolding and code structure optimized for a solo developer utilizing AI coding agents through strict, predictable, and boilerplate-friendly architectural boundaries.
3. **Operational Lean Energy**: Near-zero hosting costs during validation (<100 schools) utilizing free-tier cloud resources, with a clean, decoupled path to enterprise-scale AWS architecture.
4. **PBAC Foundation**: Granular permission-based access control from day one, allowing roles to be dynamically defined and customized in the database without code modifications.

### Design Philosophy
Classivo adopts **Clean Architecture (Onion Architecture)** coupled with **CQRS via MediatR**, **Domain Events**, and the **Result Pattern**. This isolates the core business rules (Domain and Application layers) from frameworks, infrastructure, and database details.

### Multi-Tenancy Strategy
A **shared-database, shared-schema** model is used for cost efficiency. Tenant isolation is enforced through a defense-in-depth chain:
* Subdomain hostname resolution
* JWT token claims verification
* Claims-vs-subdomain match guards
* Entity Framework Core (EF Core) Global Query Filters (`WHERE SchoolId = @CurrentSchoolId`)
* Least-privilege database user access permissions

### Long-term Vision
Classivo will evolve from a lightweight web application to an enterprise-grade ERP platform, offering native mobile clients (Android/iOS), real-time notifications, unified reporting engines, custom role builders, and automated payment reconciliation.

---

## 2. ERP Evolution Roadmap

The evolution of Classivo spans six major development stages to balance early product validation with enterprise readiness:

```mermaid
flowchart TD
    MVP["1. MVP (Current/Stabilized)<br/>Validation on Free-tier Azure<br/>Manual Subscriptions<br/>Core Academics"]
    Beta["2. Internal Beta<br/>Selected Test School Onboarding<br/>Bug Hardening<br/>Azure Blob Migration"]
    Pilot["3. Pilot School Deployment<br/>First 5 Paying Schools<br/>Performance Profiling<br/>Financial Verification"]
    Prod["4. Production Release<br/>Scaling to 50+ Schools<br/>AWS Fargate/RDS Migration<br/>Payment Gateway Integration"]
    SaaS["5. Multi-Tenant SaaS<br/>Auto-Billing<br/>Self-Service Custom Roles<br/>Redis Cache & Events"]
    Enterprise["6. Enterprise Edition<br/>Dedicated Database Tiers<br/>SignalR Notifications<br/>BI Reporting Engine"]

    MVP --> Beta --> Pilot --> Prod --> SaaS --> Enterprise
```

### Phase Details

#### Stage 1: MVP (Completed/Stabilized)
* **Goal**: Validate core CRUD, tenant isolation, and RBAC engine.
* **Hosting**: Azure Free-Tier (App Service, Azure SQL Database free offer, Ephemeral disk).
* **Database**: Shared DB, manual schema migration, manual subscription flags.
* **Features**: Academics hierarchy, Authentication, Authorization, Student admission, Navigation.

#### Stage 2: Internal Beta
* **Goal**: Internal sandbox testing, mock admissions, and data load tests.
* **Hosting**: Ephemeral disk replaced with Azure Blob Storage (cost: ~₹400/month).
* **Database**: Automated database seed testing, backup checks.
* **Features**: Refinement of navigation cache, edge-case validation testing.

#### Stage 3: Pilot School Deployment
* **Goal**: Live validation with 1–5 friendly, paying schools.
* **Hosting**: Azure Basic B1 App Service to prevent CPU throttling.
* **Database**: Azure SQL upgraded to S0 tier (250 GB limit).
* **Features**: Cash/UPI manual fee recording, attendance registers, basic report cards.

#### Stage 4: Production Release
* **Goal**: Commercialization and marketing.
* **Hosting**: Complete migration to AWS (ECS Fargate, RDS Multi-AZ, S3, SES, Route 53 wildcard subdomains).
* **Database**: Dedicated read-replica configuration for reports.
* **Features**: Live payment gateway integration (Razorpay/Stripe), SMS notifications, document upload validation.

#### Stage 5: Multi-Tenant SaaS
* **Goal**: Self-service scaling.
* **Hosting**: AWS Fargate Auto-scaling, Redis distributed caching.
* **Database**: Automated tenant provisioning scripts, partitioned audit logs.
* **Features**: Subscription automated billing, custom role builder UI, bulk data imports.

#### Stage 6: Enterprise Edition
* **Goal**: Large-scale contracts (schools with >5,000 students or strict security policies).
* **Hosting**: Hybrid deployment support (Docker/Kubernetes).
* **Database**: Database-per-tenant isolation mapping for high-paying enterprise tiers.
* **Features**: Real-time push notifications (SignalR), OpenTelemetry observability, Custom Reporting Engine.

---

## 3. Current Project Status

The foundation and core academic hierarchies are fully implemented, tested, and audited:

### Foundation (v1.0)
* **Authentication**: Password hashing (BCrypt), JWT access and refresh token rotation, `CurrentUserService` claims extractor, conditional MFA hooks.
* **Authorization**: Permission-Based Access Control (PBAC) using a dynamic MediatR `AuthorizationBehavior` interceptor.
* **Navigation Management**: Dynamic database-driven menu structure using `NavigationMenus`, automatically filtered by user permissions and cached in-memory with a 5-minute TTL.

### Business Foundation (v1.1)
* **Shared Query Infrastructure**: Standardized pagination, filtering, and sorting via `PagedRequest`, `PagedResponse<T>`, and `ToPagedListAsync()`.
* **Business Modules**:
  * `Academic Year`: Top-level academic context (`AcademicYears`).
  * `Class Room`: Logical grade groupings (`ClassRooms`).
  * `Section`: Subdivisions of classes (`Sections`).
  * `Student`: Permanent profiles (`Students`).
  * `Student Enrollment`: Canonical academic history ledgers (`StudentEnrollments`).

### Technical Metrics & Health
* **Build Status**: Clean build with zero warnings on `src/` projects.
* **Unit & Integration Tests**: 167 total tests passing, covering authorization interceptors, dynamic navigation, and soft-delete filters.
* **Git Hygiene**: Feature branches merged sequentially with no overlapping module deployments.

---

## 4. ERP Module Roadmap

The comprehensive blueprint for all business modules is divided by context and tracked by implementation status:

| Module Context | Module Name | Status | Dependencies | Priority | Phase | Future Enhancements |
|---|---|---|---|---|---|---|
| **Foundation** | Auth & Authz | **Implemented** | None | Critical | v1.0 | OAuth2, Active Directory SSO |
| | Navigation | **Implemented** | Auth & Authz | High | v1.0 | Custom menu icons per school |
| | Audit Logging | **Planned** | Auth & Authz | High | Staging | Extraction to separate microservice |
| | Notifications | **Planned** | Auth | Medium | v1.3 | SMS/WhatsApp integrations |
| | File Storage | **Planned** | Auth | High | v1.2 | S3 pre-signed upload URLs |
| **Academic** | Academic Year | **Implemented** | Foundation | High | v1.1 | Academic calendar events |
| | Class & Section | **Implemented** | Academic Year | High | v1.1 | Room assignment metadata |
| | Subjects | **Planned** | Class & Section | High | v1.2 | Elective student mapping |
| | Timetable | **Planned** | Subjects, Teachers | Medium | v1.4 | Automated conflict solver |
| | Lesson Planning | **Future** | Subjects | Low | v1.8 | AI lesson generator hooks |
| **Student** | Students | **Implemented** | Section | High | v1.1 | Custom student ID card PDF |
| | Parents | **Planned** | Students | High | v1.2 | Multi-student sibling portal |
| | Admissions | **Planned** | Students | Medium | v1.3 | Online self-service registration |
| | Promotion | **Implemented** | Students, Years | High | v1.1 | Multi-class bulk demotion |
| | Attendance | **Planned** | Students | High | v1.3 | Biometric/RFID stream sync |
| | Behaviour | **Future** | Students | Low | v1.7 | Parent disciplinary alerts |
| **Staff** | Teachers | **Planned** | Foundation | High | v1.2 | Teacher-subject workload caps |
| | Payroll | **Future** | Teachers | Low | v1.8 | Indian Tax/EPF compliance |
| | Leave Management| **Planned** | Teachers | Medium | v1.4 | Proxy teacher suggester |
| **Examination**| Exam Schedules | **Planned** | Subjects | High | v1.4 | Invigilator allocations |
| | Marks Entry | **Planned** | Exams, Students| High | v1.4 | CSV marks importer |
| | Report Cards | **Planned** | Marks, Attendance| High | v1.4 | Digital signature sealing |
| **Fees** | Fee Structures | **Planned** | Class Rooms | High | v1.5 | Discount/Scholarship structures |
| | Fee Collection | **Planned** | Fee Structures | High | v1.5 | Razorpay UPI dynamic Webhooks |
| **Reports** | Reports Engine | **Planned** | All Modules | High | v1.6 | Custom report builder |

* **Status Definitions**: 
  * `Implemented`: Code written, tested, and merged.
  * `In Progress`: Active development.
  * `Planned`: Standard design finalized, queued.
  * `Future`: Out of MVP, scoped for v1.7+.
  * `Optional`: Enabled only via premium subscription service keys.

---

## 5. Module Dependency Diagram

The implementation sequence requires strict adherence to downstream boundaries. Modules at the top must be stabilized and tested before downstream modules are started:

```mermaid
flowchart TD
    %% Base Infrastructure
    Identity["Identity & Auth (v1.0)"]
    Nav["Navigation Engine (v1.0)"]

    %% Academic Hierarchy
    Acy["Academic Year (v1.1)"]
    Clr["Class & Section (v1.1)"]

    %% Core Entities
    Staff["Staff & Teachers (v1.2)"]
    Stu["Students & Parents (v1.2)"]

    %% Operations
    Att["Attendance (v1.3)"]
    Exam["Examination & Marks (v1.4)"]
    Fees["Fees & Collection (v1.5)"]

    %% Analytics & Communication
    Comms["Communication & Notify (v1.6)"]
    Rpts["Reports & Exports (v1.6)"]
    Audit["Audit & Analytics (v2.0)"]

    %% Connections
    Identity --> Nav
    Nav --> Acy
    Acy --> Clr
    Clr --> Staff
    Clr --> Stu
    Stu & Staff --> Att
    Stu & Staff --> Exam
    Stu --> Fees
    Att & Exam & Fees --> Comms
    Att & Exam & Fees --> Rpts
    Comms & Rpts --> Audit
```

### Dependency Explanations
1. **Identity & Auth** are the root; all API endpoints and navigation checks depend on resolved user identities and permissions.
2. **Academic Year & Class Structure** provide the logical containers. A Teacher or Student cannot exist in a vacuum; they must be enrolled/assigned to a Class and Section under a specific Academic Year.
3. **Attendance** and **Exams** depend on Students and Teachers. You cannot mark attendance without student lists; you cannot enter marks without teachers and subjects.
4. **Fees** depend on Student class assignments; fee structures map to classes, and installments map to individual student accounts.
5. **Reports & Communication** serve as aggregation layers, reading across attendance, exams, and fees to notify parents or export data.

---

## 6. Release Roadmap

Milestones are planned to deliver incremental business value while protecting architecture boundaries:

```
v1.0 Foundation
   ├── JWT Auth & Conditional MFA
   ├── Permission Behavior Guard
   └── Dynamic Navigation System
v1.1 Business Foundation
   ├── Shared Query Pagination & Sorting
   ├── Academic Year & Section Hierarchies
   └── Student Registry (Base)
v1.2 People Core
   ├── Teacher Registry & Assignments
   ├── Parent Profiles & Sibling Linkages
   └── File Storage Adapter (Azure Blob)
v1.3 Operational Core
   ├── Student/Staff Attendance Registers
   └── Notification Engine (Email Only)
v1.4 Academic Evaluation
   ├── Exam Schedules & Subjects
   └── Marks Entry, Corrections & Report Cards
v1.5 Financial Management
   ├── Fee Structures & Installments
   └── Cash/UPI Collection & Receipts
v1.6 Core ERP Release
   ├── Report Exports (PDF/Excel)
   └── Platform/School Audit Visibility
v2.0 Production Ready ERP
   ├── AWS Migration (Fargate, RDS, SES)
   └── Razorpay Integration
```

---

## 7. Development Workflow

The single-module implementation cycle is **mandatory**. Under no circumstances should multiple business modules be developed concurrently.

```mermaid
flowchart TD
    Start["1. Planning<br/>Feature Doc + Tracker.md"] --> Arch1["2. Architecture Review<br/>Review schema & endpoints"]
    Arch1 --> Imp["3. Implementation<br/>Domain, App, Persistence, API"]
    Imp --> Test["4. Testing<br/>Unit, Validation, Integration"]
    Test --> Doc["5. Documentation<br/>Update ADRs, features, changelogs"]
    Doc --> Walk["6. Walkthrough<br/>Show implementation to owner"]
    Walk --> Arch2["7. Architecture Review<br/>Assert compliance & metrics"]
    Arch2 --> Sign["8. Formal Sign-Off<br/>Complete tracker to 100%"]
    Sign --> Merge["9. Merge<br/>PR to develop/staging"]
```

### Phase Guidelines

1. **Planning**: Create a Feature Document and a dedicated `<Module>-Tracker.md` containing the Definition of Done in the module's folder under `docs/Features/Business/<ModuleName>/`.
2. **Architecture Review (Pre-Dev)**: Align on the DB schema, composite indexes, API paths, and permission strings.
3. **Implementation**: Build layers in order: Domain Entities -> Persistence Configuration -> MediatR Commands/Queries -> Validators -> Controllers.
4. **Testing**: Write unit tests for handlers, validation tests for rules, and integration tests for cross-tenant boundary verification.
5. **Documentation**: Document any technical pivots as ADRs in `docs/Architecture/ADRs/`. Update the `Architecture-Index.md` and `Technical-Debt-Register.md`.
6. **Walkthrough**: Demonstrate the functioning API, database state, and test suites.
7. **Architecture Review (Post-Dev)**: Verify that no business logic exists in controllers and that all dependencies respect Clean Architecture rules.
8. **Formal Sign-off**: Verify that the `<Module>-Tracker.md` is marked 100% complete and signed off by the lead developer.
9. **Merge**: Submit a Pull Request to merge the feature branch (`feature/<module-name>`) into `develop`/`staging`.

---

## 8. Module Standards

Every business module must conform to these architectural standards:

```
[API Layer]
   │ (Thin Controllers: Map HTTP Requests to MediatR Commands/Queries)
   ▼
[Application Layer]
   │ (Pipeline Interceptors: Tenant Verification -> Permission Guard -> FluentValidation)
   ▼
[Domain Layer]
   │ (Rich Entities: Encapsulate business invariants and raise Domain Events)
   ▼
[Persistence Layer]
   │ (EF Core configurations with Global Query Filters: IsDeleted = 0, SchoolId = Current)
```

### Entity Design
* All business entities must inherit from `TenantEntity` (which inherits from `SoftDeletableEntity` and `BaseEntity`).
* Platform-level entities (e.g., `School`, `Subscription`) must inherit from `SoftDeletableEntity` or `BaseEntity` but must **never** contain a `SchoolId`.
* Entities must not expose public property setters for mutable fields. Property mutations must be handled by named domain methods (e.g., `studentEnrollment.Promote(newEnrollmentId)`) that enforce business invariants.

### CQRS Conventions
* Every command and query must be an immutable `record` type.
* Handlers must return `Result` or `Result<T>` instead of throwing exceptions for expected business logic failures.
* Query Handlers must be read-only and use `.AsNoTracking()` to prevent EF Core change-tracking overhead.

### Validation
* Input validation must be implemented via **FluentValidation** and placed in the same folder as the command/query record.
* Custom database validation (e.g., duplicate email check) must run asynchronously within the validator or handler.

### Authorization
* All Command and Query records must be decorated with `[RequiresPermission(PermissionCodes.[Resource].[Action])]`.
* Controllers must **never** perform role-based checks.

### API Standards
* Plural, lower-case resource routing: `api/v1/students`.
* Thin controllers that only call `_mediator.Send()` and map `Result.IsFailure` to the appropriate HTTP status code.

---

## 9. Cross-Cutting Concerns

Cross-cutting capabilities are implemented as global pipeline interceptors or decoupled infrastructure adapters:

```mermaid
flowchart TD
    Request["Incoming Http Request"]
    MW1["TenantResolutionMiddleware<br/>(Extracts subdomain -> resolves SchoolId)"]
    MW2["JwtAuthenticationMiddleware<br/>(Validates token signature & expiry)"]
    MW3["AuditContextMiddleware<br/>(Populates ICurrentUserService context)"]
    Pipe1["TenantAuthorizationBehavior<br/>(Asserts Host SchoolId matches JWT claim)"]
    Pipe2["PermissionAuthorizationBehavior<br/>(Asserts role has Resource.Action permission)"]
    Pipe3["ValidationBehavior<br/>(Runs FluentValidation rules)"]
    Pipe4["TransactionBehavior<br/>(Wraps commands in DB transaction)"]
    Handler["MediatR Handler executes"]

    Request --> MW1 --> MW2 --> MW3 --> Pipe1 --> Pipe2 --> Pipe3 --> Pipe4 --> Handler
```

### Technical Implementation

#### 1. Authentication
* Managed by `JwtAuthenticationMiddleware`. Extracts the JWT bearer token, validates the signature, and populates the `ClaimsPrincipal`. Tokens are short-lived (~15 min) with rotation-capable refresh tokens stored in `httpOnly` secure cookies.

#### 2. Authorization
* Managed by `PermissionAuthorizationBehavior`. Intercepts all requests, reads the `RequiresPermission` attribute, and verifies the permission string against the caller's permission cache (60-second TTL, backed by SQL database lookups).

#### 3. Auditing
* Implemented via a post-commit MediatR `DomainEventDispatchBehavior` and a centralized `AuditLoggingHandler`. Standard audits capture `IpAddress`, `UserAgent`, `UserId`, `RoleId`, `RoleNameSnapshot`, `OldValueJson`, and `NewValueJson` in an insert-only `AuditLogs` table.

#### 4. Validation
* Managed by `ValidationBehavior`. Executes all registered `IValidator<T>` rules. If validation fails, it stops execution and returns a `Result.Failure(ErrorType.Validation)` mapping to a `400 Bad Request`.

#### 5. Notifications
* Abstracted behind the `INotificationProvider` interface. The MVP implementation uses `EmailNotificationProvider` (SMTP via SendGrid). Adding SMS or WhatsApp notifications is achieved by registering new implementations under the interface without altering application logic.

#### 6. File Storage
* Abstracted behind the `IFileStorageService` interface. ephemerally hosted locally in local development/MVP, swapping to `AzureBlobFileStorageService` or `AmazonS3FileStorageService` in production via DI config shifts.

#### 7. Search
* Standard search is performed via `AsNoTracking()` LINQ queries filtering against indexes. Fuzzy searches are restricted to `(SchoolId, AdmissionNumber)` or `(SchoolId, LastName)` composite indexes to ensure performance.

#### 8. Background Jobs
* Managed using ASP.NET Core Hosted Services (`IHostedService`). MVP uses in-process queue polling; enterprise scale migrates these to Hangfire or AWS SQS.

#### 9. Caching
* Dynamic configurations (navigation menus) use an in-memory cache (`IMemoryCache`) with a 5-minute TTL. Permissions are cached with a 60-second TTL. Production scaling swaps this to a distributed Redis cache.

#### 10. Logging
* Structured logging via **Serilog**. Enriches logs with `CorrelationId`, `SchoolId`, and `UserId`. Output is directed to the Console in local development and Application Insights/CloudWatch in production.

#### 11. Exception Handling
* Handled globally by `GlobalExceptionHandlerMiddleware`. Captures unhandled runtime errors, logs them with a unique `CorrelationId`, and returns a standardized `500 Internal Server Error` envelope without leaking internal stack traces.

#### 12. Localization
* Standardized to English UI in the MVP. Localized string resources (`IStringLocalizer<T>`) will be introduced in the Application layer when regional support is requested.

#### 13. Configuration
* Managed via ASP.NET Core options pattern (`IOptions<TOptions>`), binding environment variables and `appsettings.json` keys to typed configuration classes at startup.

#### 14. Multi-Tenancy
* Resolved by `TenantResolutionMiddleware` matching the request hostname. Verified in the MediatR pipeline by matching resolved host details against the JWT token's `SchoolId` claim.

---

## 10. Entity Lifecycle Standards

Every business entity in the Classivo system follows a strict lifecycle managed by rich domain events and query filters:

```
[Entity Created] ──> Raises [EntityCreatedEvent] ──> AuditLog Inserted
       │
       ▼
[Entity Mutated] ──> Checks RowVersion ──> Raises [EntityUpdatedEvent] ──> AuditLog Inserted
       │
       ▼
[Soft Deleted]  ──> IsDeleted = 1 ──> Raises [EntityDeletedEvent] ──> Hidden from standard queries
       │
       ▼
[Entity Restored] ─> IsDeleted = 0 ──> Raises [EntityRestoredEvent] ──> Restored to standard queries
```

### Standards & Expectations

#### 1. Creation
* **Rules**: Entities are instantiated via parameterized constructor functions that validate initial values (e.g., Date of Birth must represent an age >= 3 years). Constructors automatically assign a `Id = NEWSEQUENTIALID()`, `IsDeleted = false`, and raise an `EntityCreatedEvent`.
* **Action**: Handlers call `IRepository<T>.AddAsync(entity)` to register the tracking state.

#### 2. Updates
* **Rules**: Field updates must go through explicit domain methods (e.g., `studentEnrollment.Promote(newEnrollmentId)`). General properties are not exposed with public setters. Every mutation checks internal business rules and raises an `EntityUpdatedEvent`.
* **Action**: EF Core change-tracking captures mutations during `SaveChangesAsync()`.

#### 3. Soft Delete
* **Rules**: No business records are removed from the database via SQL `DELETE` operations. Soft deletion is triggered by calling `entity.MarkDeleted(userId)`. This sets `IsDeleted = true`, `DeletedAt = DateTime.UtcNow`, and `DeletedBy = userId`, raising an `EntityDeletedEvent`.
* **Action**: Hidden from all standard queries automatically via the global query filter: `.HasQueryFilter(e => !e.IsDeleted)`.

#### 4. Restore
* **Rules**: If a soft-deleted entity needs to be restored, the domain method `entity.Restore()` is called. This resets `IsDeleted = false`, `DeletedAt = null`, and `DeletedBy = null`, raising an `EntityRestoredEvent`.
* **Action**: The entity immediately becomes active and searchable in standard query layers.

#### 5. Audit Tracking
* **Rules**: Every lifecycle transition (Created, Updated, Soft Deleted, Restored) must raise a corresponding domain event inheriting from `IDomainEvent`.
* **Action**: Centralized `AuditLoggingHandler` intercepts these events post-commit and writes the old/new values to the `AuditLogs` table.

#### 6. Concurrency
* **Rules**: Optimistic concurrency control is mandatory for all auditable entities.
* **Action**: Handlers must check the entity's `RowVersion` byte array. If a conflict occurs (concurrency mismatch), EF Core throws a `DbUpdateConcurrencyException`, which is caught and returned to the client as a `409 Conflict` error.

---

## 11. Performance Guidelines

These performance boundaries are enforced in code review:

### Mandatory Read-Only Optimization
Every Query Handler returning data without mutating state must explicitly chain `.AsNoTracking()` to the query. This disables EF Core tracking memory allocation:
```csharp
var enrollments = await _db.StudentEnrollments
    .AsNoTracking()
    .Where(e => e.SectionId == request.SectionId && e.EnrollmentStatus == EnrollmentStatus.Active)
    .ToListAsync(ct);
```

### Avoid Eager Loading Abuse
* Do **not** use `.Include()` unless the related entity is required for business validation logic in the handler.
* For lists and drop-downs, project queries directly to DTOs via `.Select()` to avoid reading unnecessary database columns:
```csharp
var studentList = await _db.StudentEnrollments
    .Where(e => e.SectionId == sectionId && e.EnrollmentStatus == EnrollmentStatus.Active)
    .Select(e => new StudentDto { Id = e.Student.Id, Name = e.Student.FirstName + " " + e.Student.LastName })
    .ToListAsync(ct);
```

### Pagination Requirements
Collections must never return unbounded lists. All query list endpoints must inherit from `PagedRequest` and return a wrapped `PagedResponse<T>` using `ToPagedListAsync()`:
```csharp
public record GetStudentsQuery(int Page, int PageSize) : PagedRequest, IQuery<PagedResponse<StudentDto>>;
```

### Composite Index Strategy
Every index on a tenant-scoped table must lead with the `SchoolId` column. This aligns index seeks with the EF Core Global Query Filter:
```sql
CREATE UNIQUE INDEX IX_Students_Admission ON Students(SchoolId, AdmissionNumber) WHERE IsDeleted = 0;
```

---

## 12. Security Guidelines

### Permission-First Architecture
All routes and endpoints must be authorized via permission strings (`Resource.Action`), never by checking raw role names (e.g., `[Authorize(Roles = "Admin")]` is forbidden).

### API Authorization Check
The MediatR `PermissionAuthorizationBehavior` intercepts all incoming commands and queries. Endpoints verify permissions server-side:
```csharp
[RequiresPermission(PermissionCodes.Student.Create)]
public record CreateStudentCommand(...) : ICommand<Guid>;
```

### Tenant & School Isolation
Isolation is enforced via a multi-layered verification chain:
1. Hostname domain extraction identifies the target tenant.
2. The resolved `SchoolId` must match the `SchoolId` claim embedded in the caller's JWT.
3. The EF Core `HasQueryFilter` applies tenant isolation at the SQL query level:
```csharp
builder.Entity<Student>().HasQueryFilter(s => s.SchoolId == _currentUserService.SchoolId);
```
4. Access to tenant data by Platform users (elevated access) must use `IPlatformQueryService` and generate a `Platform.PlatformAccessedSchoolData` audit entry.

### Input Validation & Sanitization
* All request payloads must pass through FluentValidation before execution.
* String fields representing rich text must be sanitized against XSS injections before database persistence.
* SQL parameters must be bound using parameterized EF Core LINQ queries; raw SQL concatenations are strictly forbidden.

---

## 13. Database Growth Strategy

To ensure database query performance remains consistent as schools scale, the database must evolve according to these rules:

### Naming Standards
* Tables are plural PascalCase: `Students`, `Teachers`.
* Primary keys are always `Id`.
* Foreign keys are named `<ReferencedEntitySingular>Id`.

### Index Optimization
* Non-clustered indexes must be defined for all foreign keys.
* Uniqueness indexes must include the `WHERE IsDeleted = 0` filter so that deleted codes (e.g. Admission Numbers, Subdomains) can be reused:
```sql
CREATE UNIQUE INDEX IX_Users_School_Email ON Users(SchoolId, Email) WHERE IsDeleted = 0;
```

### Migrations
* Migrations must be run sequentially in isolation.
* Schema changes that drop columns, tables, or index structures are considered **breaking** and require a manual migration review and approval before execution on staging/production.

### Audit Columns & Partitioning
* Every table must include the standard audit columns: `CreatedAt`, `CreatedBy`, `UpdatedAt`, `UpdatedBy`, `DeletedAt`, `DeletedBy`, `IsDeleted`, and `RowVersion`.
* When the `AuditLogs` table exceeds 10 million rows, a monthly partition function must be configured on the `CreatedAt` column.

---

## 14. Architecture Growth Strategy

To integrate new features without violating the clean architecture structure:

```
                  ┌──────────────────────────────┐
                  │          API Layer           │
                  └──────────────┬───────────────┘
                                 │
                                 ▼ (Dispatches MediatR Request)
                  ┌──────────────────────────────┐
                  │      Application Layer       │
                  │  (Commands/Queries/Handlers) │
                  └──────────────┬───────────────┘
                                 │
                                 ▼ (Queries DbContext or Domain)
           ┌─────────────────────┴─────────────────────┐
           ▼                                           ▼
┌─────────────────────┐                     ┌─────────────────────┐
│    Domain Layer     │                     │  Persistence Layer  │
│ (Entities/Invariants│                     │ (EF Configurations) │
└─────────────────────┘                     └─────────────────────┘
```

### Rules for Clean Integration
1. **API Independence**: The API layer contains only controllers that dispatch MediatR requests. No business rules, database queries, or logging formatting may exist in controllers.
2. **Domain Isolation**: The Domain layer must have zero dependencies on persistence frameworks, SQL libraries, or external infrastructure APIs.
3. **No Cross-Module Database Joins**: Handlers in one module must not join database tables belonging to another module. For example, a query in the `Fees` module that needs student information must query the `Students` module's Application-layer interface (`IStudentQueryService`) rather than executing a direct EF Core `.Include(s => s.Student)` join.
4. **Domain Event Propagation**: Cross-module side effects (e.g., student promotion triggering fee installment updates) must be handled asynchronously via domain events, preserving logical module boundaries.

---

## 15. Coding Standards

Uniform naming conventions are enforced via compile-time rules and code reviews:

| Element | Naming Convention | Example |
|---|---|---|
| **Entities** | Singular PascalCase | `Student`, `ClassRoom` |
| **Commands** | `[Verb][EntityName]Command` | `CreateStudentCommand` |
| **Queries** | `Get[EntityName][Condition]Query` | `GetStudentByIdQuery` |
| **Handlers** | `[Command/QueryName]Handler` | `CreateStudentCommandHandler` |
| **Validators**| `[CommandName]Validator` | `CreateStudentCommandValidator` |
| **Controllers**| `[ModuleName]Controller` (Plural) | `StudentsController` |
| **DTOs** | `[EntityName][Context]Dto` | `StudentDetailsDto` |
| **Migrations**| `<YYYYMMDD>_<DescriptiveName>` | `20260628_AddStudentModule` |

### Folder Structure
Each module in the Application layer must be grouped inside its own feature folder:
```
src/Classivo.Application/Features/Students/
   ├── Commands/
   │     └── CreateStudent/
   │           ├── CreateStudentCommand.cs
   │           ├── CreateStudentCommandHandler.cs
   │           └── CreateStudentCommandValidator.cs
   ├── Queries/
   │     └── GetStudentById/
   │           ├── GetStudentByIdQuery.cs
   │           └── GetStudentByIdQueryHandler.cs
   └── DTOs/
         ├── StudentDetailsDto.cs
         └── StudentListDto.cs
```

---

## 16. Git Strategy

Classivo uses a structured branching model to isolate development and guarantee environment stability:

```
main        [Production] ─────────────────────────── (Tag: v1.1.0)
                 ▲
                 │ (Manual Release Promotion)
staging     [Staging]    ─────────────────────────── (Auto Deploy Staging)
                 ▲
                 │ (Approved PR Merge)
develop     [Develop]    ────────┬────────┬───────── (Auto Deploy Dev)
                                 │        │
                                 ▼        ▼
                      feature/student   feature/teacher
```

### Git Policies
* **Branch Hierarchy**:
  * `main`: Represents the active production release. Only merged from `staging` via a release promotion pipeline.
  * `staging`: Pre-production testing environment.
  * `develop`: Integration branch for new features.
  * `feature/[module-name]`: Isolated module development branch.
  * `hotfix/[issue-name]`: Direct emergency fixes targeting `main`, merged back to `develop` post-release.
* **Merge Policy**: All merges into `develop` and `staging` must be performed via Pull Requests. Direct pushes to environment branches are blocked.
* **Tagging**: Releases on the `main` branch are tagged using semantic versioning (`v[Major].[Minor].[Patch]`, e.g., `v1.1.0`).

---

## 17. Documentation & Decision-Making Rules

To prevent documentation decay, the creation of artifacts is governed by a strict decision matrix:

```mermaid
flowchart TD
    Req["Change/Feature Request"]
    IsCore{"Is it a new business module?"}
    IsArch{"Does it alter architectural boundaries?"}
    IsDebt{"Does it defer optimization/standards?"}
    IsRelease{"Is it a deployment release?"}

    Req --> IsCore
    Req --> IsArch
    Req --> IsDebt
    Req --> IsRelease

    IsCore -- Yes --> Doc1["1. Create Feature Doc<br/>2. Create Tracker.md"]
    IsArch -- Yes --> Doc2["1. Create ADR<br/>2. Update Architecture Index"]
    IsDebt -- Yes --> Doc3["1. Register in Tech Debt Registry"]
    IsRelease -- Yes --> Doc4["1. Write Release Notes"]
```

### Documentation Standards

1. **Feature Document**: Created in `docs/Features/Business/[ModuleName]/[ModuleName].md` when a new module is planned. Outlines features, DTO scopes, and business rules.
2. **ADR (Architecture Decision Record)**: Created in `docs/Architecture/ADRs/ADR-[MOD]-[Num]-[Name].md` for any decision that introduces a new dependency, updates authentication/authorization behavior, or deviates from base standards.
3. **Feature Tracker**: Created as `[ModuleName]-Tracker.md` to track the Definition of Done. Must reach 100% before sign-off.
4. **Technical Debt Entry**: Added to `/docs/Foundation/Technical-Debt-Register.md` when an optimization (e.g., configurable JWT lifetimes) is deferred.
5. **Release Notes**: Created under `docs/Release Notes/Release-Notes-v[Version].md` for each milestone release.
6. **Architecture Index**: Serves as the manifest mapping active modules to code entry points. Must be updated when a new module is introduced.

---

## 18. Testing Strategy

### Unit Tests
* **Target**: 100% of Command and Query Handlers must be unit tested.
* **Focus**: Verification of business mapping, Result patterns, and validation errors.
* **Framework**: xUnit and NSubstitute (or Moq) for mocking the database context.

### Validation Tests
* **Target**: Verification of FluentValidation rules.
* **Action**: Written alongside unit tests using FluentValidation's `TestValidate()` helper to assert error messages on invalid fields.

### Integration Tests
* **Target**: Cross-tenant data boundary validation.
* **Action**: WebApplicationFactory-based tests verify that requests made with a Tenant A JWT token targeting Tenant B resources (via hostname subdomains) return a `403 Forbidden` response.

### Architecture Tests
* **Target**: Compile-time check of Clean Architecture rules.
* **Action**: Written using **ArchUnitNET** to assert that Controllers contain no business logic and all commands have authorization attributes.

### E2E / Regression Tests
* **Target**: Multi-step user workflows (e.g., student admission -> fee installment generation -> payment -> receipt).
* **Action**: Run post-deployment on Staging before swapping slots to Production.

---

## 19. Technical Debt Strategy

Technical debt is tracked and prioritized to prevent architectural erosion:

### Recording
* Deferrals must be registered in `/docs/Foundation/Technical-Debt-Register.md` using the following format:
```markdown
| Item | Description | Reason for Deferral | Recommended Milestone | Priority |
```

### Prioritization
* **High Priority**: Issues affecting security, multi-tenancy, or data integrity. Must be resolved in the next sprint.
* **Medium Priority**: Non-blocking performance optimizations or code duplication. Must be resolved before the production release milestone (v2.0).
* **Low Priority**: Observability enhancements, localization, or non-critical integrations.

### Review & Resolution
* The Technical Debt Register is reviewed at the start of each release planning cycle. High and Medium items are allocated sprint capacity alongside business features to prevent debt accumulation.

---

## 20. Versioning Policy

### Semantic Versioning
Classivo uses Semantic Versioning (`MAJOR.MINOR.PATCH`):
* **MAJOR (vX.0.0)**: Major architectural changes (e.g., transitioning from a modular monolith to distributed microservices, or database-per-tenant isolation mapping).
* **MINOR (v1.X.0)**: Delivery of a new business module (e.g., v1.2.0 for Teacher/Parent modules).
* **PATCH (v1.1.X)**: Bug fixes, security patches, or minor performance optimizations.

### Release Pacing & Cadence
* **Minor Releases**: Delivered at the end of each module's complete implementation cycle (estimated every 3–4 weeks).
* **Patch Releases**: Deployed as needed to staging/production once CI/CD verification passes.

### Milestones & Naming
* Tags must match the version exactly: `v1.1.0`.
* Release branches must follow: `release/v[Version]`, e.g., `release/v1.2.0`.

---

## 21. Project Health Metrics

Every release candidate must meet these quality metrics before merge or deployment:

| Metric Category | Target Metric | Verification Method |
|---|---|---|
| **Build Status** | Zero compilation warnings / errors | `dotnet build --warnaserror` |
| **Regressions** | 100% passing tests (zero test failures) | CI Test Runner execution |
| **ADR Coverage** | New ADR created for every database schema change | Pull Request architecture check |
| **Test Coverage** | > 80% coverage on new handlers | Coverlet code coverage analysis |
| **Repository Hygiene**| Zero unused files or merge conflicts | Git branch analyzer gate |
| **Migration Integrity**| Single migration per module | EF Core migrations migration script audit |
| **Security Score** | Zero high/critical vulnerabilities | Dependabot / OWASP dependency scan |

---

## 22. "What Not To Do" (Anti-Patterns)

The following architectural anti-patterns are **strictly forbidden** in Classivo:

1. **Business Logic in Controllers**: Controllers must not query the database, perform input validation, evaluate business rules, or format exception strings. They must remain thin entry points.
2. **Repository Patterns Over DbContext**: Do not implement repository interfaces that abstract away EF Core's LINQ capabilities (e.g., custom repository classes containing raw SQL queries). Use the minimal `IRepository<T>` for CRUD, and query `DbContext` directly for projections.
3. **Hardcoded Permission Strings**: Do not hardcode permission strings inside handlers. All permissions must reside in `SystemPermissions.cs` / `PermissionCodes` and map directly to seeded database records.
4. **Cross-Module Coupling**: Handlers in one module must not directly reference or query entity classes belonging to another module. Use Application interfaces (`IQueryService`) or Domain Events.
5. **Bypassing MediatR**: API endpoints must not invoke handlers or services directly without dispatching a MediatR request. This bypasses the pipeline behaviors (Tenant check, Permission check, Validation).
6. **Skipping Documentation**: Never merge code changes that introduce schema modifications or new APIs without updating the corresponding Feature Tracker, ADR catalog, and Architecture Index.
7. **Direct Database Access from the API Layer**: No database context calls may originate from the API layer. The database is accessed exclusively within the Application (Queries) and Persistence (EF configurations) projects.

---

## 23. Future Enhancements

These capabilities are deferred but their architecture is accounted for in the existing codebase:

### Distributed Caching (Redis)
* **Hook**: The current caching strategy is abstracted via the `IMemoryCache` interface. The cache key schemas are set up to support Redis keys out of the box. SWapping to a Redis provider requires only registering the Redis client configuration in the Infrastructure layer.

### Event Bus (RabbitMQ / Amazon EventBridge)
* **Hook**: Domain events are dispatched in-memory using MediatR. If high-throughput async processing is required, the `DomainEventDispatchBehavior` can be extended to serialize and publish events to a message queue instead of executing inline handlers.

### Real-Time Communications (SignalR)
* **Hook**: Notification interfaces (`INotificationProvider`) include recipient user IDs, allowing signal connections to target specific sockets when a SignalR hub is registered.

### Distributed Observability (OpenTelemetry)
* **Hook**: Serilog configuration enriches logs with a `CorrelationId`. Tracing headers are passed down requests, enabling telemetry collection in Jaeger or AWS CloudWatch.

---

## 24. Long-Term Vision

As Classivo scales to thousands of schools, the architecture is designed to evolve into a production-grade enterprise platform:

```
[Scale Phase 1: MVP] ──> Single Database ──> Tenant Isolation via Global Query Filters (SchoolId)
                              │
                              ▼
[Scale Phase 2: Growth] ─> Single DB + Read Replicas ──> Heavy reports routed to Replica instance
                              │
                              ▼
[Scale Phase 3: SaaS] ───> Elastic DB Pools ───────────> Dynamic provisioning of dedicated DB tiers
                              │
                              ▼
[Scale Phase 4: Enterprise]> DB-per-Tenant Mapping ────> High-paying schools routed to dedicated, isolated DB instances
```

### Key Scale Vector Steps

#### 1. SQL Elastic Database Pools
For standard SaaS scaling, Classivo will implement SQL Elastic Pools. This allows the database tier to scale compute resources dynamically across tenants during high-activity school hours (e.g., morning attendance check-ins) and throttle down during off-hours, keeping hosting costs optimized.

#### 2. Hybrid Database Tiers
While the default architecture relies on a shared-database, shared-schema design, the database connection provider is structured to support a database-per-tenant mapping for premium enterprise clients. A lookup router matches the resolved host subdomain against a connection string catalog, enabling high-paying schools to run on dedicated, isolated database instances without requiring code modifications.

#### 3. Decentralized Write Streams
When write throughput on audit logs and analytics reaches capacity, the audit log generator will be decoupled from the core application database. Audit events will be streamed asynchronously to an append-only NoSQL datastore (e.g., AWS DynamoDB or Azure Cosmos DB), protecting transactional database performance.

---

### Verification and Sign-Off

This blueprint is officially verified against the existing architecture and approved as the permanent governing document for the Classivo School Management System ERP.

* **Approved By**: Lead Architect & Solo Founder
* **Effective Date**: June 28, 2026
* **Enforced Version**: v1.0 and beyond

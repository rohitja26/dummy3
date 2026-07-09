# Business Module Implementation Guide

This guide establishes the project-wide standards for implementing new business modules (e.g., Student, Teacher, Parent, Attendance, Exams, Fees) in the Classivo School Management System.

All new modules must strictly adhere to these conventions.

---

## 1. Naming & Folder Hierarchy Conventions

### 1.1. Folder Hierarchy
Modules are divided across the Clean Architecture layers. Each module should be grouped logically.

**Domain Layer (`src/Classivo.Domain`)**
- `/Entities`: `[EntityName].cs`
- `/Enums`: `[EntityName]Status.cs`
- `/Events`: `[EntityName][Action]Event.cs` (e.g., `StudentCreatedEvent.cs`)

**Application Layer (`src/Classivo.Application`)**
- `/Features/[ModuleName]/Commands/[Action][EntityName]` (e.g., `/Features/Students/Commands/CreateStudent`)
- `/Features/[ModuleName]/Queries/[QueryName]` (e.g., `/Features/Students/Queries/GetStudentById`)
- `/Features/[ModuleName]/DTOs`: `[EntityName]Dto.cs`

**Persistence Layer (`src/Classivo.Persistence`)**
- `/Configurations`: `[EntityName]Configuration.cs`

**API Layer (`src/Classivo.Api`)**
- `/Controllers`: `[ModuleName]Controller.cs`

### 1.2. Naming Conventions
- **Entities:** Singular (e.g., `Student`, not `Students`)
- **Commands:** `[Verb][EntityName]Command` (e.g., `CreateStudentCommand`)
- **Queries:** `Get[EntityName][Condition]Query` (e.g., `GetStudentByIdQuery`, `GetStudentsQuery`)
- **Handlers:** `[Command/QueryName]Handler` (e.g., `CreateStudentCommandHandler`)
- **Validators:** `[CommandName]Validator` (e.g., `CreateStudentCommandValidator`)
- **DTOs:** `[EntityName]Dto` or `[EntityName][Context]Dto` (e.g., `StudentDetailsDto`, `StudentListDto`)

---

## 2. Domain & Entity Conventions

- All business entities must inherit from `AuditableEntity` or `SoftDeletableEntity`. Use `SoftDeletableEntity` for primary entities like `Student` or `Teacher` unless permanent deletion is required.
- Tenant and School isolation is mandatory: All entities must implement `ISchoolEntity` or `ITenantEntity` and include a `SchoolId` or `TenantId` property.
- Value objects should be used for rich domain concepts like Address or Contact Details where appropriate.
- Business logic (like status changes) should be encapsulated in entity methods, not scattered in the application layer.

---

## 3. EF Core Configuration & Migration Conventions

### 3.1. Entity Configuration
- Implement `IEntityTypeConfiguration<T>` for every entity in the `/Configurations` folder.
- Do NOT configure entities directly in `ApplicationDbContext.cs` (except for `DbSet<T>`).
- Map enums correctly as strings if human readability is preferred, or as ints for performance.
- Set max lengths on all `string` columns (e.g., `.HasMaxLength(100)`).
- Ensure foreign keys are explicitly mapped if convention isn't sufficient.

### 3.2. Migration Conventions
- Add the `DbSet<T>` to `ApplicationDbContext.cs`.
- Create a migration using `dotnet ef migrations add [MigrationName] --project src/Classivo.Persistence --startup-project src/Classivo.Api`.
- Name the migration clearly (e.g., `AddStudentModule`).
- Verify the generated UP and DOWN methods. Ensure Global Query Filters are respected (they are applied automatically via reflection in DbContext).

---

## 4. CQRS Conventions

- **Strict Separation:** Every Command or Query must have its own directory containing the Request, Handler, and Validator (for commands). Do not group multiple handlers in one file.
- **Records:** Commands and Queries should be implemented as `record` types for immutability.
- **Result Pattern:** All handlers must return `Task<Result<T>>` or `Task<Result>` rather than throwing exceptions for domain errors.

---

## 5. DTO Conventions

- **Return Types Only:** DTOs are for output. Commands should carry input parameters directly.
- **No Domain Leakage:** DTOs must not reference Domain Entities directly. Map Domain Entities to DTOs in the Handler (or using AutoMapper / Mapster).
- **Pagination:** Collections should be returned wrapped in `PagedResponse<TDto>` by extending `PagedRequest` in the query and using `.ToPagedListAsync()`.

---

## 6. Validation Conventions

- Use **FluentValidation**.
- Place validators in the same directory as the Command.
- Command properties should be validated (Required, MaxLength, Email format).
- Cross-entity validation or uniqueness checks (e.g., unique Admission Number) must query the database within the validator or handler using asynchronous calls.

---

## 7. Authorization Conventions

- Use the `[RequiresPermission(PermissionCodes.[Resource].[Action])]` attribute on all Commands and Queries.
- Do NOT implement role-based checks. Check for Permissions only.
- Ensure the `PermissionCodes` class matches `SystemPermissions.cs`.
- Example: `[RequiresPermission(PermissionCodes.Student.Create)]` on `CreateStudentCommand`.

---

## 8. API Conventions

- API Controllers should have NO business logic. They only map HTTP requests to MediatR requests and handle HTTP status code mapping (e.g., 200 OK, 400 Bad Request from `Result.IsFailure`).
- **RESTful Routes:** Use standard plural routes: `api/v1/students`.
- **Status Codes:**
  - `GET` -> `200 OK`
  - `POST` -> `201 Created`
  - `PUT/PATCH/DELETE` -> `204 No Content` or `200 OK`
- Use Route attributes for parameters (e.g., `[HttpGet("{id}")]`).

---

## 9. Testing Conventions

- **Unit Tests:** Command and Query Handlers must be unit tested. Use Moq/NSubstitute for `IApplicationDbContext`. Focus on business logic and mapping.
- **Validation Tests:** Write explicit tests for FluentValidation rules using `TestValidate()`.
- **Integration Tests:** WebApplicationFactory-based tests for critical paths (API -> MediatR -> Database). Use an in-memory database or TestContainers for isolation.
- Architecture tests must verify that every API endpoint is authorized and handlers do not leak domain models.

---

## 10. Documentation & ADR Conventions

- **Module Documentation:** Each module must include a markdown spec in `docs/Features/Business/[ModuleName]/`.
- **ADRs:** Any significant architectural divergence must be documented in `docs/Architecture/ADRs/` (e.g., `ADR-[MOD]-001-Decision.md`).

---

## 11. Workflow & Delivery Standards

### 11.1. Single Module Implementation Cycle (Mandatory)
Going forward, **multiple business modules must never be implemented together within a single development cycle**. Each module must be treated as an independent deliverable with its own complete lifecycle.

The mandatory workflow is:
1. Planning
2. Architecture Review
3. Implementation
4. Testing
5. Documentation
6. Walkthrough
7. Architecture Review
8. Formal Sign-off
9. Merge into `feature/business-modules`

This means:
- One feature branch = One business module
- One implementation cycle = One business module
- One walkthrough = One business module
- One architecture review = One business module
- One formal sign-off = One business module
- One merge = One business module

Under no circumstances should multiple business modules be developed, reviewed, or merged together in a single implementation cycle.

### 11.2. Branch & Merge Strategy
- **Branch Naming:** `feature/[module-name]` (e.g., `feature/student`). Created from `feature/business-modules`.
- **Commits:** Complete all functionality for the module within isolated commits on the feature branch.
- **Merge Strategy:** After formal sign-off, merge the module branch sequentially into `feature/business-modules`.

### 11.3. Tracker & Sign-off Process
- Each module must have a dedicated Feature Tracker (`[Module]-Tracker.md`) tracking the Definition of Done.
- **Sign-off:** The module is only considered done when the tracker is 100% complete, tests pass, Architecture Review is approved, and formal sign-off is issued.


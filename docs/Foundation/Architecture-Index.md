# Architecture Index

This index serves as the master manifest mapping the core architectural standards, boundaries, and foundational systems of the Classivo School Management System.

## Architectural Guidelines
* **Pattern**: Clean Architecture (Onion Architecture).
* **Communication**: CQRS via MediatR (No bloated generic Repositories).
* **Data Flow**: Controllers route strongly-typed requests through an intercepting MediatR Pipeline before reaching Handlers.
* **Result Handling**: Uses the `Result` and `Result<T>` pattern. Exceptions are caught globally; expected failures return explicitly defined Error codes.
* **ORM**: Entity Framework Core with Global Query Filters mapping directly against `IApplicationDbContext`.

## Core System Modules

### 1. Authentication Foundation
Handles JWT emissions, login authentication, secure password hashing, and token refresh capabilities.
* **Entry**: `AuthenticationController`
* **Docs**: `/docs/Features/Authentication/`

### 2. Authorization Foundation
Intercepts requests dynamically via `AuthorizationBehavior`, mapping `PermissionCodes` against the authenticated user context.
* **Entry**: `AuthorizationBehavior<,>`
* **Docs**: `/docs/Features/Authorization/`

### 3. Navigation Management (First Business Module)
Acts as the architectural blueprint for hierarchical data handling and seamless permission filtering within CQRS.
* **Entry**: `NavigationController` & `PlatformNavigationController`
* **Docs**: `/docs/Features/Navigation/`

### 4. Business Foundation
Establishes the core shared query infrastructure and the primary academic hierarchy (Academic Year, Class Room, Section, Student). These form the backbone for all subsequent business module implementations.
* **Entry**: `StudentsController`, `ClassRoomsController`, etc.
* **Docs**: `/docs/Features/Business/`

### 5. Parent Management (Student Ecosystem)
Establishes the Parent entity, representing external stakeholders interacting with the system, and their relationships to Students.
*(Note: Guardian Relationships have been architecturally consolidated into this module. `Guardian` is natively supported via the `RelationshipType` metadata on the `StudentParent` ledger, avoiding the need for redundant aggregates).*
* **Entry**: `ParentsController`
* **Docs**: `/docs/Epics/Student-Ecosystem.md`

## Architecture Decision Records (ADRs)
Critical technical pivot points are logged definitively in `/docs/Architecture/ADRs/`.

**Authentication Decisions:**
* [ADR-AUTH-001] Password Hashing Strategy
* [ADR-AUTH-002] JWT Strategy
* [ADR-AUTH-003] Current User Service
* [ADR-AUTH-004] Refresh Token Strategy
* [ADR-AUTH-005] Login Flow
* [ADR-AUTH-006] Refresh Flow
* [ADR-AUTH-007] Logout
* [ADR-AUTH-008] Auth Me

**Authorization Decisions:**
* [ADR-AUTHZ-001] Permission Service
* [ADR-AUTHZ-002] Authorization Behavior
* [ADR-AUTHZ-003] Permission Catalog

**Navigation Decisions:**
* [ADR-NAV-001] Navigation Management

**Business Foundation Decisions:**
* [ADR-ACY-001] Academic Year Module Architecture
* [ADR-CLR-001] Class Room Module Architecture
* [ADR-SEC-001] Section Module Architecture
* [ADR-STU-001] Student Module Architecture
* [ADR-STU-002] Student Enrollment Ledger Architecture

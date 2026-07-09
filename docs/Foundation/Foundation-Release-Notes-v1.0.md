# Foundation Release Notes (v1.0)

## Executive Summary
Version 1.0 of the Classivo School Management System solidifies the platform foundation. This major milestone delivers a fully functional, architecturally sound baseline featuring complete Authentication, robust Role-Based Authorization via CQRS behaviors, and a fully secured, hierarchy-aware Navigation module. The project is officially stable and ready to absorb core business domain logic.

## Features Delivered
* **Total Major Features**: 12 discrete sub-systems across 3 core foundations.
* **Architecture Decision Records (ADRs)**: 12 published.
* **Passing Test Count**: 146 Application Tests.

### 1. Authentication Summary
* Secure `BCrypt` password hashing logic.
* Complete JWT issuance protocol mapping claims to current users.
* Long-lived Refresh Token strategy preventing unauthorized token reuse.
* `Login`, `Refresh`, `Logout`, and `Auth-Me` endpoints.
* Universal `ICurrentUserService` exposure.

### 2. Authorization Summary
* Extensible `IPermissionService`.
* Compile-safe `PermissionCatalog` guaranteeing synchronization with seeded database limits.
* Complete MediatR `AuthorizationBehavior` interception.
* Standardized `IAuthorizableRequest` interface demanding explicit permission claims before Handler execution.

### 3. Navigation Summary (Reference Implementation)
* Administrative full-CRUD operations targeting Navigation menus.
* In-memory, non-recursive tree compilation mapped via immutable parent-child IDs.
* Auto-pruning Current-User navigation endpoint securely filtered via existing identity permissions.

## Documentation Produced
* **Features**: Meticulously mapped across `docs/Features/`.
* **Testing**: Checklists and E2E endpoints provided via `docs/Testing/`.
* **Acceptance**: This release represents the final closure documented extensively in `Foundation-Acceptance-Review.md`.

## Known Limitations
* **Local DB Requirement**: Integration tests will silently skip or fail unless a local SQL Server is available.
* **Cache TTLs**: Menu caching is hard-bounded to 5-minute memory TTLs rather than distributed cache invalidation.

## Technical Debt Highlights
* Migrating hardcoded token lifetimes to `appsettings.json`.
* Introducing `RowVersion` concurrency checks before large-scale business mutations occur.
* Adding unified grid pagination APIs.

## Next Milestone
**Phase 2: Student Management Module**. This will represent the very first core business domain leveraging the v1.0 Foundation.

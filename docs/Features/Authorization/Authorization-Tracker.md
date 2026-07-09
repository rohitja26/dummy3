# Authorization Foundation Tracker

This document tracks the implementation of the Authorization Foundation.

## Phases

| Phase | Description | Status | ADR | PR |
|-------|-------------|--------|-----|----|
| **AuthZ-01** | Permission Infrastructure | Completed | [ADR-AUTHZ-001](../../Architecture/ADRs/ADR-AUTHZ-001-Permission-Service.md) | feature/authz-01-permission-service |
| **AuthZ-02** | Authorization Pipeline | Completed | [ADR-AUTHZ-002](../../Architecture/ADRs/ADR-AUTHZ-002-Authorization-Behavior.md) | feature/authz-02-authorization-pipeline |
| **AuthZ-03** | Permission Catalog | Completed | [ADR-AUTHZ-003](../../Architecture/ADRs/ADR-AUTHZ-003-Permission-Catalog.md) | feature/authz-03-permission-catalog |
| **AuthZ-04** | Navigation Module | Completed | [ADR-NAV-001](../../Architecture/ADRs/ADR-NAV-001-Navigation-Management.md) | feature/authz-04-navigation-module |

## Implementation Details

### AuthZ-04 Navigation Management Module
- **Branch**: `feature/authz-04-navigation-module`
- **Planned ADR**: [ADR-NAV-001-Navigation-Management.md](../../Architecture/ADRs/ADR-NAV-001-Navigation-Management.md)
- **Planned Tests**: `NavigationQueryHandlerTests`, `NavigationCommandHandlerTests`, `NavigationAuthorizationTests`, `NavigationValidationTests`
- **Planned Documentation**: [Navigation-Management.md](../Navigation/Navigation-Management.md)

### AuthZ-03 Permission Catalog
- **Branch**: `feature/authz-03-permission-catalog`
- **Planned ADR**: [ADR-AUTHZ-003-Permission-Catalog.md](../../Architecture/ADRs/ADR-AUTHZ-003-Permission-Catalog.md)
- **Planned Tests**: `PermissionCatalogTests`
- **Planned Documentation**: [Permission-Catalog.md](Permission-Catalog.md)

### AuthZ-02 Authorization Pipeline
- **Branch**: `feature/authz-02-authorization-pipeline`
- **Planned ADR**: [ADR-AUTHZ-002-Authorization-Behavior.md](../../Architecture/ADRs/ADR-AUTHZ-002-Authorization-Behavior.md)
- **Planned Tests**: `AuthorizationBehaviorTests`
- **Planned Documentation**: [Authorization-Behavior.md](Authorization-Behavior.md)

### AuthZ-01 Permission Infrastructure
- **Branch**: `feature/authz-01-permission-service`
- **Completion Date**: 2026-06-25
- **Final Test Count**: 123 passing tests
- **Documentation**: 
  - [Permission-Service.md](Permission-Service.md)
  - [ADR-AUTHZ-001-Permission-Service.md](../../Architecture/ADRs/ADR-AUTHZ-001-Permission-Service.md)

- Implemented `IPermissionService` and `PermissionService`.
- Corrected architectural mismatch by adding `TenantId` and `SchoolId` to `Role` and enforcing global query filters on `User` and `UserRole`.
- Verified effective permissions traversal using `.AsNoTracking()` to return an immutable `IReadOnlySet<string>`.
- Wrote extensive unit tests covering scoped roles, missing users, inactive users, deleted users, duplicate permissions, and no roles scenarios.

# Feature: Permission Service (AuthZ-01)

## Overview
The `PermissionService` retrieves the effective permissions for a given user. This forms the foundation of the Role-Based Access Control (RBAC) model.

## Implementation Details
- **Location**: `src/Classivo.Infrastructure/Authorization/PermissionService.cs`
- **Interface**: `src/Classivo.Application/Common/Interfaces/IPermissionService.cs`

### Responsibilities
1. Traverse the database graph to resolve the exact subset of permitted actions.

Permission Resolution Flow
```text
User
 ↓
UserRoles
 ↓
Role
 ↓
RolePermissions
 ↓
Permission
 ↓
Permission.Code
 ↓
Distinct()
 ↓
IReadOnlySet<string>
```

2. Apply active status filters on `User` and `Role`.
3. Evaluate the global query filters correctly based on the `CurrentUserService`.
4. Return an immutable `IReadOnlySet<string>`.

### Scope
- Reuses the existing EF Core `ApplicationDbContext`.
- Performs read-only data access using `.AsNoTracking()`.
- Supports overlapping roles (duplicate permissions are removed).

### Entity Scope Updates
To properly support multi-tenancy and school scoping, the `User`, `UserRole`, and `Role` entities have been updated to explicitly implement `ITenantEntity` and `ISchoolEntity`. The `ConfigureFilters` in the `ApplicationDbContext` was updated to perform dynamic expression conversions to support `Guid` and `Guid?` safely.

### Tests
- Validates the complete user permission resolution chain.
- Validates scenarios for non-existent users, soft-deleted users, and inactive users.
- Validates edge cases like roles without permissions, users without roles, and duplicate permissions across multiple roles.

## Future Consumers

This service is intentionally responsible only for resolving effective permissions.

Authorization decisions are implemented elsewhere.

This service will be consumed by:

- AuthorizationBehavior (MediatR Pipeline)
- PermissionAttribute / AuthorizePermissionAttribute
- Controller and Endpoint authorization
- Dynamic Navigation/Menu filtering
- Audit Logging

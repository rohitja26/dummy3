# ADR-AUTHZ-001: Permission Service Implementation

## Status
Accepted

## Context
The application requires a centralized `IPermissionService` to retrieve the effective permissions of the currently authenticated user. The data structure maps `Users -> UserRoles -> Roles -> RolePermissions -> Permissions`.

During implementation, an architectural mismatch was identified: the `User`, `UserRole`, and `Role` entities did not implement `ITenantEntity` and `ISchoolEntity`, which caused them to bypass the EF Core global query filters. Additionally, `Role` lacked `TenantId` and `SchoolId` which are required for scoped custom roles.

## Decision
1. **Fix Architectural Mismatch**: Update `User`, `UserRole`, and `Role` to implement `ITenantEntity` and `ISchoolEntity`. Add `TenantId` and `SchoolId` to `Role` entity.
2. **EF Core Query Scope**: Update the `ApplicationDbContext.ConfigureFilters` dynamic expressions to correctly handle casting between `Guid` and `Guid?` to support the updated marker interfaces.
3. **Database Read**: `PermissionService` uses EF Core via `ApplicationDbContext` with `.AsNoTracking()` to traverse the navigation properties for maximum read performance. It does not load entities into memory, but projects them via `.Select()` to retrieve only the permission codes.
4. **Immutability**: The result is returned as an `IReadOnlySet<string>` to ensure callers cannot mutate the resolved permission set.

## Consequences
- Queries to `PermissionService` automatically respect the multi-tenant context.
- System roles (`TenantId = null`, `SchoolId = null`) and custom scoped roles are supported.
- Unit tests verify the traversal logic without hitting the physical database using SQLite memory database with a workaround for computed columns.

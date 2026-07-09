# Authorization Pipeline Behavior

## Purpose
The `AuthorizationBehavior` is a MediatR Pipeline Behavior responsible for enforcing permissions before any CQRS command or query executes. By centralizing the authorization logic, we ensure that every request implementing `IAuthorizableRequest` is strictly verified against the authenticated user's permissions. 

This approach completely decouples the authorization mechanism (allow/deny) from the permission resolution logic managed by the `PermissionService`.

## Architecture
This pipeline behavior runs after the performance logging and before payload validation. It intercepts incoming requests, queries the user's permissions, and determines whether the execution should proceed.

### MediatR Pipeline Execution Ordering
The MediatR behaviors are registered in the following order:
1. **LoggingBehavior**: Logs all incoming requests immediately.
2. **PerformanceBehavior**: Begins tracking execution time.
3. **AuthorizationBehavior**: Enforces permissions. This runs *before* validation to ensure unauthorized users cannot deduce system rules or trigger potentially expensive DB queries through validation errors.
4. **ValidationBehavior**: Validates the payload.
5. **TransactionBehavior**: Wraps the executed handler in a database transaction.

### Flow Diagram

```text
Incoming CQRS Request
        │
        ▼
Implements IAuthorizableRequest
        │
        ▼
AuthorizationBehavior
        │
        ▼
PermissionService
        │
        ▼
Permission Comparison
        │
        ▼
Allow / Deny
        │
        ▼
Command / Query Handler
```

## Authorization Algorithm
1. **Authentication Check**: The behavior uses `ICurrentUserService` to ensure the user is authenticated and has a valid `UserId`. If not, `Errors.Authorization.Unauthorized` is returned.
2. **Permission Check**: For requests implementing `IAuthorizableRequest`, it retrieves the statically defined `RequiredPermissions`. 
3. **Permission Evaluation**: If the required permissions list is populated, it invokes `IPermissionService.GetUserPermissionsAsync` to get the effective permissions of the user. 
4. **Decision**: If the user lacks any of the required permissions, the behavior returns `Errors.Authorization.Forbidden`. Otherwise, it invokes `next()` to proceed down the pipeline. For requests that do not require authorization, it skips the checks and proceeds directly.

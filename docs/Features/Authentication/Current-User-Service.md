# Current User Service

The Current User Service acts as an application-level abstraction over the ASP.NET Core `HttpContext` and the authenticated user's claims principal. It allows the Application layer to access user details, tenant scope, and roles in a clean, decoupled manner.

## Purpose

- **Encapsulate HTTP Context**: Decouples the Application and Domain layers from direct dependencies on `Microsoft.AspNetCore.Http` and the Web Host.
- **Expose User Context**: Provides access to properties of the current user such as `UserId`, `Email`, `TenantId`, `SchoolId`, and `Roles`.
- **Multi-Tenant Isolation**: Exposes multi-tenant properties (`TenantId`, `SchoolId`, `IsSchoolScoped`) to database query filters and middleware for data access boundaries.
- **Support Future Infrastructure**: Serves as the base for future features like audit logging, permission validation, and school/tenant routing.

---

## Design & Architecture

```
+------------------------------------------+
|            Application Layer             |
|   (ICurrentUserService Interface)        |
+------------------------------------------+
                     ^
                     | Implements
+------------------------------------------+
|          Infrastructure Layer            |
|   (CurrentUserService Implementation)    |
|                    |                     |
|                    v Consumes            |
|          IHttpContextAccessor            |
+------------------------------------------+
```

The service is registered with a **Scoped** lifetime to match the lifetime of HTTP requests. It reads claims directly from the active request's `ClaimsPrincipal`.

---

## Claim Mapping

The service parses properties using standard and custom JWT claims:

| Target Property | Source Claim | Claim Constant | Type |
| :--- | :--- | :--- | :--- |
| `UserId` | `sub` / NameIdentifier | `JwtRegisteredClaimNames.Sub` | `Guid?` |
| `Email` | `email` / Email | `JwtRegisteredClaimNames.Email` | `string?` |
| `TenantId` | `tenant_id` | `JwtClaimTypes.TenantId` | `Guid?` |
| `SchoolId` | `school_id` | `JwtClaimTypes.SchoolId` | `Guid?` |
| `Roles` | `role` / Role | `ClaimTypes.Role` | `IReadOnlyCollection<string>` |

- **Guid Parsing**: Claim values mapped to `Guid?` properties are safely parsed using `Guid.TryParse`.
- **Name Identifier Fallback**: `UserId` falls back to `ClaimTypes.NameIdentifier` if the `sub` claim is not present.
- **Email Fallback**: `Email` falls back to `ClaimTypes.Email` if the `email` claim is not present.

---

## Graceful Error & Anonymous Handling

### Anonymous Request Scenario
When an unauthenticated or anonymous request is processed (or when `HttpContext` is unavailable):
- `IsAuthenticated` returns `false`.
- `UserId`, `Email`, `TenantId`, and `SchoolId` return `null`.
- `Roles` returns an empty collection.
- `IsSchoolScoped` returns `false`.
- No exceptions are thrown.

### Malformed Claim Scenario
If a claim contains an invalid or malformed value (e.g. `tenant_id` has a non-Guid string like `"invalid"`):
- The service catches the parsing failure internally.
- The property returns `null` (or `false` for `IsSchoolScoped`).
- No exception is propagated to the application.

---

## Multi-Tenant Alignment

- **IsSchoolScoped**: Determined deterministically as `SchoolId.HasValue`. If the user is logged in with a School-level role (e.g. Teacher, Student), `SchoolId` is populated in their claims, setting `IsSchoolScoped = true`. If the user is a Platform-level administrator, `SchoolId` is omitted, setting `IsSchoolScoped = false` (allowing cross-school queries).
- **Global Query Filters**: `ApplicationDbContext` queries `ICurrentUserService.SchoolId` and `ICurrentUserService.IsSchoolScoped` dynamically to automatically apply school-level query filters.

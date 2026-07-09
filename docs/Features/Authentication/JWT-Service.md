# JWT Service Infrastructure

This document details the configuration, implementation, and security standards for the Classivo JSON Web Token (JWT) infrastructure.

## Architecture & Design

The JWT infrastructure manages stateless authentication tokens for users, supporting multi-tenant isolation and Role-Based Access Control (RBAC).

```
+------------------+         Generates JWT         +---------------------+
|  Authentication  | ----------------------------> |   JwtTokenService   |
|      Layer       |                               | (IPasswordVerifier) |
+------------------+                               +---------------------+
                                                              |
                                                              v
+------------------+         Validates JWT         +---------------------+
|  Authorization   | <---------------------------- |   ClaimsPrincipal   |
|   (Middleware)   |   (Resolves Roles/Tenants)    |       Created       |
+------------------+                               +---------------------+
```

### Separation of Concerns
- **Authentication**: Validates identity and constructs a claims payload answering *who* the user is.
- **Authorization**: Answers *what* the user is allowed to do. To ensure immediate revocation and security stability, **permissions are NOT included in the JWT payload**. Permissions are resolved at runtime in the authorization layer using the user's role claims.

---

## Token Payload Structure

The generated JWT contains only identity, multi-tenant context, and structural role claims.

| Claim Key | Claim Constant | Type | Description |
| :--- | :--- | :--- | :--- |
| `sub` | `JwtRegisteredClaimNames.Sub` | `Guid` | Unique Identifier of the User |
| `email` | `JwtRegisteredClaimNames.Email` | `string` | User's Registered Email Address |
| `jti` | `JwtRegisteredClaimNames.Jti` | `Guid` | Unique Token Identifier (prevents replay attacks) |
| `tenant_id` | `JwtClaimTypes.TenantId` | `Guid` | Identifier of the tenant (school group / system context) |
| `school_id` | `JwtClaimTypes.SchoolId` | `Guid` | Identifier of the specific school |
| `role` | `ClaimTypes.Role` | `string[]` | List of role names assigned to the user |

---

## Configuration Settings

JWT generation and validation parameters are bound to the `JwtSettings` options model.

### Settings Model (`JwtSettings.cs`)
```csharp
public class JwtSettings
{
    public string Issuer { get; set; } = string.Empty;
    public string Audience { get; set; } = string.Empty;
    public string SecretKey { get; set; } = string.Empty;
    public int ExpiryMinutes { get; set; } = 15;
    public int ClockSkewMinutes { get; set; } = 1;
    public string SecurityAlgorithm { get; set; } = SecurityAlgorithms.HmacSha256;
}
```

### Local Development Configuration (`appsettings.json`)
```json
"Jwt": {
  "Issuer": "Classivo.API",
  "Audience": "Classivo.Clients",
  "SecretKey": "REPLACE_WITH_ENVIRONMENT_SECRET",
  "ExpiryMinutes": 15,
  "ClockSkewMinutes": 1,
  "SecurityAlgorithm": "HS256"
}
```

### Configuration Parameters
- **ClockSkewMinutes**: Explicitly sets the clock validation margin (default: 1 minute). This validates tokens slightly expired or issued in the future due to small differences in server/client time sync.
- **SecurityAlgorithm**: Defines the signing algorithm (default: `HS256` / `SecurityAlgorithms.HmacSha256`). This future-proofs the system, allowing migration to other signing algorithms (such as RS256/ES256) by editing configuration settings without modifying codebase services.

---

## Security Implementation Guidelines

### 1. Production Secrets Management
> [!WARNING]
> Never commit or hardcode the `SecretKey` in `appsettings.json` or source control.
- In production, set `SecretKey` using environment variables or a secure key provider (e.g. Azure Key Vault, AWS Secrets Manager).
- The key must be at least 256 bits (32 bytes) for HS256 validation.

### 2. Algorithm Verification
To prevent algorithm confusion attacks, the `JwtTokenService` performs a strict check on validation:
```csharp
if (validatedToken is JwtSecurityToken jwtSecurityToken)
{
    if (!string.Equals(jwtSecurityToken.Header.Alg, _settings.SecurityAlgorithm, StringComparison.OrdinalIgnoreCase))
    {
        return null; // Reject validation if signed algorithm does not match settings
    }
}
```

### 3. Service Lifecycle
The `IJwtTokenService` is registered as a **Scoped** service. This is aligned with the dependency injection layout of ASP.NET Core, allowing it to integrate with future scoped services like `ICurrentUserService` or scoped tenant context filters.

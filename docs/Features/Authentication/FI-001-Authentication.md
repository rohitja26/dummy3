# FI-001: Authentication Foundation

## 1. Overview
The Authentication Foundation provides a robust, secure, and stateless identity management system for the Classivo backend. It orchestrates user verification, token issuance, and session management using JWTs and opaque refresh tokens.

## 2. Objectives
- Establish a secure boundary preventing unauthorized access.
- Implement stateless authorization via JWTs.
- Provide a seamless user experience through silent token refreshes.
- Ensure strict adherence to Clean Architecture and CQRS principles.
- Maintain a highly testable and idempotent implementation.

## 3. Scope
This foundation encompasses the core authentication lifecycle: verifying credentials, issuing tokens, refreshing sessions, terminating sessions (logout), and mapping the current authenticated profile. It excludes role-based authorization (RBAC), multi-factor authentication (MFA), and password resets.

## 4. Features Implemented
- **Auth-01:** PBKDF2 Password Hashing (ASP.NET Core Identity compatible)
- **Auth-02:** JWT Generation & Validation Service
- **Auth-03:** Current User Service (Claims parsing)
- **Auth-04:** Refresh Token Service (SHA-256 Hashing)
- **Auth-05:** Login Endpoint (Lockout & Rate Limiting Support)
- **Auth-06:** Refresh Endpoint (Token Rotation & Replay Protection)
- **Auth-07:** Logout Endpoint (Idempotent Revocation)
- **Auth-08:** Auth Me Endpoint (Live DB Profile Hydration)

## 5. Architecture Overview
Built strictly following Clean Architecture:
- **Domain:** Defines `User`, `RefreshToken`, and authentication exceptions.
- **Application:** Houses CQRS Commands/Queries, Validators, and abstract Interfaces (`IPasswordHasher`, `IJwtTokenService`, `IRefreshTokenService`, `ICurrentUserService`).
- **Infrastructure:** Implements the security mechanisms using `System.Security.Cryptography`, `System.IdentityModel.Tokens.Jwt`, and `HttpContextAccessor`.
- **API:** Maps HTTP requests to MediatR and handles standardized API responses.

## 6. Folder Structure
```
src/
├── Classivo.API/Controllers/AuthController.cs
├── Classivo.Application/Authentication/
│   ├── Commands/ (Login, Refresh, Logout)
│   └── Queries/ (GetCurrentUser)
├── Classivo.Application/Common/Interfaces/
├── Classivo.Domain/Entities/
└── Classivo.Infrastructure/Authentication/
    ├── JwtTokenService.cs
    ├── RefreshTokenService.cs
    └── CurrentUserService.cs
```

## 7. Database Tables Used
- **Users:** Stores `Email`, `PasswordHash`, `FailedLoginCount`, `LockoutEndAt`, `IsActive`, `IsDeleted`.
- **RefreshTokens:** Stores `Id`, `UserId`, `TokenHash`, `ExpiresAt`, `CreatedAt`, `CreatedByIp`, `IsRevoked`, `RevokedAt`, `ReplacedByTokenHash`, `DeviceInfo`.

## 8. Services Implemented
- `PasswordHasher`: Hashes and verifies passwords.
- `JwtTokenService`: Signs and validates access tokens.
- `RefreshTokenService`: Generates cryptographically secure opaque tokens and their hashes.
- `CurrentUserService`: Extracts context (`UserId`, `Email`, `TenantId`, `SchoolId`) from the `ClaimsPrincipal`.

## 9. Authentication Flow
Clients authenticate using credentials to receive a short-lived Access Token (JWT) and a long-lived Refresh Token. The Access Token is sent in the `Authorization: Bearer` header. When it expires, the Refresh Token is exchanged for a new pair.

## 10. Login Flow
1. Receives `Email` and `Password`.
2. Verifies user exists, is active, and is not locked out.
3. Verifies password hash. (Increments fail count and locks out after 5 failures).
4. Resets fail count on success.
5. Issues JWT and a new Refresh Token (persisted as a hash).
6. Returns tokens to client.

## 11. Refresh Flow
1. Receives raw Refresh Token.
2. Hashes token and looks up in `RefreshTokens` table.
3. Rejects if expired, revoked, or user is inactive.
4. If token is revoked but used again (Replay Attack): Revokes all descendant tokens.
5. Rotates token: Marks current token as revoked and issues a new pair.
6. Returns new Access and Refresh tokens.

## 12. Logout Flow
1. Receives raw Refresh Token.
2. Hashes token and looks up in database.
3. Marks token as `IsRevoked = true` and records `RevokedAt`.
4. Always returns `204 No Content` idempotently (even if token is invalid or already revoked).

## 13. Auth Me Flow
1. Receives authenticated request.
2. Validates `UserId` claim.
3. Queries `IApplicationDbContext` with `AsNoTracking()` to load latest user profile.
4. Verifies `IsActive` and `IsDeleted` flags.
5. Returns hydrated profile (Roles, Tenant, School, etc.).

## 14. JWT Claim Structure
- `sub`: UserId
- `email`: User's email
- `jti`: Unique token identifier
- `tenantId`: Active tenant (optional)
- `schoolId`: Active school (optional)
- `role`: Array of user roles

## 15. Refresh Token Lifecycle
- **Creation:** Raw token returned to client, hash saved to DB.
- **Rotation:** Token swapped for a new one. Old token marked revoked with `ReplacedByTokenHash` set.
- **Revocation:** Token permanently disabled (via Logout or administrative action).

## 16. Security Decisions
- Passwords are never logged or stored in plain text.
- JWTs are strictly validated for Issuer, Audience, and Lifetime.
- Refresh Tokens are hashed at rest to prevent database-theft exploitation.
- Account lockout mitigates brute-force attacks.
- Auth Me queries the DB directly to prevent stale JWT claims from keeping disabled accounts alive.

## 17. Validation Strategy
FluentValidation is used for all commands. The MediatR pipeline (`ValidationBehavior`) intercepts and returns `Result.Failure(ValidationError)` before hitting the handler.

## 18. Error Handling Strategy
Standardized under `Errors.Authentication`. All endpoints return consistent HTTP Status codes (400 for validation, 401 for invalid credentials/tokens) using the `Result<T>` envelope.

## 19. Testing Summary
- **Count:** 112 Tests Passing.
- **Types:** Unit (Domain/Application), Integration (Persistence), API (Controller).
- **Coverage:** Replay attacks, idempotency, concurrent row versioning, soft deletes, missing claims.

## 20. Documentation Index
- [ADR-AUTH-001 to 008](../Architecture/ADRs/)
- [Authentication Tracker](../Authentication/Authentication-Tracker.md)
- [Authentication E2E Checklist](../Testing/Authentication-E2E-Checklist.md)

## 21. Known Technical Debt
- Refresh Token lifetime is currently hardcoded.
- IP tracking for Refresh Tokens is omitted in v1.0.

## 22. Future Enhancements
- Multi-Factor Authentication (MFA).
- Password Reset flows.
- SSO/OAuth integrations.

## 23. Lessons Learned
- Hashing Refresh Tokens at rest significantly improves security posture without adding noticeable latency.
- Strict CQRS enables highly testable flows with zero side-effects where expected (e.g., Auth Me).

## 24. Version History
- **v1.0** - 2026-06-25 - Initial Foundation Completion (Antigravity)

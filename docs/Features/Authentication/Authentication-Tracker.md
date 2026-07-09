# Classivo - Authentication & Authorization Tracker

This document is the permanent source of truth and historical log for all authentication and authorization features in Classivo.

## Roadmap & Milestone Progress

- [ ] Authentication Foundation
  - [x] Phase 1: Password Hashing (Completed: 2026-06-24)
  - [x] Phase 2: JWT Service (Completed: 2026-06-24)
  - [x] Phase 3: Current User Service (Completed: 2026-06-24)
  - [x] Phase 4: Refresh Token Service (Completed: 2026-06-24)
  - [x] Phase 5: Login (Completed: 2026-06-25)
  - [x] Phase 6: Refresh (Completed: 2026-06-25)
  - [x] Phase 7: Logout (Completed: 2026-06-25)
  - [x] Phase 8: Auth Me (Completed: 2026-06-25)
- [ ] Authentication Extensions
  - [ ] Multi-Factor Authentication (MFA)
  - [ ] Password Reset
  - [ ] Account Lockout
  - [ ] Email Verification
- [ ] Authorization Layer
  - [ ] Permission Policies
  - [ ] Permission Handler
  - [ ] Navigation Menu Permission Filtering

## Current Phase

- **Current Phase**: Authentication Foundation Complete
- **Branch**: `feature/authentication-foundation`
- **Status**: Signed Off
- **Completion Date**: 2026-06-25
- **Implementation Document**: `docs/Features/Authentication/FI-001-Authentication.md`

## Completed Features

### Milestone Summary: Authentication Foundation
The complete authentication lifecycle has been fully implemented, successfully tested (112 passing tests), and officially merged into `develop`. This robust foundation delivers secure PBKDF2 password hashing, short-lived JWTs, cryptographically hashed refresh tokens with rotation and replay-attack prevention, idempotent logout capabilities, and live-database profile hydration. The system is structurally sound under Clean Architecture and ready to support the forthcoming Authorization milestone.

### Password Hashing Infrastructure
- **Branch**: `feature/auth-01-password-hashing`
- **Completion Date**: 2026-06-24
- **Files Added**:
  - `src/Classivo.Application/Common/Interfaces/IPasswordHasher.cs`
  - `src/Classivo.Infrastructure/Services/PasswordHasher.cs`
  - `src/Classivo.Infrastructure/DependencyInjection.cs`
  - `tests/Classivo.Tests/Application/PasswordHasherTests.cs`
  - `docs/Features/Authentication/Password-Hashing.md`
  - `docs/Architecture/ADRs/ADR-AUTH-001-Password-Hashing-Strategy.md`
- **Files Modified**:
  - `src/Classivo.Infrastructure/Classivo.Infrastructure.csproj`
  - `src/Classivo.API/Program.cs`
- **Tests Added**:
  - `PasswordHasherTests.cs` (8 unit tests covering hashing, verification, compatibility, formatting, and edge cases)
- **Notes**: Lightweight password hashing using standard PBKDF2/HMAC-SHA256 implemented in Infrastructure via Microsoft.Extensions.Identity.Core.

### JWT Service Infrastructure
- **Branch**: `feature/auth-02-jwt-service`
- **Completion Date**: 2026-06-24
- **Files Added**:
  - `src/Classivo.Application/Common/Security/JwtClaimTypes.cs`
  - `src/Classivo.Application/Common/Models/JwtUserContext.cs`
  - `src/Classivo.Application/Common/Interfaces/IJwtTokenService.cs`
  - `src/Classivo.Infrastructure/Authentication/JwtSettings.cs`
  - `src/Classivo.Infrastructure/Authentication/JwtTokenService.cs`
  - `tests/Classivo.Tests/Application/JwtTokenServiceTests.cs`
  - `docs/Features/Authentication/JWT-Service.md`
  - `docs/Architecture/ADRs/ADR-AUTH-002-JWT-Strategy.md`
- **Files Modified**:
  - `src/Classivo.Infrastructure/Classivo.Infrastructure.csproj`
  - `src/Classivo.Infrastructure/DependencyInjection.cs`
  - `src/Classivo.API/appsettings.json`
- **Tests Added**:
  - `JwtTokenServiceTests.cs` (7 unit tests covering generation, claim mapping, validation parameters, clock skew, and security algorithm checking)
- **Notes**: Scoped JWT verification and construction service. The token excludes permissions, focusing solely on tenant identity verification, user authentication, and system role context.

### Current User Service Infrastructure
- **Branch**: `feature/auth-03-current-user`
- **Completion Date**: 2026-06-24
- **Files Added**:
  - `src/Classivo.Infrastructure/Authentication/CurrentUserService.cs`
  - `tests/Classivo.Tests/Application/CurrentUserServiceTests.cs`
  - `docs/Features/Authentication/Current-User-Service.md`
  - `docs/Architecture/ADRs/ADR-AUTH-003-Current-User-Service.md`
- **Files Modified**:
  - `src/Classivo.Application/Common/Interfaces/ICurrentUserService.cs`
  - `src/Classivo.Persistence/ApplicationDbContext.cs`
  - `src/Classivo.Infrastructure/Classivo.Infrastructure.csproj`
  - `src/Classivo.Infrastructure/DependencyInjection.cs`
  - `src/Classivo.API/Program.cs`
  - `tests/Classivo.Tests/Database/DatabaseTestHelper.cs`
- **Files Deleted**:
  - `src/Classivo.Domain/Common/ICurrentUserService.cs`
  - `src/Classivo.Infrastructure/Services/CurrentUserService.cs`
- **Tests Added**:
  - `CurrentUserServiceTests.cs` (11 unit tests covering authenticated user claims parsing, anonymous user gracefully returning nulls, missing claims, malformed claim values, and multiple roles parsing)
- **Notes**: Unified interface for retrieving request user and tenant context. Consolidated duplicate Domain/Application contracts and implemented graceful handling of anonymous requests and invalid claim types.

### Refresh Token Service Infrastructure
- **Branch**: `feature/auth-04-refresh-token-service`
- **Completion Date**: 2026-06-24
- **Files Added**:
  - `src/Classivo.Application/Common/Interfaces/IRefreshTokenService.cs`
  - `src/Classivo.Infrastructure/Authentication/RefreshTokenService.cs`
  - `tests/Classivo.Tests/Application/RefreshTokenServiceTests.cs`
  - `docs/Features/Authentication/Refresh-Token-Service.md`
  - `docs/Architecture/ADRs/ADR-AUTH-004-Refresh-Token-Strategy.md`
- **Files Modified**:
  - `src/Classivo.Infrastructure/DependencyInjection.cs`
- **Tests Added**:
  - `RefreshTokenServiceTests.cs` (9 unit tests verifying 64-byte entropy, Base64Url formatting, deterministic SHA256 hashing, constant-time validation, and null safety)
- **Notes**: Stateless token validation combined with stateful token tracking infrastructure. Employs cryptographically secure generation, SHA256 hashing, and FixedTimeEquals verification to mitigate timing attacks.

### Login Endpoint Implementation
- **Branch**: `feature/auth-05-login`
- **Completion Date**: 2026-06-25
- **Files Added**:
  - `src/Classivo.Application/Common/Interfaces/IApplicationDbContext.cs`
  - `src/Classivo.Application/Common/Authentication/Login/LoginCommand.cs`
  - `src/Classivo.Application/Common/Authentication/Login/LoginCommandValidator.cs`
  - `src/Classivo.Application/Common/Authentication/Login/LoginCommandHandler.cs`
  - `src/Classivo.Application/Common/Authentication/Login/LoginResponse.cs`
  - `src/Classivo.API/Controllers/ApiControllerBase.cs`
  - `src/Classivo.API/Controllers/AuthController.cs`
  - `tests/Classivo.Tests/Application/LoginCommandHandlerTests.cs`
  - `docs/Features/Authentication/Login.md`
  - `docs/Architecture/ADRs/ADR-AUTH-005-Login-Flow.md`
- **Files Modified**:
  - `src/Classivo.Application/Classivo.Application.csproj`
  - `src/Classivo.Persistence/ApplicationDbContext.cs`
  - `src/Classivo.API/Program.cs`
  - `tests/Classivo.Tests/Classivo.Tests.csproj`
- **Tests Added**:
  - `LoginCommandHandlerTests.cs` (7 unit tests covering input validation, successful login, failed attempts, account lockout, timing mitigation, and inactive users)
- **Notes**: Completed end-to-end user authentication with account lockout (15 minutes after 5 consecutive failures) and dummy hash timing mitigation for anti-enumeration.

### Logout Endpoint Implementation
- **Branch**: `feature/auth-07-logout`
- **Completion Date**: 2026-06-25
- **Files Added**:
  - `src/Classivo.Application/Authentication/Commands/Logout/LogoutCommand.cs`
  - `src/Classivo.Application/Authentication/Commands/Logout/LogoutCommandValidator.cs`
  - `src/Classivo.Application/Authentication/Commands/Logout/LogoutCommandHandler.cs`
  - `tests/Classivo.Tests/Application/LogoutCommandValidatorTests.cs`
  - `tests/Classivo.Tests/Application/LogoutCommandHandlerTests.cs`
  - `docs/Features/Authentication/Logout-Endpoint.md`
  - `docs/Architecture/ADRs/ADR-AUTH-007-Logout.md`
- **Files Modified**:
  - `src/Classivo.API/Controllers/AuthController.cs`
- **Tests Added**:
  - `LogoutCommandValidatorTests.cs` (3 tests)
  - `LogoutCommandHandlerTests.cs` (4 tests)
- **Notes**: Implemented strictly stateless and idempotent logout. Resolves the token hash, revokes if active (`IsRevoked = true`), and always returns `204 No Content`. The final test suite contains **103 passing tests**. See `ADR-AUTH-007-Logout.md` for architectural context.

### Auth Me Endpoint Implementation
- **Branch**: `feature/auth-08-auth-me`
- **Completion Date**: 2026-06-25
- **Files Added**:
  - `src/Classivo.Application/Authentication/Queries/GetCurrentUser/GetCurrentUserQuery.cs`
  - `src/Classivo.Application/Authentication/Queries/GetCurrentUser/CurrentUserResponse.cs`
  - `src/Classivo.Application/Authentication/Queries/GetCurrentUser/GetCurrentUserQueryHandler.cs`
  - `tests/Classivo.Tests/Application/GetCurrentUserQueryHandlerTests.cs`
  - `tests/Classivo.Tests/API/AuthControllerTests.cs`
  - `docs/Features/Authentication/Auth-Me.md`
  - `docs/Architecture/ADRs/ADR-AUTH-008-Auth-Me.md`
- **Files Modified**:
  - `src/Classivo.API/Controllers/AuthController.cs`
  - `src/Classivo.Application/Common/Results/Errors.cs`
- **Tests Added**:
  - `GetCurrentUserQueryHandlerTests.cs` (6 tests)
  - `AuthControllerTests.cs` (3 tests)
- **Notes**: Completed read-only endpoint returning live DB profile mapped from JWT UserId claim. The entire authentication suite now boasts **112 passing tests**. See `ADR-AUTH-008-Auth-Me.md` for the state resolution rationale.

## Architecture Decisions

### ADR-AUTH-001: Password Hashing Strategy
- **Decision**: Use standard ASP.NET Core `PasswordHasher<TUser>` via `Microsoft.Extensions.Identity.Core`.
- **Date**: 2026-06-24
- **Status**: Accepted
- **Summary**: Standardizes secure one-way salted PBKDF2 hashing without introducing full Identity database dependencies.

### ADR-AUTH-002: JWT Strategy
- **Decision**: Decided to use stateless JWTs containing only structural/role claims, while validating clock skew explicitly (`ClockSkewMinutes`) and signing algorithms (`SecurityAlgorithm`).
- **Date**: 2026-06-24
- **Status**: Accepted
- **Summary**: Centralizes token verification settings and prevents algorithm confusion, while maintaining isolation of authorization concern (permissions evaluated dynamically).

### ADR-AUTH-003: Current User Service
- **Decision**: Consolidate duplicate Domain and Application contracts into a single interface defined in the Application layer, with an Infrastructure implementation mapping JWT claims via `IHttpContextAccessor`.
- **Date**: 2026-06-24
- **Status**: Accepted
- **Summary**: Eliminates interface duplication and shields the business domain from direct HTTP context dependencies, while supporting dynamic tenant resolution and audit logging.

### ADR-AUTH-004: Refresh Token Strategy
- **Decision**: Issue long-lived (30-day) refresh tokens (64-byte entropy Base64Url) and store only their one-way SHA256 hashes (Base64Url) in the database. Verify tokens using constant-time comparison.
- **Date**: 2026-06-24
- **Status**: Accepted
- **Summary**: Secures user sessions against session hijacking in case of database leaks, while mitigating timing attacks and URL parameter formatting issues.

### ADR-AUTH-005: Login Flow and Security Strategy
- **Decision**: Authenticate users via MediatR + direct DbContext querying, enforce lockout after 5 consecutive failures, verify dummy hash for nonexistent emails, and return generic messages.
- **Date**: 2026-06-25
- **Status**: Accepted
- **Summary**: Implements brute-force and user enumeration countermeasures inside a clean architecture boundary using MediatR and controllers.

### ADR-AUTH-006: Refresh Flow and Rotation Strategy
- **Decision**: Issue a new refresh token on every valid use of the `/api/auth/refresh` endpoint and revoke the previous token. Generic errors are returned to prevent leaking token status. Token lifetime is hardcoded to 30 days temporarily until moved to configuration.
- **Date**: 2026-06-25
- **Status**: Accepted
- **Summary**: Implements continuous refresh token rotation and revocation for improved session security, preventing replay attacks.

## Security Decisions

### Password Strategy
- **Algorithm**: PBKDF2 with HMAC-SHA256, 128-bit salt, 256-bit subkey, 10,000 iterations (standard ASP.NET Core Identity V3 default, automatically upgradeable).
- **Password Policy**: Minimum 8 characters; must contain at least one uppercase letter, one lowercase letter, one digit, and one special character.

### JWT Strategy
- **Lifetime**: Short-lived access tokens (default: 15 minutes).
- **Audience/Issuer**: Configurable per environment.
- **Clock Skew**: 1 minute validation grace period.
- **Cryptographic Algorithm**: Configurable signing algorithm, defaults to HS256.
- **Token Structure**: Identity and multi-tenant structural claims only (no permissions).

### Refresh Token Strategy
- **Algorithm**: SHA256 one-way hashing of 64-byte entropy Base64Url refresh tokens.
- **Verification**: Constant-time comparison (`FixedTimeEquals`).
- **Storage**: Only token hashes stored in the database. Raw tokens are never persisted or logged.
- **Rotation**: On valid use, issue a new token pair and revoke the used refresh token (recording `IsRevoked`, `RevokedAt`, `ReplacedByTokenHash`, and `RevokedByIp`).

### MFA Strategy
- *Pending*

### Cookie Strategy
- *Pending*

## Pending Work

- [x] Implement `IPasswordHasher`
- [x] Implement `PasswordHasher` using `Microsoft.AspNetCore.Identity.PasswordHasher`
- [x] Add unit tests for `PasswordHasher`
- [x] Register password hashing service in `Classivo.Infrastructure/DependencyInjection`
- [x] Implement `IJwtTokenService`
- [x] Implement `JwtTokenService` using `System.IdentityModel.Tokens.Jwt`
- [x] Add unit tests for `JwtTokenService`
- [x] Register JWT service in `Classivo.Infrastructure/DependencyInjection`
- [x] Consolidate `ICurrentUserService` contracts and delete duplicate Domain interface
- [x] Implement `CurrentUserService` using `IHttpContextAccessor`
- [x] Add unit tests for `CurrentUserService`
- [x] Register current user service in `Classivo.Infrastructure/DependencyInjection`
- [x] Implement cryptographically secure `RefreshTokenService` with 64-byte entropy
- [x] Hash refresh tokens using SHA256 Base64Url before storage
- [x] Verify refresh tokens using constant-time `FixedTimeEquals`
- [x] Add unit tests for `RefreshTokenService`
- [x] Register refresh token service in `Classivo.Infrastructure/DependencyInjection`
- [x] Create application-level `IApplicationDbContext` query interface
- [x] Implement generic credentials error anti-enumeration
- [x] Integrate brute-force protection (lockout after 5 failed attempts for 15 minutes)
- [x] Implement `LogoutCommand`, `LogoutCommandValidator`, `LogoutCommandHandler`
- [x] Expose `POST /api/auth/logout` endpoint on AuthController
- [x] Add handler unit tests for Logout Idempotency
- [x] Draft ADR-AUTH-007-Logout.md
- [x] Document Logout-Endpoint.md
- [x] Implement `RefreshCommand`, `RefreshResponse`, `RefreshCommandValidator`, and `RefreshCommandHandler`
- [x] Enforce generic failure message `InvalidRefreshToken` for all invalid, expired, revoked tokens, and inactive/locked users
- [x] Generate new token pair and revoke previous token (rotation)
- [x] Expose `POST /api/auth/refresh` endpoint on AuthController
- [x] Add handler unit tests for Refresh Token Rotation, continuous refresh, and all invalid cases
- [x] Implement `GetCurrentUserQuery` and handler
- [x] Expose `GET /api/auth/me`
- [x] Add tests for `Auth Me`
- [x] Draft `ADR-AUTH-008-Auth-Me.md`
- [x] Document `Auth-Me.md`

## Branch History

| Sequence | Branch Name | Status | Merge Date | Author | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `feature/auth-01-password-hashing` | Completed | 2026-06-24 | Antigravity | Password Hashing Infrastructure |
| 2 | `feature/auth-02-jwt-service` | Completed | 2026-06-24 | Antigravity | JWT Service Infrastructure |
| 3 | `feature/auth-03-current-user` | Completed | 2026-06-24 | Antigravity | Current User Service Infrastructure |
| 4 | `feature/auth-04-refresh-token-service` | Completed | 2026-06-24 | Antigravity | Refresh Token Service Infrastructure |
| 5 | `feature/auth-05-login` | Completed | 2026-06-25 | Antigravity | Login Endpoint Implementation |
| 6 | `feature/auth-06-refresh` | Completed | 2026-06-25 | Antigravity | Refresh Endpoint Implementation |
| 7 | `feature/auth-07-logout` | Completed | 2026-06-25 | Antigravity | Logout Endpoint Implementation |
| 8 | `feature/auth-08-auth-me` | Completed | 2026-06-25 | Antigravity | Auth Me Endpoint Implementation |

## Technical Backlog

- [ ] **Refresh Token Configuration**: Move the hardcoded 30-day refresh token expiration to appsettings configuration during a future Authentication Hardening phase.
- [ ] **RevokedByIp**: Populate `RevokedByIp` during token revocation once IP extraction is available in the MediatR pipeline.


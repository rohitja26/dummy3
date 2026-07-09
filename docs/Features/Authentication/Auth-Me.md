# Auth Me Endpoint

The `Auth Me` endpoint provides a secure, read-only mechanism for authenticated clients to retrieve the current user's identity, authorization context, and live status.

## Purpose

Once a client authenticates (via Login or Refresh) and receives an Access Token, it needs a reliable way to resolve the user's profile. While the JWT contains claims, the `Auth Me` endpoint queries the live database to guarantee the frontend receives the absolute latest state (e.g., if roles changed or the user was deactivated).

## Endpoint Specification

**HTTP Request:**
`GET /api/auth/me`

**Authorization:**
Requires a valid `Bearer` token in the `Authorization` header.

## Responsibilities & Security

- **Strictly Read-Only:** This endpoint has zero side effects. It never updates counters, logs, or refresh tokens.
- **Live State Validation:** It evaluates the `IsActive` and `IsDeleted` flags directly from the database. If a user is deactivated by an admin, this endpoint immediately returns `401 Unauthorized`, even if the JWT itself is technically still valid for a few more minutes.
- **No Token Logic:** It explicitly ignores the `RefreshTokens` table.

## Expected Frontend Usage

The frontend should call this endpoint:
1. Upon initial application load (if a token exists in storage) to hydrate the user profile and permissions.
2. After a successful Login/Refresh, to populate the UI.
3. During major routing transitions, if a fresh profile validation is desired.

## Responses

### 200 OK
Returned when the user is authenticated and their account is active.

```json
{
    "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "email": "user@classivo.com",
    "tenantId": "c1f7a0b3-1f14-469b-8e10-4f59e9a4f612",
    "schoolId": null,
    "roles": ["Admin", "Teacher"],
    "isAuthenticated": true,
    "isActive": true
}
```

### 401 Unauthorized
Returned when:
- The Authorization header is missing or invalid.
- The token is expired or malformed.
- The user account was soft-deleted (`IsDeleted = true`).
- The user account was deactivated (`IsActive = false`).
- The user record no longer exists.

*Note: For security reasons, the API does not differentiate between an expired token and a disabled account; both return standard `401` errors.*

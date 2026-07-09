# Refresh Endpoint

**Path**: `POST /api/auth/refresh`
**Access**: Anonymous (Authentication is performed via the Refresh Token itself)

## Purpose
The Refresh Endpoint provides clients with a new Access Token and Refresh Token by submitting a valid, unexpired, and unrevoked Refresh Token.

## Security Controls
- **Refresh Token Rotation**: The endpoint implements refresh token rotation. Upon a successful refresh, the submitted refresh token is permanently revoked, and a newly generated refresh token is returned.
- **Replay Attack Prevention**: Since previous tokens are revoked, an intercepted old refresh token cannot be reused to spawn new sessions.
- **Information Leakage Prevention**: Any failure during the refresh process (invalid token, expired token, revoked token, user not found, user locked out) returns a generic `InvalidRefreshToken` error to avoid leaking token status or user account state.

## Request
```json
{
  "refreshToken": "...",
  "deviceInfo": "Optional device identifier string"
}
```

## Response (Success)
```json
{
  "accessToken": "ey...",
  "refreshToken": "...",
  "refreshTokenExpiresAt": "2026-07-25T17:00:00Z",
  "userId": "00000000-0000-0000-0000-000000000000",
  "email": "user@example.com",
  "tenantId": "00000000-0000-0000-0000-000000000000",
  "schoolId": null,
  "roles": ["Admin"]
}
```

## Error Responses
- **401 Unauthorized** (`Auth.InvalidRefreshToken`): Returned for any invalid request (e.g., empty token, malformed token, expired token, revoked token, non-existent user, inactive user, locked out user).

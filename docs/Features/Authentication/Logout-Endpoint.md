# Authentication: Logout Endpoint

## Overview

The `/api/auth/logout` endpoint is used to explicitly terminate an active session by permanently revoking the associated Refresh Token.

## Principles

*   **Idempotency:** Calling the endpoint multiple times with the same token yields the same result and always succeeds.
*   **Stateless Security:** The endpoint does not leak information regarding whether a token was active, already revoked, or never existed.

> **Note:** Access Tokens are **not** blacklisted. They remain valid until their natural expiration (typically 15 minutes). Logout exclusively prevents the issuance of *future* Access Tokens via the refresh flow.

## Endpoint

`POST /api/auth/logout`

### Request Payload

```json
{
  "refreshToken": "string"
}
```

| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `refreshToken` | string | Yes | The raw refresh token previously issued to the client. Max length: 500 chars. |

### Response

**Success Response**
- **Code:** `204 No Content`
- **Body:** *(Empty)*

**Failure Response**
- **Code:** `400 Bad Request` (Validation errors on the payload structure)

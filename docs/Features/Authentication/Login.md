# Login Endpoint

The Login Endpoint provides a secure endpoint for user authentication, issuing JWT access tokens and stateful refresh tokens while enforcing account lockout protection and anti-enumeration controls.

## Strategy & Approach

- **Unified Controller Endpoint**: Implements `POST /api/auth/login` via `AuthController` extending `ApiControllerBase`, marked with `[AllowAnonymous]`.
- **Decoupled Business Logic**: Uses MediatR pattern to delegate request processing to `LoginCommandHandler`.
- **Anti-Enumeration Protection**: Employs a generic error message (`Invalid email or password.`) and processes requests uniformly regardless of whether the email exists in the database.
- **Account Lockout Policy**: Tracks consecutive failed login attempts, locking the account temporarily for 15 minutes after 5 consecutive failures to mitigate brute-force attacks.

---

## Endpoint Details

### HTTP Request
- **Method**: `POST`
- **Path**: `/api/auth/login`
- **Headers**:
  - `Content-Type: application/json`
- **Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "SecurePassword123!"
  }
  ```

### HTTP Response (Success)
- **Status Code**: `200 OK`
- **Body**:
  ```json
  {
    "value": {
      "accessToken": "eyJhbGciOi...",
      "refreshToken": "x9aF8q...",
      "accessTokenExpiresAt": "2026-06-25T01:00:00Z"
    },
    "isSuccess": true,
    "error": {
      "code": "",
      "message": "",
      "type": 0
    },
    "isFailure": false
  }
  ```

### HTTP Response (Failure - Credentials / Lockout)
- **Status Code**: `400 Bad Request` or `401 Unauthorized` (depending on API design / validation envelope mapping)
- **Body**:
  ```json
  {
    "value": null,
    "isSuccess": false,
    "error": {
      "code": "Auth.InvalidCredentials",
      "message": "Invalid email or password."
    },
    "isFailure": true
  }
  ```

---

## Security Mitigations

### 1. Anti-Enumeration
To prevent attackers from scanning the API to determine if a specific email exists:
- If a user is not found, the handler performs a dummy password hash verification to consume CPU cycles and mimic the timing of a real user lookup.
- The returned error is always `Errors.Authentication.InvalidCredentials` (`Invalid email or password.`).

### 2. Brute-Force Protection (Account Lockout)
- Each consecutive failed login increments the user's `FailedLoginCount` in the database.
- Upon reaching **5 consecutive failures**, the account is locked:
  - `LockoutEndAt` is set to `DateTime.UtcNow.AddMinutes(15)`.
- If a user attempts to log in while `LockoutEndAt` is in the future, the handler immediately rejects the request with `Errors.Authentication.AccountLocked` without verifying credentials.
- On successful login, the `FailedLoginCount` and `LockoutEndAt` are reset to `0` and `null` respectively.

### 3. Session Persistence (Refresh Tokens)
- After verification, the system calls `IRefreshTokenService.GenerateRefreshToken()`.
- The raw refresh token is returned in the response, while only the SHA256 `TokenHash` is persisted in the `RefreshTokens` table.
- Raw refresh tokens are never stored, logged, or serialized to persistent storage.

---

## Component Architecture

```mermaid
sequenceDiagram
    Client->>AuthController: POST /api/auth/login
    AuthController->>MediatR: Send LoginCommand
    MediatR->>LoginCommandValidator: Validate inputs
    alt Validation Fails
        LoginCommandValidator-->>AuthController: ValidationErrors
        AuthController-->>Client: 400 Bad Request (Errors)
    end
    LoginCommandValidator-->>LoginCommandHandler: Valid Command
    LoginCommandHandler->>IApplicationDbContext: Query User by Email
    alt User Not Found
        LoginCommandHandler->>IPasswordHasher: Dummy Password Check (Timing match)
        LoginCommandHandler-->>AuthController: Fail: Invalid Credentials
    end
    alt User Account Locked
        LoginCommandHandler-->>AuthController: Fail: Account Locked
    end
    LoginCommandHandler->>IPasswordHasher: Verify Password
    alt Password Incorrect
        LoginCommandHandler->>IApplicationDbContext: Increment FailedLoginCount & Lockout if needed
        LoginCommandHandler-->>AuthController: Fail: Invalid Credentials
    alt Password Correct
        LoginCommandHandler->>IApplicationDbContext: Reset FailedLoginCount & Lockout
        LoginCommandHandler->>IJwtTokenService: Generate JWT Access Token
        LoginCommandHandler->>IRefreshTokenService: Generate Refresh Token
        LoginCommandHandler->>IApplicationDbContext: Save RefreshToken Entity (Hash only)
        LoginCommandHandler-->>AuthController: Success: Access & Refresh Tokens
    end
    AuthController-->>Client: 200 OK (Token Response)
```

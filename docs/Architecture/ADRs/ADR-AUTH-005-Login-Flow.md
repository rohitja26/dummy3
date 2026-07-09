# ADR-AUTH-005: Login Flow and Security Strategy

## Status
Accepted

## Context
In Classivo, the login endpoint (`POST /api/auth/login`) is the primary entry point for user sessions. As such, it is highly targeted by brute-force, credential stuffing, and user enumeration attacks. 

We need to implement a secure, architectural-compliant login flow that:
1. Prevents attackers from identifying valid usernames/emails (anti-enumeration).
2. Prevents rapid automated password guessing (brute-force lockout).
3. Safely issues access and refresh tokens.
4. Complies with Classivo's architectural boundaries (no EF Core leakages outside handlers, avoiding unnecessary repository bloating).

## Alternatives Considered

### 1. Repository vs Direct DbContext Abstraction (`IApplicationDbContext`)
- **Alternative 1A (Repository Pattern)**: Wrap EF Core operations in repositories. While keeping handlers independent of EF Core, it introduces significant boilerplate and repository bloat for simple queries.
- **Alternative 1B (IApplicationDbContext)**: Implement a lightweight application-level database interface. Handlers query EF Core sets directly, but the Application layer remains agnostic of the actual persistence infrastructure (SQLite/PostgreSQL). We decided to proceed with **Alternative 1B** to avoid repository bloat, while keeping EF-specific queries restricted to handler logic.

### 2. User Enumeration Countermeasures
- **Alternative 2A (Immediate Exit on User Not Found)**: Return a failure as soon as the email is not found. This leaks timing data because searching a user and verifying a PBKDF2 password hash (which is computationally expensive) takes much longer than a simple database check. Attackers can verify if an email exists by measuring response times.
- **Alternative 2B (Dummy Password Verification)**: If the user is not found, verify a dummy hash to consume similar execution time before returning a generic error. We chose **Alternative 2B**.

### 3. Account Lockout Policies
- **Alternative 3A (No Lockout)**: Rely purely on network-level rate limiting. However, distributed brute force can bypass simple IP rate limiting.
- **Alternative 3B (Lockout in Database)**: Track consecutive login failures on the User entity (`FailedLoginCount` and `LockoutEndAt`). Temporarily lock accounts for 15 minutes after 5 consecutive failures. We chose **Alternative 3B**.

## Decision
We decided to:
1. Query users directly via the Application layer using `IApplicationDbContext`.
2. Return a generic error message `Invalid email or password.` for any authentication failure.
3. Lock accounts for 15 minutes upon reaching 5 consecutive failed login attempts.
4. Execute a dummy password check if a user is not found to prevent timing-based user enumeration.
5. Generate access and refresh tokens upon successful authentication, persisting only the refresh token's hash.

## Reasoning
- **Data Privacy**: Anti-enumeration mitigates user harvesting.
- **Brute Force Protection**: Account lockout secures weak user passwords against automated dictionary attacks.
- **Timing Uniformity**: Dummy password hashing balances the CPU execution time between existing and non-existing user authentication requests.
- **Architectural Pragmatism**: Adopting `IApplicationDbContext` strikes the right balance between clean architecture and code maintainability, avoiding heavy abstractions.

## Security Implications
- Attackers cannot easily enumerate user accounts or brute-force passwords.
- Compromised databases do not expose raw refresh tokens, as only SHA256 hashes are persisted.

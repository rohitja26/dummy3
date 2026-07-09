# ADR-AUTH-004: Refresh Token Strategy

## Status
Accepted

## Context
In Classivo, access tokens are designed to be short-lived (e.g. 15 minutes) to limit the impact of token interception. However, forcing users to re-authenticate with credentials every 15 minutes is a poor user experience. 

We need a way to issue long-lived refresh tokens (e.g. 30 days) to retrieve new access tokens. Because refresh tokens are long-lived and represent full user credentials, we must ensure they are generated, stored, and validated securely. Storing raw tokens in the database exposes users to session hijacking if the database is compromised.

## Alternatives Considered

1. **Store Raw Refresh Tokens in Database**
   - *Pros*: Simple query logic; easy lookup by token string.
   - *Cons*: High security risk. A database breach instantly exposes all active user sessions, allowing attackers to hijack accounts until tokens expire.

2. **Store Reversible Encrypted Tokens in Database**
   - *Pros*: Can recover the token on the server if needed.
   - *Cons*: Requires managing encryption keys. If the keys are compromised alongside the database, the protection is lost.

3. **Store Deterministic One-Way Hashes (SHA256) of Refresh Tokens**
   - *Pros*: Industry standard. Even if the database is leaked, an attacker cannot reverse the hash to obtain the raw token. Cryptographically secure random tokens (64 bytes) provide sufficient entropy to make brute-force attacks on SHA256 hashes computationally impossible.
   - *Cons*: Cannot look up records by the raw token directly without matching the computed hash.

## Decision
We decided to adopt **Alternative 3**: Issue long-lived (30-day) stateful refresh tokens using cryptographically secure 64-byte random sequences encoded in Base64Url, and store only their one-way SHA256 hashes (also Base64Url-encoded) in the database. 

During validation, the incoming token is hashed and compared to the database hash using constant-time comparison (`CryptographicOperations.FixedTimeEquals`) to prevent timing side-channel attacks.

## Reasoning
- **Defense in Depth**: If the database is compromised, the attacker only acquires hashes. Because 64 bytes of entropy generates a massive search space ($2^{512}$), rainbow tables or brute-force attacks are completely ineffective.
- **Timing Attack Mitigation**: Using constant-time string/byte comparisons prevents attackers from measuring execution duration differences to deduce character matches in token hashes.
- **Base64Url Safety**: Eliminates special characters (`+`, `/`, `=`) that interfere with serialization in URL parameters, headers, or cookies.
- **Unified Result Type**: Returning both `Token` and `TokenHash` via `RefreshTokenResult` encapsulates generation and hashing steps into a single atomic operation for downstream consumers.

## Security Implications
- Raw tokens exist in memory only during generation and inside the API response sent to the client. They are never logged, stored, or exposed.
- Hashing is one-way, meaning tokens cannot be reconstructed or leaked from the database.
- Scoped lifetime registration ensures thread safety and isolation per request.

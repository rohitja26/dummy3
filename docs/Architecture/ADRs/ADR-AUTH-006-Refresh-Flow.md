# ADR-AUTH-006: Refresh Flow and Rotation Strategy

## Status
Accepted

## Context
After a user successfully authenticates via the `/api/auth/login` endpoint (ADR-AUTH-005), they are issued a short-lived Access Token and a long-lived Refresh Token. When the Access Token expires, the client must be able to securely obtain a new Access Token without requiring the user to re-enter their credentials.

This introduces security risks, primarily replay attacks, if a Refresh Token is compromised. We must implement a strategy to detect and mitigate compromised refresh tokens while maintaining a good user experience.

## Decision
1. **Refresh Token Rotation**: On every valid use of the `/api/auth/refresh` endpoint, we will issue a new Access Token *and* a new Refresh Token.
2. **Revocation Strategy**: The submitted Refresh Token will be marked as revoked (`IsRevoked = true`), tracking the revocation time (`RevokedAt`), the token hash that replaced it (`ReplacedByTokenHash`), and the request IP if available (`RevokedByIp`). 
3. **Generic Errors**: Any failure to refresh (e.g., token not found, token expired, token revoked, user inactive, user deleted, user locked out) will result in a generic `InvalidRefreshToken` response (401 Unauthorized).
4. **Token Lifetime**: The refresh token lifetime will continue to use the current implementation (30 days from creation). Moving this to configuration is deferred to the Authentication Hardening phase (tracked in technical backlog).

## Consequences
### Positive
- **Improved Security**: Refresh Token Rotation limits the window of opportunity for an attacker if a token is compromised.
- **Leakage Prevention**: Generic error messages prevent attackers from enumerating valid token hashes or determining account statuses.

### Negative
- **Increased Database Writes**: Every successful refresh requires a database update to revoke the old token and an insert for the new token.
- **Client Complexity**: Clients must safely store and replace the refresh token after every call. Concurrency issues (e.g., multiple tabs refreshing simultaneously) may result in valid sessions being incorrectly terminated if not handled properly by the client, though this is a standard trade-off.

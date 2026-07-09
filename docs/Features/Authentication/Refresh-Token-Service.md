# Refresh Token Service

The Refresh Token Service provides the cryptographic infrastructure to generate, hash, and verify refresh tokens in a secure, multi-tenant manner.

## Strategy & Approach

- **Short-Lived Access Tokens (15 minutes)**: Exposes request access credentials.
- **Long-Lived Refresh Tokens (30 days)**: Allows clients to obtain new access tokens silently without prompting for user credentials.
- **Stateless Access / Stateful Refresh**: While JWT access tokens are stateless and validated in memory, refresh tokens are tracked statefully in the database to allow rotation, revocation, and device tracking.

---

## Token Properties & Flow

### Generation (64-byte Entropy)
- Calls `IRefreshTokenService.GenerateRefreshToken()`.
- Generates **64 cryptographically secure random bytes** using `RandomNumberGenerator.GetBytes(64)`.
- Encodes the bytes in **Base64Url** format (yielding an 86-character string).
- Immediately computes the SHA256 hash of this string (also Base64Url encoded, yielding a 43-character string).
- Returns a `RefreshTokenResult` containing both the raw `Token` (sent to client) and the `TokenHash` (stored in DB).

### Storage Security (No Raw Storage)
- **Only** `RefreshTokenResult.TokenHash` is stored in the database.
- The raw `Token` is sent back to the client (e.g. in a secure, HttpOnly, SameSite=Strict cookie) and discarded from server memory.
- If a database breach occurs, attackers cannot reconstruct raw tokens from the stored SHA256 hashes.

### Constant-Time Verification
- When the client requests a token refresh, they send the raw token.
- The service calls `VerifyRefreshToken(token, tokenHash)`.
- It hashes the incoming token and compares it to the stored hash using `CryptographicOperations.FixedTimeEquals`.
- This constant-time comparison prevents side-channel timing attacks from determining differences in hash characters.

---

## Lifecycle States

### Rotation Strategy
When a client refreshes their token:
1. The old refresh token is verified.
2. A new access token and a **new refresh token** are generated.
3. The old token record in the database is marked as revoked (`IsRevoked = true`, `RevokedAt = DateTime.UtcNow`) and its `ReplacedByTokenHash` is populated with the new token's hash.
4. The new token is saved as active.
5. If an old, already-rotated token is ever re-sent (reuse detection), the server detects that the token was replaced, revokes the entire family of tokens associated with that chain, and requires re-authentication.

### Revocation Strategy
Tokens can be revoked immediately:
- Setting `IsRevoked = true`, `RevokedAt = DateTime.UtcNow`, and capturing the `RevokedByIp`.
- Revoked tokens are immediately rejected by verification.

### Device Tracking
- The `DeviceInfo` field on the database entity records the user agent, client, or device information during generation to audit active user sessions.

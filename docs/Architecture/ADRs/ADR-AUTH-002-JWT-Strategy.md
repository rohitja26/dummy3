# ADR-AUTH-002: JWT Strategy

## Status
Accepted

## Context
In Classivo, a multi-tenant school management SaaS platform, we need to design a token-based authentication mechanism. Since the system is stateless and supports scaling, JSON Web Tokens (JWT) are the ideal choice. We need to decide which claims to include in the token payload, how to handle validation options such as clock skew, and how to configure signing algorithms to keep the architecture secure and future-proof.

## Alternatives Considered

1. **Include All User Permissions in the JWT**
   - *Pros*: Completely stateless; the authorization layer does not need to query database/cache on every request.
   - *Cons*: Tokens become very large, increasing network overhead. Furthermore, permission changes would not take effect until the JWT expires, preventing immediate revocation of permissions.

2. **Include Only Structural and Role Claims, Resolving Permissions Separately**
   - *Pros*: Keeps the JWT small and stable. Since roles change less frequently than permissions, this remains secure. Permissions can be resolved dynamically at the Authorization layer from roles (cached or fetched per request), enabling immediate revocation.
   - *Cons*: Requires a lookup of permissions on the backend for requests that require authorization.

3. **Hardcode HMAC-SHA256 (HS256) and Default Validation Clock Skew**
   - *Pros*: Simple, no extra configuration needed.
   - *Cons*: Hard to update if we migrate to public/private key cryptography (like RS256/ES256) in the future. Also, relying on default validation clock skew (typically 5 minutes in ASP.NET Core) can lead to tokens being valid longer than intended, posing a security risk.

## Decision
We decided to adopt **Alternative 2** (including only structural and identity claims: `UserId`, `Email`, `TenantId`, `SchoolId`, and standard roles claims, excluding individual permissions) combined with configurable clock skew validation (`ClockSkewMinutes`) and security algorithms (`SecurityAlgorithm`).

## Reasoning
- **Separation of Concerns**: Authentication answers "Who are you?", which is embedded in the JWT. Authorization answers "What are you allowed to do?", which is resolved at runtime.
- **Immediate Revocation**: By loading permissions server-side, permission modifications or account disablements take effect immediately instead of waiting for token expiration.
- **Clock Skew Control**: Configuring `ClockSkewMinutes` (default: 1 minute) provides explicit control over the validation window, preventing server/client synchronization discrepancies while minimizing the vulnerability window of expired tokens.
- **Future-Proofing**: Exposing `SecurityAlgorithm` in configuration ensures we can migrate to other algorithms (e.g. RS256) by updating settings without refactoring the core `JwtTokenService` implementation.
- **Mitigating Algorithm Confusion**: The validation logic explicitly verifies that the incoming token was signed with the exact algorithm configured (`SecurityAlgorithm`), preventing attacks where a token is forged using a different signature type.

## Security Implications
- Secret keys must be kept secure. For development, a placeholder is used; in production, keys must be loaded from secure vaults (e.g., Azure Key Vault).
- Tokens will exclude permissions, preventing client-side inspection of internal permission listings from the token itself.
- Expiration (`ExpiryMinutes`) is set short (default: 15 minutes) to reduce the window of opportunity if a token is intercepted.

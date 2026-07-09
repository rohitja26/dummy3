# ADR-AUTH-007: Logout Flow and Idempotency

## Status
Accepted

## Context
The Authentication module requires a mechanism for users to terminate their active sessions. Since our authentication strategy utilizes long-lived Refresh Tokens coupled with short-lived JWT Access Tokens, "logging out" effectively means revoking the active Refresh Token so it can no longer be exchanged for new access.

We needed to determine the expected behavior of the logout endpoint, specifically regarding error handling, global session management, and response structures.

## Decision
We decided to implement the Logout endpoint with the following characteristics:

1. **Strict Revocation Target:** Logout revokes *only* the supplied Refresh Token. We are explicitly *not* implementing "global logout" (revoking all tokens for a user) at this phase.
2. **Stateless and Local:** We will not implement JWT blacklisting. Access Tokens will remain valid until their expiration (which is short-lived).
3. **Idempotency:** The endpoint will return a consistent success response (`204 No Content`) regardless of whether the token exists, is valid, or is already revoked.
4. **Minimal Error Leakage:** The endpoint will not confirm or deny the validity of a submitted refresh token, preventing enumeration or timing attacks.

## Consequences
**Positive:**
- The implementation is extremely lightweight and fast.
- Client implementation is simplified; clients can blindly fire a logout request and clear their local storage without worrying about server-side error states.
- Enhanced security by not leaking token state.

**Negative:**
- Access Tokens cannot be preemptively invalidated. A compromised Access Token will remain valid for its remaining short lifetime even after logout is called.
- Does not currently support revoking sessions across multiple devices simultaneously (deferred to future milestones).

# ADR-AUTH-008: Auth Me Endpoint and State Resolution Strategy

## Context
The system issues stateless, short-lived JWTs (typically 15 minutes) that contain structural tenant and role context. The frontend requires a standardized way to retrieve the current user's profile and evaluate whether the session is still active according to the backend.

A key architectural question arises: Should the `/api/auth/me` endpoint trust the claims encoded inside the JWT directly, or should it query the database using the subject (`UserId`) claim to resolve the live profile?

## Decision
We decided that the **Auth Me** endpoint must resolve the user's latest state by directly querying the `IApplicationDbContext`, rather than trusting mutable JWT claims (such as `IsActive` or `IsDeleted`).

The endpoint will:
1. Ensure `ICurrentUserService.IsAuthenticated` is true and `UserId` exists.
2. Query the database using the extracted `UserId`.
3. Explicitly verify the live flags (`IsDeleted`, `IsActive`).
4. Return `401 Unauthorized` if the user is disabled or soft-deleted, even if the JWT itself hasn't expired yet.
5. Guarantee read-only execution (zero side-effects or token rotations).

## Rationale
- **Security Trumps Latency**: If an administrator disables a user, their active JWT remains cryptographically valid until expiration. By querying the database, the Auth Me endpoint immediately reflects the disabled state, allowing the frontend to forcefully boot the user to the login screen.
- **Data Freshness**: Profile changes (like role adjustments or email updates) are reflected immediately in the frontend without requiring a new login or token refresh.
- **Clean CQRS Boundaries**: The endpoint functions strictly as a MediatR `IQuery`, ensuring it has no side effects (such as updating login counters or modifying refresh tokens), which simplifies testing and auditing.

## Consequences
- Requires a database query on every `/api/auth/me` request, adding marginal latency compared to a pure stateless decoding. (Acceptable given the small payload and the fact this endpoint isn't called on every single navigation).
- The frontend is encouraged to call `/api/auth/me` on application startup and major routing boundaries to hydrate state and catch unexpected revocations early.

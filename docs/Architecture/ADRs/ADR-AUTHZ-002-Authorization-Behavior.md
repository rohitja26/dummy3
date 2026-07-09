# ADR-AUTHZ-002: Authorization Pipeline Behavior

## Status
Accepted

## Context
The application needs a consistent, reliable mechanism to enforce authorization rules on incoming requests. We must ensure that only authenticated and authorized users can execute specific commands and queries. 
Currently, the `IPermissionService` handles the resolution of effective permissions, but we need an enforcement layer to compare required permissions against effective permissions.

## Decision
We chose to implement authorization as a **MediatR Pipeline Behavior** (`AuthorizationBehavior`) rather than relying on ASP.NET Core Action Filters, Controllers, or repeating the logic inside individual handlers.

- **Pipeline Position**: `AuthorizationBehavior` executes after `LoggingBehavior` and `PerformanceBehavior`, but before `ValidationBehavior`. 

## Consequences
### Benefits
- **Centralized Enforcement**: All CQRS requests pass through MediatR, making it impossible to bypass authorization checks when calling the handler directly or from a different entry point (e.g., background jobs or a message bus).
- **Reduced Duplication**: Developers do not have to write permission checks inside every handler. They simply implement `IAuthorizableRequest` and define the required permissions.
- **Security**: Running authorization before validation prevents malicious actors from probing our validation logic or triggering potentially expensive validations if they lack access.
- **CQRS Consistency**: The approach aligns perfectly with our CQRS architecture and existing MediatR pipeline.
- **Easier Testing**: The behavior can be tested in isolation to verify edge cases (e.g., missing permissions, duplicate permissions, anonymous users) without setting up the entire ASP.NET Core MVC pipeline.

### Drawbacks
- Adds a small amount of reflection overhead when checking if the request implements `IAuthorizableRequest`.
- Requires reflection to instantiate generic `Result<T>` error responses. Since the behavior operates on a generic `TResponse` constrained only to `Result`, the runtime type of `TValue` is not known at compile time. Therefore, we dynamically invoke `Result<T>.Failure(Error)` using reflection. This is standard practice in generic MediatR pipelines and the performance impact is negligible compared to the network or database latency.

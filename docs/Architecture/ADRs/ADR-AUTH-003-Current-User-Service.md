# ADR-AUTH-003: Current User Service

## Status
Accepted

## Context
In Classivo (a multi-tenant SaaS application), multiple layers (specifically the Application layer for command/query execution and the Persistence layer for database auditing and dynamic tenant isolation) need access to properties of the current user session (such as `UserId`, `Email`, `TenantId`, `SchoolId`, and standard roles).

Directly referencing ASP.NET Core's `HttpContext` in these layers violates Clean/Onion Architecture principles, introduces coupling with the web host framework, and makes unit testing more complex. We need an abstraction to encapsulate session resolution.

Furthermore, duplicate definitions of `ICurrentUserService` existed in both `Domain` and `Application` namespaces, which added redundancy and architectural confusion.

## Alternatives Considered

1. **Retain Dual Interfaces (`Domain` and `Application`)**
   - *Pros*: Completely decouples Domain and Application layers.
   - *Cons*: High overhead of maintaining duplicate contracts. Code mapping becomes redundant, and DI registration requires linking both.

2. **Access HttpContext Directly in Controllers and Pass Parameters Down**
   - *Pros*: Simple, no extra abstractions.
   - *Cons*: Forces developers to manually pass user/tenant parameters through every command, query, and repository method, cluttering business signatures and increasing the risk of developer error (missing tenant checks).

3. **Single Unified Application Interface**
   - *Pros*: One unified source of truth defined in the Application layer. Since the Persistence project already references the Application project, it can easily inject the Application-layer contract for query filtering and audit stamping. No duplicate interfaces are required.
   - *Cons*: Requires Persistence to reference the Application contract, which it already does.

## Decision
We decided to adopt **Alternative 3**: Consolidate user context resolution into a single unified `ICurrentUserService` interface defined in the Application layer (`Classivo.Application.Common.Interfaces.ICurrentUserService`), implemented in the Infrastructure layer, and consumed by Application and Persistence components alike.

We decided to delete the duplicate `Classivo.Domain.Common.ICurrentUserService` interface since the Domain layer itself does not consume the interface, and any future domain-level requirements can be passed as parameters or handled via domain service interfaces.

## Reasoning
- **Consolidated Abstraction**: Eliminates interface duplication, simplifying code maintenance and dependency injection registration.
- **Onion Architecture Compliance**: Business logic and database filtering remain decoupled from HTTP/Web dependencies. The interface is defined inside the Core (Application) layer, and the web-dependent implementation resides in the outer (Infrastructure) layer.
- **Encapsulated Multi-Tenancy**: The interface exposes `TenantId`, `SchoolId`, and `IsSchoolScoped` (automatically derived as `SchoolId.HasValue`), which is used by EF Core query filters to enforce tenant isolation transparently.
- **Testing Flexibility**: Unit and integration tests can easily provide mock or fake implementations of the service (such as `TestCurrentUserService`) without having to spin up full web contexts or mock ASP.NET Core HTTP pipelines.

## Security Implications
- The service is registered as a **Scoped** dependency, ensuring that user session context is resolved once per HTTP request and cannot leak between concurrent requests.
- Anonymous/unauthenticated requests and malformed claims are handled gracefully, returning safe default values (`null` / `false` / empty collections) instead of throwing runtime exceptions, which prevents denial-of-service or crash vulnerability vectors.

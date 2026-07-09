# Technical Debt Register

This document tracks identified technical debt, deferred structural optimizations, and environmental constraints discovered during the Foundation phase.

| Item | Description | Reason for Deferral | Recommended Milestone | Priority |
|---|---|---|---|---|
| **Configurable JWT Lifetime** | Move the hardcoded `ExpiresInMinutes` (currently 60) for JWT tokens to `appsettings.json`. | Hardcoding sufficed for MVP testing. | Pre-Production Configs | Medium |
| **Configurable Refresh Token Lifetime** | Move the refresh token duration (currently 7 days) to configuration. | Simplified initial Identity integration. | Pre-Production Configs | Medium |
| **`RevokedByIp` Support** | Capture client IP strings during token revocation within the `RefreshToken` entity. | Deferred until IP resolution strategies are stable behind load balancers. | Security Hardening | Low |
| **SQL Server Integration Tests** | Ensure a localized database instance or Docker environment exists to allow integration suites to pass reliably. | Focused entirely on Application & Domain logic passing. | Pre-Production CI/CD | High |
| **Distributed Cache Invalidation** | Move `NavigationMenu` caching away from isolated `IMemoryCache` (5-minute TTL) to Redis with pub/sub invalidation triggers upon permission updates. | Overkill for a singular instance MVP. | Scalability Phase | Medium |
| **Optimistic Concurrency** | Introduce `RowVersion` columns to core entities to prevent lost updates via concurrent editing. | Foundation objects (menus/permissions) are rarely edited concurrently. | Core Business Modules | High |
| ~~**Pagination/Filtering/Sorting**~~ | ~~Introduce standardized grid query wrappers `PagedResponse<T>` and `FilterRequest` objects.~~ | ~~Foundation phase primarily handled singular operations or full static lists.~~ | ~~Core Business Modules~~ | ~~High~~ (Completed in v1.1) |
| **Audit Logging Infrastructure** | Intercept commands via a MediatR behavior to drop full DTO JSON states into an audit table before execution. | Too heavy for MVP structural builds. | Security Hardening | Low |

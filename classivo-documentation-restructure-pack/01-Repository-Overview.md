# Repository Overview

## Purpose

Classivo Backend is a .NET 8 ASP.NET Core Web API backend for a multi-tenant school management ERP. The codebase follows Clean Architecture with CQRS, Entity Framework Core, MediatR, FluentValidation, xUnit tests, and permission-based authorization.

## Primary Code Areas

| Area | Role |
|---|---|
| src/Classivo.Domain | Domain entities, enums, events, and base entity abstractions. |
| src/Classivo.Application | CQRS commands/queries, validators, DTOs, behaviors, application contracts. |
| src/Classivo.Persistence | EF Core DbContext, configurations, migrations, persistence transactions. |
| src/Classivo.Infrastructure | Implementations for auth, current user, permissions, storage, and infrastructure services. |
| src/Classivo.API | Controllers, middleware, Swagger/API surface, app startup. |
| 	ests/Classivo.Tests | Unit, application, API, feature, and architecture tests. |
| docker | Local infrastructure such as SQL Server compose files. |

## Documentation Areas

| Area | Recommendation |
|---|---|
| context | Treat as long-term source-of-truth documentation. Keep concise indexes. |
| docs/Architecture/ADRs | Keep. ADRs are valuable because they explain why decisions were made. |
| docs/Features | Keep current feature references, but remove duplicated trackers after signoff. |
| docs/Foundation | Keep current guides and debt register; archive historical reports. |
| development/Templates | Replace feature-specific copies with generic templates. |
| development/Features | Archive completed execution records after extracting reusable patterns. |
| development/Patterns, Standards, Quality-Gates, Workflows | Keep only if actively used; otherwise consolidate into a shorter engineering handbook. |

## Operating Principles To Preserve

- Clean Architecture layer boundaries.
- CQRS request/handler organization.
- Result pattern for expected failures.
- Permission-based authorization instead of role-specific business checks.
- Multi-tenant and school isolation.
- EF Core configuration per entity.
- Soft delete for recoverable business records.
- Auditable mutations for sensitive or business-critical data.


# Classivo School Management System - Backend

Classivo is a production-grade, multi-tenant SaaS School Management System (SMS) ERP designed for independent schools to run their day-to-day academic and administrative operations. 

This repository contains the backend codebase built with .NET 8, following Clean Architecture and CQRS principles.

Primary architectural decisions, system guidelines, and the future development roadmap are governed by the [ERP Master Blueprint](file:///d:/Classivo/Classivo-Backend/ERP-Master-Blueprint.md).

---

## 1. Technology Stack

* **Runtime**: .NET 8 (C# 12)
* **Framework**: ASP.NET Core Web API
* **Architecture**: Clean Architecture (Domain, Application, Infrastructure, Persistence, API)
* **Data Flow**: CQRS using MediatR
* **ORM**: Entity Framework Core 8
* **Database**: SQL Server (Production) / SQLite (Integration Tests)
* **Validation**: FluentValidation
* **Testing**: xUnit, NSubstitute, FluentAssertions, NetArchTest.Rules (for architecture validation)
* **Local Development**: Docker Compose with SQL Server container

---

## 2. Architecture & Design Principles

* **Multi-Tenancy**: Shared-database, shared-schema isolation enforced at the database level via EF Core Global Query Filters (`WHERE SchoolId = @CurrentSchoolId`). Tenant context is resolved from the hostname subdomain of incoming requests.
* **Permission-Based Access Control (PBAC)**: Granular permission checking (`Resource.Action`) enforced in the MediatR request pipeline via the `PermissionAuthorizationBehavior` interceptor. Role assignments are stored in the database.
* **Audit Logging**: Structured, immutable, and insert-only audit log interceptor capturing all state changes. Run asynchronously post-commit.
* **Result Pattern**: Uniform error handling using `Result` and `Result<T>` envelopes. Exceptions are reserved for unexpected runtime faults and caught by global middleware.
* **Soft Deletion**: Applied to all primary business entities via the `IsDeleted` flag and enforced automatically through Global Query Filters.

---

## 3. Project & Solution Structure

The Visual Studio Solution `Classivo.sln` is organized into the following layers:

```
src/
  ├── Classivo.Domain/            # Pure domain layer (Entities, Value Objects, Domain Events)
  ├── Classivo.Application/       # Core business logic (Commands, Queries, Validators, Interfaces)
  ├── Classivo.Persistence/       # Database access (DbContext, Entity Configs, Migrations)
  ├── Classivo.Infrastructure/    # External adapters (JWT Token Generator, CurrentUserService, Email Provider)
  └── Classivo.API/               # Presentation layer (Controllers, Middleware, Swagger Setup)
tests/
  └── Classivo.Tests/             # Unit, integration, and architecture rules validation tests
docker/
  ├── .env                        # Local compose environment variables
  └── docker-compose.yml          # Local SQL Server setup
```

---

## 4. Getting Started

### 4.1 Prerequisites
* [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
* [Docker Desktop](https://www.docker.com/products/docker-desktop/) (for local SQL Server)
* Visual Studio 2022 or Rider / VS Code with C# Dev Kit

### 4.2 Local Environment Setup

1. Clone the repository and navigate to the root directory.
2. Initialize local environment variables for the database:
   Create a copy of `docker/.env.example` as `docker/.env` and configure your `SA_PASSWORD`.
3. Start the local database container:
   ```bash
   docker-compose -f docker/docker-compose.yml up -d
   ```
4. Verify the database is running:
   ```bash
   docker ps
   ```

### 4.3 Running the API

1. Navigate to the API project folder:
   ```bash
   cd src/Classivo.API
   ```
2. Run the application:
   ```bash
   dotnet run
   ```
3. Access Swagger documentation at `https://localhost:7142/swagger` (or the port specified on startup).

### 4.4 Database Migrations

To add a new migration from the repository root:
```bash
dotnet ef migrations add <MigrationName> --project src/Classivo.Persistence --startup-project src/Classivo.API
```

To update the database:
```bash
dotnet ef database update --project src/Classivo.Persistence --startup-project src/Classivo.API
```

### 4.5 Running Tests

Run the complete test suite (unit, integration, and architecture tests):
```bash
dotnet test
```

---

## 5. Branch & Merge Strategy

Development follows the branching strategy detailed in the ERP Master Blueprint:
* `develop`: Integration branch. All features target `develop`.
* `staging`: Pre-production release validation slot.
* `main`: Production release branch. Semantically tagged (e.g. `v1.1.0`).
* `feature/[module-name]`: Single module feature branches. Must follow the **Single Module Implementation Cycle** sequentially.

---

## 6. Documentation Index

All architectural and feature specifications are kept in the `/docs` folder:
* **Primary Reference**: [ERP Master Blueprint](file:///d:/Classivo/Classivo-Backend/ERP-Master-Blueprint.md)
* **Architecture Index**: [Architecture-Index.md](file:///d:/Classivo/Classivo-Backend/docs/Foundation/Architecture-Index.md)
* **Business Module Guide**: [Business-Module-Implementation-Guide.md](file:///d:/Classivo/Classivo-Backend/docs/Foundation/Business-Module-Implementation-Guide.md)
* **Technical Debt Register**: [Technical-Debt-Register.md](file:///d:/Classivo/Classivo-Backend/docs/Foundation/Technical-Debt-Register.md)

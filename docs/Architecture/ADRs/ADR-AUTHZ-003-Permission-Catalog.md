# ADR-AUTHZ-003: Centralized Permission Catalog

**Status**: Approved  
**Date**: 2026-06-26  

## Context

The system relies on Permission-Based Access Control (PBAC). Authorization checks run in the MediatR pipeline using attributes (e.g., `[RequiresPermission("Student.Create")]`), and potentially within business logic.

Initially, these permissions were defined as hardcoded strings. Hardcoding strings presents several risks:
- **Typos**: A misspelling in an attribute (`"Students.Create"` instead of `"Student.Create"`) compiles successfully but fails silently or denies access at runtime.
- **Discoverability**: Developers do not have an easily accessible list of all system permissions inside the IDE.
- **Maintenance**: Refactoring or renaming a permission requires a global text search and replace.
- **Synchronization**: It is difficult to guarantee that the permissions used in the application layer exactly match the permissions seeded in the database.

## Decision

We have introduced a centralized `PermissionCodes` class containing strongly typed `const string` definitions for every permission, grouped by resource.

Additionally, we introduced a `PermissionCatalog` that uses static reflection to aggregate all defined permissions into an immutable `IReadOnlyCollection<string>`. This catalog is verified by unit tests against the database seed (`SystemPermissions`) to guarantee synchronization.

## Rationale

- **Compile-Time Safety**: Using `PermissionCodes.Student.Create` guarantees that the permission string exists and is spelled correctly.
- **Performance**: The reflection used by `PermissionCatalog` occurs only once during static initialization and is cached. There is no performance penalty during standard request execution.
- **Automated Validation**: By exposing the catalog, we enable comprehensive unit testing. The `PermissionCatalogTests` assert that all permissions are unique, well-formed (`Resource.Action`), and exactly mirror the seeded database permissions.
- **Developer Experience**: Developers get IntelliSense auto-completion when assigning permissions to commands and queries.

## Consequences

**Positive:**
- Zero risk of typos in permission declarations.
- A single source of truth for all permissions in the application layer.
- Tests automatically enforce synchronization with domain seed data.

**Negative:**
- Developers must add new permissions in two places: `SystemPermissions` (Domain/Seeding) and `PermissionCodes` (Application Layer). The test suite mitigates the risk of forgetting to update both.

# ADR-ACY-001: Academic Year Module Architecture

## Status
Approved

## Context
The Academic Year module is the first business module being implemented in the Classivo system. It must set the architectural standard for all future business entities. We need to decide on its boundaries, query infrastructure integration, and lifecycle management.

## Decision
1. **Entity Boundaries**: The `AcademicYear` entity will act as a standalone aggregate root. It will not be deeply nested with Class Room or Student during creation to ensure separation of concerns.
2. **Shared Query Infrastructure**: `GetAcademicYearsQuery` will utilize the platform's `PagedRequest` and `PagedResponse<T>` to provide standard pagination, filtering, and sorting capabilities.
3. **Soft Delete Lifecycle**: All deletion operations will use the `RecordStatus.SoftDeleted` state rather than hard deletion, implemented via EF Core global query filters. A corresponding `Restore` command will be provided to reverse this action.

## Consequences
- Ensures consistency with the platform's established Business Foundation.
- Adheres to the exact boundaries required by the Business Module Implementation Guide.
- Requires all subsequent modules to follow the same soft-delete and query infrastructure patterns.

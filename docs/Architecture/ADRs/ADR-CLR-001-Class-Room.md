# ADR-CLR-001: Class Room Module Architecture

## Status
Approved

## Context
Class Room represents both the logical grade level (e.g., Grade 10) and potentially the physical location. We need to decide on its aggregate boundaries and its dependency on Academic Year.

## Decision
1. **Entity Boundaries**: `ClassRoom` is an independent aggregate root. It maintains its own lifecycle and does not cascade updates or deletions to dependent `Section` entities automatically, preventing accidental massive data loss.
2. **Shared Query Infrastructure**: Pagination, filtering, and sorting are implemented using `PagedRequest` to remain consistent with the platform.
3. **Soft Delete Lifecycle**: `ClassRoom` records will be soft deleted (`RecordStatus.SoftDeleted`) to maintain historical integrity. Any dependent entities (like Sections) must enforce business rules to handle soft-deleted Class Rooms appropriately.

## Consequences
- Reduces concurrency conflicts by keeping the `ClassRoom` aggregate small.
- Ensures query consistency across the platform.
- Requires explicit validation in downstream modules (Section) to ensure they are assigned to an active Class Room.

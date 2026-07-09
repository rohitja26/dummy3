# ADR-SEC-001: Section Module Architecture

## Status
Approved

## Context
Sections divide Class Rooms into smaller groups. We need to decide on the relationship between Section and Class Room, specifically regarding aggregation and foreign key constraints.

## Decision
1. **Entity Boundaries**: `Section` is treated as an independent aggregate root rather than a child entity within the `ClassRoom` aggregate. This prevents massive aggregate loading when querying sections.
2. **Foreign Key Integrity**: `Section` maintains a strict foreign key to `ClassRoomId`. Creating or updating a section requires validating that the target `ClassRoom` is active and exists.
3. **Shared Query Infrastructure**: Utilizes the platform's `PagedRequest` architecture.
4. **Soft Delete Lifecycle**: Sections are soft deleted via the `RecordStatus` property. If a `ClassRoom` is soft-deleted, `Section`s remain in their current state but become logically inaccessible in standard application workflows.

## Consequences
- Performance is optimized by keeping the aggregate root small.
- Validation logic is required in the Application layer to ensure the associated `ClassRoom` is valid.

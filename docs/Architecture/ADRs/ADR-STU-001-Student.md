# ADR-STU-001: Student Module Architecture

## Status
Approved

## Context
The Student module represents the core business entity. It must link correctly to the academic hierarchy without causing unbounded aggregate growth. We need to decide on its aggregation strategy and data lifecycle.

## Decision
1. **Entity Boundaries**: `Student` is a standalone aggregate root representing a person's permanent identity. It has been stripped of point-in-time academic data (which is now handled by `StudentEnrollment` per ADR-STU-002) but remains the primary profile anchor for authentication and Guardian links.
2. **Shared Query Infrastructure**: `GetStudentsQuery` implements `PagedRequest`, supporting standard platform pagination and filtering.
3. **Soft Delete Lifecycle**: `Student` utilizes `RecordStatus.SoftDeleted`. In compliance with data retention requirements, student records are logically hidden rather than physically deleted, enabling historical reporting and accidental deletion recovery.

## Consequences
- Maintains optimal read/write performance by segregating aggregates.
- Ensures consistency with the platform query paradigms.
- Soft delete implementation satisfies basic compliance and recovery requirements.

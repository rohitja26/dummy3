# Academic Year Management

## Overview
The Academic Year module is the foundational business module of the Classivo platform. All subsequent modules (Class Room, Section, Student) depend on the active academic year to contextualize their operations.

## Domain Model
- **AcademicYear**: Represents a distinct school year.
  - Properties: `Id`, `Name` (e.g., "2026-2027"), `StartDate`, `EndDate`, `Status` (Active, Completed, Planned), `RecordStatus` (Active, SoftDeleted).

## CQRS Implementation
- **Commands**:
  - `CreateAcademicYearCommand`
  - `UpdateAcademicYearCommand`
  - `DeleteAcademicYearCommand` (Soft delete)
  - `RestoreAcademicYearCommand`
- **Queries**:
  - `GetAcademicYearByIdQuery`
  - `GetAcademicYearsQuery` (Utilizes Shared Query Infrastructure for pagination, filtering, and sorting)

## Integration Points
- **Shared Query Infrastructure**: Implements `PagedRequest` and returns `PagedResponse<AcademicYearDto>`.
- **Soft Delete**: Adheres to the platform's `RecordStatus` lifecycle (Active vs SoftDeleted) using standard EF global query filters.

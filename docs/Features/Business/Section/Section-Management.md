# Section Management

## Overview
The Section module subdivides Class Rooms into manageable cohorts of students (e.g., Grade 10 - Section A). It bridges the gap between Class Rooms and Students.

## Domain Model
- **Section**: Represents a logical grouping of students within a Class Room.
  - Properties: `Id`, `ClassRoomId`, `Name` (e.g., "Section A"), `Capacity`, `Status` (Active, Inactive), `RecordStatus` (Active, SoftDeleted).

## CQRS Implementation
- **Commands**:
  - `CreateSectionCommand`
  - `UpdateSectionCommand`
  - `DeleteSectionCommand` (Soft delete)
  - `RestoreSectionCommand`
- **Queries**:
  - `GetSectionByIdQuery`
  - `GetSectionsQuery` (Leverages Shared Query Infrastructure)

## Integration Points
- **Shared Query Infrastructure**: Implements standard querying patterns.
- **Soft Delete**: Adheres to the platform's `RecordStatus` lifecycle.

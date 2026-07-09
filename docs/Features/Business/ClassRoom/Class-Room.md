# Class Room Management

## Overview
The Class Room module manages physical and logical learning spaces within the school. It depends on the Academic Year and provides the structural context for Sections and Students.

## Domain Model
- **ClassRoom**: Represents a class level or physical room.
  - Properties: `Id`, `Name` (e.g., "Grade 10", "Science Lab"), `Capacity`, `Status` (Active, Maintenance), `RecordStatus` (Active, SoftDeleted).

## CQRS Implementation
- **Commands**:
  - `CreateClassRoomCommand`
  - `UpdateClassRoomCommand`
  - `DeleteClassRoomCommand` (Soft delete)
  - `RestoreClassRoomCommand`
- **Queries**:
  - `GetClassRoomByIdQuery`
  - `GetClassRoomsQuery` (Integrates Shared Query Infrastructure for pagination, filtering, and sorting)

## Integration Points
- **Shared Query Infrastructure**: Utilizes standard pagination mechanisms.
- **Soft Delete**: Adheres to the platform's `RecordStatus` lifecycle.

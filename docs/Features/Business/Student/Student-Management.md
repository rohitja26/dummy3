# Student Management

## Overview
The Student module is the core entity representing a person's permanent identity within the system. Academic placement is strictly handled by the `StudentEnrollment` ledger.

## Domain Model
- **Student**: Represents an individual learner's permanent profile.
  - Properties: `Id`, `FirstName`, `LastName`, `DateOfBirth`, `AdmissionNumber`, `Status` (Active, Alumni, Withdrawn, Inactive).
- **StudentEnrollment**: Represents the canonical academic history ledger (handles academic placement).

## CQRS Implementation
- **Commands**:
  - `CreateStudentCommand`
  - `UpdateStudentCommand`
  - `DeleteStudentCommand` (Soft delete)
  - `RestoreStudentCommand`
- **Queries**:
  - `GetStudentByIdQuery`
  - `GetStudentsQuery` (Implements Shared Query Infrastructure)

## Integration Points
- **Shared Query Infrastructure**: Leverages `PagedRequest` and `ToPagedListAsync` for high-performance querying.
- **Soft Delete**: Adheres to the platform's `RecordStatus` lifecycle.

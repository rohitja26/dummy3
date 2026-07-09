# Student Medical Management

## Overview
The Student Medical module is responsible for tracking and managing the health and medical records of students within the system. It ensures that the school has up-to-date medical information to provide appropriate care and respond effectively to medical emergencies.

## Business Rules
- **Privacy & Security**: Access to medical data is restricted through strong Role-Based Access Control (RBAC). 
- **Auditability**: Every mutation to medical data must be audited.
- **Tenant Isolation**: Medical records belong to a specific school tenant and cannot bleed across tenants.

## Authorization Matrix
| Role | View (`StudentMedical.View`) | Manage (`StudentMedical.Manage`) |
|---|---|---|
| SchoolAdmin | Yes | Yes |
| Teacher | Yes | No |
| Receptionist | Yes | No |
| Parent | No* | No |
| Student | No* | No |

*Note: PBAC improvements supporting `StudentMedical.ViewOwn` (for Students) and `StudentMedical.ViewLinked` (for Parents) have been noted as out-of-scope for the MVP release and logged for future roadmap consideration.*

## Aggregate Model
- **MedicalProfile** (Aggregate Root): The core medical record linked 1:1 to a `Student`.
  - Properties: `StudentId`, `BloodGroup`, `Height`, `Weight`, `EmergencyMedicalContactName`, `EmergencyMedicalContactPhone`.
- **Allergy** (Child Entity): Records specific allergies a student has.
  - Properties: `Allergen`, `Severity`, `Reaction`, `TreatmentPlan`.
- **MedicalCondition** (Child Entity): Records chronic or ongoing medical conditions.
  - Properties: `ConditionName`, `DiagnosisDate`, `Notes`.

## CQRS Requests
The system enforces strict Domain-Driven Design constraints. Child entities (`Allergy` and `MedicalCondition`) are NOT exposed via independent CQRS commands. Instead, all mutations are handled through the `MedicalProfile` aggregate.

- **Commands**:
  - `CreateMedicalProfileCommand`: Handles the creation of the aggregate and initial child entities.
  - `UpdateMedicalProfileCommand`: Handles updates to the core profile and 3-way synchronization (add, update, remove) of child entities.
- **Queries**:
  - `GetMedicalProfileByStudentIdQuery`: Returns the entire aggregate including child entities.

All operations implement `IAuthorizableRequest` returning an `IReadOnlyCollection<string>` of canonical `PermissionCodes` constants.

## Domain Events & Audit Behavior
Modifying a `MedicalProfile` emits a `MedicalRecordUpdatedEvent` spanning the entire aggregate transaction.
The system routes these events through the centralized `AuditLoggingHandler` natively without requiring `IAuditableRequest`, ensuring complete immutability and HIPAA/FERPA audit compliance at the Domain level.

## Validation Rules & Aggregate Invariants
The `MedicalProfile` entity guarantees deterministic synchronization of child collections using immutable Identifiers.
- **Null Collections**: Throw `ArgumentNullException`.
- **Duplicate IDs**: Throw `InvalidOperationException` (prevents data corruption during bulk update).
- **Unknown IDs**: Throw `InvalidOperationException` (protects against phantom updates).
- **Cross-Aggregate Updates**: Throw `InvalidOperationException` (prevents altering a child entity belonging to a different profile).

## API Endpoints
- `GET /api/v1/students/{studentId}/medical-profile`
- `POST /api/v1/students/{studentId}/medical-profile`
- `PUT /api/v1/students/{studentId}/medical-profile`

## Known Limitations & Future Roadmap
- `ViewOwn` and `ViewLinked` are deferred to post-MVP. Parents and Students cannot currently view medical profiles natively through the platform.
- Additional Medical child entities (`Medication`, `Immunization`) may be modeled via this same aggregate synchronization pattern when needed.

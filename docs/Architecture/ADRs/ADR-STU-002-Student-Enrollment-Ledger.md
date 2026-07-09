# ADR-STU-002: Canonical Student Enrollment Ledger

## Status
Approved

## Context
During the initial implementation of the Student Ecosystem, architectural drift was identified within the Academic Foundation. The `Student` entity was holding point-in-time academic placement data (`SectionId`, `AcademicYearId`), and the definitions for `ClassRoom` and `Section` lacked clarity around capacity constraints and academic year scoping.

This structure proved detrimental to the system's historical integrity. Maintaining academic placement directly on the `Student` entity destroys historical data upon promotion or transfer. It also complicates modules that rely heavily on historical academic context, such as Attendance, Examinations, and Analytics.

## Decision
We establish `StudentEnrollment` as the canonical academic ledger for Classivo ERP.

1. **StudentEnrollment** is introduced to govern all academic placements (Academic Year, Class Room, Section).
2. **Student** represents the permanent, unchangeable identity of the person and no longer holds any point-in-time academic data.
3. **ClassRoom** is clarified as a logical grade group scoped to an Academic Year.
4. **Section** is clarified as a physical subdivision with student capacity constraints.

### Historical Data & Promotion Strategy
- Every academic placement creates a new, immutable `StudentEnrollment` record.
- When a student is promoted, the current enrollment is closed, and a new enrollment is created. The new enrollment explicitly references the previous one via `PreviousEnrollmentId`, forming a deterministic historical chain.

### Transfer & Reporting Strategy
- Transfers mark the current enrollment as closed and output a final state, ensuring that past attendance and grades remain linked to the exact point-in-time Section/Class the student occupied.
- All historical reporting relies solely on `StudentEnrollment`, ensuring that past records remain perfectly intact even if the student graduates or leaves.

### Future Module Reference Strategy
To preserve boundaries, we formalize a strictly typed reference strategy:
- **Profile Modules** (Parent Management, Medical, etc.) reference `StudentId`.
- **Academic Modules** (Attendance, Exams, Timetables) reference `StudentEnrollmentId`.

## Consequences
### Positive
- Ensures absolute historical integrity of all academic records.
- Radically simplifies promotion, transfer, and alumni transitions.
- Establishes a concrete Reference Strategy for all future module development.
- Clarifies the boundaries between permanent profiles and academic events.

### Negative
- Modifying the core entities constitutes a breaking change to the database schema, requiring data migrations for any existing test datasets.
- Academic modules now require joins against `StudentEnrollment` instead of directly querying the `Student` table, marginally increasing query complexity in CQRS handlers.

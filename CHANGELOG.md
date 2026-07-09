# Changelog

All notable changes to the Classivo School Management System ERP will be documented in this file. The project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.2.0] - Student Ecosystem Epic - 2026-07-07

### Added
* **Student Documents Module**: Implemented a comprehensive file tracking system for students, including document types (Transcripts, Certificates), validation requirements, and soft deletion.
* **Student Medical Module**: Implemented health profiles for students, tracking allergies, conditions, and immunizations to ensure duty-of-care compliance.
* **Student Promotion Module**: Introduced bulk academic progression workflows to promote students across Academic Years and Sections, fully leveraging the `StudentEnrollment` historical tracking capability.
* **Parent Management Module**: Implemented the Parent profile aggregate to capture external stakeholder information.
* **Student-Parent Relationship**: Introduced the `StudentParent` relationship ledger to securely map students to their primary and emergency contacts.
* **Guardian Relationships Consolidation**: Formally retired the planned Guardian Relationships module, recognizing its functionality is natively delivered by the extensible Parent Management architecture.

---

## [1.1.1] - Academic Foundation Refactor - 2026-07-01

### Changed
* **Student Module**: Refactored `Student` aggregate to remove point-in-time academic placements (`AcademicYearId`, `SectionId`, `DateOfAdmission`).
* **Academic Foundation**: Introduced `StudentEnrollment` aggregate as the canonical academic ledger to manage historical placements and promotion tracking.
* **Class Room & Section Modules**: Realigned boundaries and eliminated redundant capacity/status properties in favor of relational constraints.

---

## [1.1.0] - Business Foundation - 2026-06-27

### Added
* **Shared Query Infrastructure**: Introduced `PagedRequest`, `PagedResponse<T>`, and `PaginationExtension.ToPagedListAsync()` for standardized grid query handling.
* **Academic Year Module**: Implemented the primary academic context (`AcademicYears`), supporting active-year toggle and year closure flows.
* **Class Room Module**: Implemented logical grade-level spaces (`ClassRooms`).
* **Section Module**: Implemented classroom cohort subdivisions (`Sections`).
* **Student Module**: Implemented the core learner registry (`Students`) with admission profiles, soft deactivations, and promotion hooks.
* **Business Module Implementation Guide**: Formalized the standards and mandatory single-module development lifecycle.

### Changed
* Refactored `Classivo.Tests` to SQLite in-memory database for integration testing.

---

## [1.0.0] - Foundation Release - 2026-06-22

### Added
* **Authentication Foundation**: JWT token emission and refresh token rotation, password hashing (BCrypt), and conditional MFA structures.
* **Authorization Foundation**: Permission-Based Access Control (PBAC) using a dynamic MediatR `AuthorizationBehavior` pipeline interceptor.
* **Navigation Management**: Database-driven hierarchical navigation menus (`NavigationMenus`) with permission-based tree pruning and a 5-minute memory cache.
* **Clean Architecture Scaffolding**: Setup of the 5 core projects (`Domain`, `Application`, `Persistence`, `Infrastructure`, `API`) and the test suite (`Classivo.Tests`).
* **Cross-Cutting Pipeline**: logging, validation, and transaction behaviors.
* **Docker Setup**: Local development environment with a SQL Server container.

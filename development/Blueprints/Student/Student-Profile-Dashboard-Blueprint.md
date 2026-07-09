# Student Profile Dashboard Blueprint

**Version:** 1.0.0  
**Status:** Approved  

## 1. Overview
- **Purpose:** Aggregate dashboard view of a student's profile, including active enrollment, medical summary, and documents.
- **Business Scope:** Fetching and aggregating data from multiple submodules into a single DTO.
- **Out of Scope:** Modifying any data. This is a read-only aggregation.
- **Business Requirements:** `context/Requirements/Student-Profile-Dashboard-BRD.md`

## 2. Architecture & Dependencies
- **Architecture References:** `context/ERP-Master-Blueprint.md`
- **Domain Dependencies:** `Student`, `StudentEnrollment`, `MedicalProfile`, `StudentDocument`
- **Persistence Dependencies:** EF Core tables via `IApplicationDbContext` (`AsNoTracking`).
- **Application Dependencies:** `MediatR`
- **API Dependencies:** JSON binding, JWT Authorization.

## 3. Strategies
- **Testing Strategy:** Unit test handler mapping logic, Integration test with mocked db sets.
- **Documentation Strategy:** Update Swagger, LLD, and Trackers via `/docs`.
- **Branch Strategy:** Feature branch (`feat/08-student-profile-dashboard`).
- **Verification Strategy:** Code must pass `Verification-Checklist.md`.
- **Sign-off Strategy:** Formal DevOS Audit and Signoff report.
- **Merge Strategy:** Squash and merge into `main` or integration branch.
- **Release Strategy:** Version bump, update CHANGELOG.

## 4. Operational Configuration
- **Quality Gates:** `Gate-01` through `Gate-09`
- **Commands Used:** `/bootstrap`, `/plan`, `/review`, `/analyze`, `/implement`, `/verify`, `/test`, `/docs`, `/audit`, `/signoff`, `/merge`, `/release`, `/cleanup`
- **Workflows Used:** `Workflow-Implement-Module.md`
- **Patterns Used:** Query, Handler, DTO, Result, Controller, Endpoint, Eager Loading (Include).
- **Expected Deliverables:** `GetStudentDashboardQuery.cs`, `GetStudentDashboardQueryHandler.cs`, `StudentDashboardDto.cs`, API Endpoint.
- **Definition of Ready:** Student, Medical, and Document modules exist.
- **Definition of Done:** Module merged with 100% test passing and documentation synced.
- **Known Risks:** Query performance issues if eager loading is overused.
- **Future Extensions:** Caching dashboard responses using Redis.
- **Repository References:** `src/Classivo.Application/Features/Students/Queries/GetStudentDashboard/`

---

## Phases 01-14
(Standard DevOS execution phases apply. See Student-Documents-Blueprint for phase details.)

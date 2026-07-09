# Student Medical Blueprint

**Version:** 1.0.0  
**Status:** Approved  

## 1. Overview
- **Purpose:** To manage student medical profiles, conditions, allergies, and medications.
- **Business Scope:** Creating, updating, and viewing medical records for a student.
- **Out of Scope:** Electronic Health Record (EHR) integrations, HIPAA compliance auditing (handled at infra layer).
- **Business Requirements:** `context/Requirements/Student-Medical-BRD.md`

## 2. Architecture & Dependencies
- **Architecture References:** `context/ERP-Master-Blueprint.md`
- **Domain Dependencies:** `MedicalProfile`, `Allergy`, `MedicalCondition`, `Medication`, `Student`
- **Persistence Dependencies:** EF Core `MedicalProfiles`, `Allergies`, `MedicalConditions`, `Medications` tables.
- **Application Dependencies:** `MediatR`, `FluentValidation`
- **API Dependencies:** JSON binding, JWT Authorization.

## 3. Strategies
- **Testing Strategy:** Unit test handlers, Integration test relational inserts.
- **Documentation Strategy:** Update Swagger, LLD, and Trackers via `/docs`.
- **Branch Strategy:** Feature branch (`feat/07-student-medical`).
- **Verification Strategy:** Code must pass `Verification-Checklist.md`.
- **Sign-off Strategy:** Formal DevOS Audit and Signoff report.
- **Merge Strategy:** Squash and merge into `main` or integration branch.
- **Release Strategy:** Version bump, update CHANGELOG.

## 4. Operational Configuration
- **Quality Gates:** `Gate-01` through `Gate-09`
- **Commands Used:** `/bootstrap`, `/plan`, `/review`, `/analyze`, `/implement`, `/verify`, `/test`, `/docs`, `/audit`, `/signoff`, `/merge`, `/release`, `/cleanup`
- **Workflows Used:** `Workflow-Implement-Module.md`
- **Patterns Used:** Aggregate, Entity, DbContext, EntityConfiguration, Command, CommandHandler, Validator, DTO, Result, Controller, Endpoint.
- **Expected Deliverables:** Domain Entities, EF Configurations, MediatR CRUD handlers, API Controller.
- **Definition of Ready:** Core Student module exists.
- **Definition of Done:** Module merged with 100% test passing and documentation synced.
- **Known Risks:** Complex validation rules for medical data updates.
- **Future Extensions:** Guardian notification triggers for medical updates.
- **Repository References:** `src/Classivo.Domain/Entities/MedicalProfile.cs`

---

## Phases 01-14
(Standard DevOS execution phases apply. See Student-Documents-Blueprint for phase details.)

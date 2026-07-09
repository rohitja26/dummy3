# Detailed Repository File Index

This document provides a comprehensive, file-by-file breakdown of every document and file present in the repository's root, `context`, `development`, and `docs` directories, organized by their respective folders into a tabular format.

---

## 1. Root Directory
Files in the root directory handle repository-wide configuration, scripts, and overall project setup.

| File | Purpose |
|---|---|
| **`.gitignore`** | Defines files and folders that Git should ignore (e.g., build artifacts, IDE settings). |
| **`CHANGELOG.md`** | A chronological record of all features, fixes, and releases. |
| **`Classivo.sln`** | The primary Visual Studio Solution file used to build the entire backend. |
| **`FixAuth2.ps1`** | A PowerShell script to automate specific authentication fixes. |
| **`RefactorAuth.ps1`** | A PowerShell script used to refactor authentication components. |
| **`GEMINI.md`** | Contains the DevOS operational manual and strict rules for AI assistants (like Gemini) working in this repository. |
| **`README.md`** | The main entry point containing project setup instructions and high-level overviews. |
| **`Repository-Index.md`** | A high-level directory map of the repository's structure. |
| **`Detailed-Repository-Index.md`** | This detailed, tabular file map. |

---

## 2. Context Directory (`/context`)
The single source of truth for all permanent governance, architecture, and business rules.

| Category | File | Purpose |
|---|---|---|
| Root Context Files | **`AI-ENTRYPOINT.md`** | Instructs AI agents on how to navigate the context documents and repository rules. |
| Root Context Files | **`Context-Index.md`** | A master index mapping all available context documents. |
| Root Context Files | **`Context-Manifest.md`** | Tracks the state, versions, and current validity of the context documentation. |

---

## 3. Development Directory (`/development`)
The DevOS environment handling planning, execution, quality gates, and runtime state.

| Category | File | Purpose |
|---|---|---|
| Core State | **`Development-Manifest.md`** | The live runtime state file detailing active branches, features, and phases. |
| Core State | **`Runtime-State.md`** | The current values and metrics for the repository's state. |
| Core State | **`Runtime-State-Specification.md`** | Defines the schema and rules for how state is tracked. |
| Core State | **`ROADMAP.md`** | The overall timeline and upcoming milestones for the project. |
| Core State | **`RELEASES.md`** | Historical data and notes on past releases. |
| Core State | **`VERSION.md`** | The current version of the DevOS framework. |
| Core State | **`DevOS-CHANGELOG.md`** | The changelog specifically for updates made to the DevOS infrastructure. |
| Core State | **`AI-CONSTITUTION.md`** | The immutable, highest-level rules of engagement for all AI agents. |
| Core State | **`ADR-Registry.md`** | A centralized list tracking all Architectural Decision Records. |
| Core State | **`Module-Registry.md`** | A centralized list tracking all business and technical modules in the system. |
| Features | **`.../Student-Profile-Dashboard/.../Implementation-Plan.md`** | The technical plan for implementing the Student Profile Dashboard. |
| Features | **`.../Student-Promotion/Submodule-Tracker.md`** | Tracks the overall completion status of the Student Promotion submodule. |
| Features | **`.../Student-Promotion/Execution/History.md`** | A log of all actions taken during the promotion submodule's execution. |
| Features | **`.../Student-Promotion/Execution/Phase-01-Domain.md`** | Execution phase document for Domain layer implementation. |
| Features | **`.../Student-Promotion/Execution/Phase-02-Infrastructure.md`** | Execution phase document for Infrastructure layer implementation. |
| Features | **`.../Student-Promotion/Execution/Phase-03-Application.md`** | Execution phase document for Application layer implementation. |
| Features | **`.../Student-Promotion/Execution/Phase-04-API.md`** | Execution phase document for API layer implementation. |
| Features | **`.../Student-Promotion/Execution/Phase-05-Testing.md`** | Execution phase document for Testing implementation. |
| Features | **`.../Student-Promotion/Execution/Signoff.md`** | Formal approval and completion checklist for the module. |
| Features | **`.../Student-Promotion/Planning/Gap-Analysis.md`** | Analysis of what is missing versus what needs to be built for the submodule. |
| Git Governance | **`Git/Branch-Lifecycle.md`** | Rules dictating how branches are created, used, and retired. |
| Git Governance | **`Git/Branch-Naming-Convention.md`** | The strict formatting required for naming Git branches (e.g., `feat/`, `chore/`). |
| Git Governance | **`Git/Git-Governance.md`** | The overarching policies for Git usage and version control within DevOS. |
| Git Governance | **`Git/Git-Index.md`** | Index of all Git-related governance documents. |
| Git Governance | **`Git/Merge-Strategy.md`** | Rules detailing how and when branches can be merged (e.g., squash, rebase). |
| Git Governance | **`Git/Pull-Request-Checklist.md`** | The mandatory checklist required before a PR can be reviewed. |
| Git Governance | **`Git/Release-Workflow.md`** | The specific Git workflow used to cut and tag releases. |
| Governance & Metrics | **`Governance/DevOS-Upgrade-Procedure.md`** | The exact steps required to upgrade the DevOS infrastructure. |
| Governance & Metrics | **`Lifecycle/Module-Lifecycle.md`** | Defines the phases every module must go through (Planning -> Implementation -> Signoff). |
| Governance & Metrics | **`Metrics/Repository-Metrics.md`** | Tracks health metrics like test coverage and technical debt. |
| Patterns | **`Patterns/00-Pattern-Index.md`** | Index of all reusable architectural patterns. |
| Patterns | **`Patterns/API/*-Pattern.md`** | Standard patterns for Controllers, Endpoints, and Swagger. |
| Patterns | **`Patterns/Application/*-Pattern.md`** | Standard patterns for CQRS Commands/Queries, Result models, and DTOs. |
| Patterns | **`Patterns/Documentation/*-Pattern.md`** | Standard patterns for documenting audits, signoffs, and verification reports. |
| Patterns | **`Patterns/Domain/*-Pattern.md`** | Standard patterns for DDD Aggregates, Entities, and Smart Enums. |
| Patterns | **`Patterns/Persistence/*-Pattern.md`** | Standard patterns for EF Core DbContexts, Configurations, Soft Deletes, Multi-Tenancy. |
| Patterns | **`Patterns/Testing/*-Pattern.md`** | Standard patterns for Controller, Validation, and Unit Testing. |
| Quality Gates | **`Quality-Gates/00-Quality-Gates.md`** | Overview of all mandatory quality gates. |
| Quality Gates | **`Quality-Gates/Gate-01`** to **`Gate-09`** | Checklists and validation gates for each phase of development and release. |
| Quality Gates | **`Quality-Gates/Gate-Git-*`** | Git-specific quality gates validating branch readiness, PR readiness, and clean state. |
| Standards | **`Standards/*-Standards.md`** | The strict standard definition files (Branching, Coding, Documentation, Merge, Naming, Release, Review, Testing). |
| Templates | **`Templates/Execution/*`** | Templates for tracking module histories, phase executions, and submodule tasks. |
| Templates | **`Templates/Git/*`** | Templates for Pull Requests and Branch Manifests. |
| Templates | **`Templates/Planning/*`** | Templates used during the Planning phase (e.g., Gap-Analysis, Implementation-Plan, Dependency-Map). |
| Templates | **`Templates/Verification/*`** | Checklists used during the Verification phase (e.g., Housekeeping, Merge, Verification). |
| Workflows | **`Workflows/00-Workflow-Index.md`** | Index of all step-by-step workflows. |
| Workflows | **`Workflows/Workflow-*.md`** | Step-by-step operational workflows (e.g., Bugfix, Hotfix, Release, Architecture-Review, Implement-Module). |

---

## 4. Documentation Directory (`/docs`)
Business and technical documentation for implemented features and architectural decisions.

| Category | File | Purpose |
|---|---|---|
| Architecture (ADRs) | **`Architecture/ADRs/ADR-ACY-001-Academic-Year.md`** | Decision record for Academic Year design. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-AUTH-*-Strategy.md`** | Decision records for Auth mechanisms (Password Hashing, JWT Strategy, Refresh Tokens). |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-AUTH-*`** | Decision records for identifying logged-in users, Login/Logout flows, and 'Me' endpoints. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-AUTHZ-*`** | Decision records for Authorization rules, Permission Catalog, and the Permission Service. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-CLR-001-Class-Room.md`** | Decision record for Class Room design. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-NAV-001-Navigation-Management.md`** | Decision record for menu/navigation logic. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-SEC-001-Section.md`** | Decision record for Class Sections. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-STU-001-Student.md`** | Decision record for core Student entity design. |
| Architecture (ADRs) | **`Architecture/ADRs/ADR-STU-002-Student-Enrollment-Ledger.md`** | Decision record for tracking student enrollments. |
| Epics | **`Epics/Student-Ecosystem.md`** | High-level business overview of the entire Student Ecosystem project. |
| Authentication Features | **`Features/Authentication/...`** | Detailed documentation and tracking for each authentication component (Login, JWT, Current-User). |
| Authorization Features | **`Features/Authorization/...`** | Detailed documentation and tracking for the permission system (Catalog, Behavior, Service). |
| Business Features | **`Features/Business/AcademicYear/...`** | Docs and execution tracking for Academic Years. |
| Business Features | **`Features/Business/ClassRoom/...`** | Docs and execution tracking for Class Rooms. |
| Business Features | **`Features/Business/Section/...`** | Docs and execution tracking for Sections. |
| Business Features | **`Features/Business/Student/...`** | Docs and execution tracking for the core Student module. |
| Business Features | **`Features/Business/Student-Documents/...`** | Docs and execution tracking for managing student documents. |
| Business Features | **`Features/Business/Student-Medical/...`** | Docs for student medical records. |
| Business Features | **`Features/Navigation/Navigation-Management.md`** | Docs for navigation configurations. |
| Foundation & Testing | **`Foundation/Architecture-Index.md`** | An index for foundational architectural documents. |
| Foundation & Testing | **`Foundation/Business-Foundation-Closure-Report.md`** | Report marking the completion of the business foundation. |
| Foundation & Testing | **`Foundation/Business-Module-Implementation-Guide.md`** | Guide for implementing core business modules. |
| Foundation & Testing | **`Foundation/Foundation-Acceptance-Review.md`** | Final review of the project's foundational setup. |
| Foundation & Testing | **`Foundation/Foundation-Release-Notes-v1.0.md`** | Historical release notes for the foundation. |
| Foundation & Testing | **`Foundation/Foundation-Stabilization-Report.md`** | Report on efforts to stabilize the foundational codebase. |
| Foundation & Testing | **`Foundation/Governance-Foundation-Closure-Report.md`** | Report marking the setup of DevOS governance. |
| Foundation & Testing | **`Foundation/Governance-Release-Notes.md`** | Release notes for governance updates. |
| Foundation & Testing | **`Foundation/Housekeeping-v1.2-Report.md`** | Log of housekeeping tasks and cleanups. |
| Foundation & Testing | **`Foundation/Repository-Baseline-Report.md`** | The initial baseline state of the repository. |
| Foundation & Testing | **`Foundation/Technical-Debt-Register.md`** | Log of known shortcuts or technical debt needing future resolution. |
| Foundation & Testing | **`Testing/Authentication-E2E-Checklist.md`** | The End-to-End manual testing checklist for the auth system. |
| Foundation & Testing | **`Release Notes/Release-v1.0-Authentication.md`** | Specific release notes for the Authentication feature launch. |

# Repository Architecture & Context Index

This document provides a concise overview of the documentation, governance, and structural files present in the `develop` branch. It serves as a map to understand the purpose of each file and folder within the repository.

## Root Directory

- **`.gitignore`**: Specifies intentionally untracked files that Git should ignore (e.g., build outputs, local settings).
- **`CHANGELOG.md`**: Chronological log of all notable changes, features, fixes, and releases made to the project.
- **`Classivo.sln`**: The main Visual Studio Solution file that aggregates all C# projects in the backend.
- **`FixAuth2.ps1` / `RefactorAuth.ps1`**: PowerShell scripts for automating specific authentication refactoring or temporary fixes.
- **`GEMINI.md`**: Configuration, constitution, and specific instructions for AI assistants operating in this repository.
- **`README.md`**: The primary entry point for developers, outlining project setup, overview, and general information.
- **`Repository-Index.md`**: This file. A concise map of the repository's documentation and structure.

---

## Context (`/context`)
*This directory defines the permanent governance, business, architecture, and security guidelines for the repository. It is the absolute source of truth for repository rules.*

- **`00-Governance/`**: Contains rules and standards for how the project is managed and executed.
- **`01-Business/`**: Defines core business rules, domain logic, and product requirements.
- **`02-Architecture/`**: Architectural decisions, system design, and bounded contexts.
- **`03-Data/`**: Database schemas, data flow, and state management rules.
- **`04-Security/`**: Security policies, authentication standards, and authorization rules.
- **`05-Frontend/` & `06-Platform/`**: Guidelines specific to frontend interaction and platform/infrastructure deployment.
- **`07-Roadmap/` & `08-Change-Requests/`**: Future planning, milestones, and change management logs.
- **`AI-ENTRYPOINT.md`**: The starting point for AI agents to understand the context map and repository structure.
- **`Context-Index.md` & `Context-Manifest.md`**: Indexes and manifests defining the state, hierarchy, and location of all context documents.

---

## Development (`/development`)
*The DevOS (Development Operating System) directory. It manages execution state, planning, workflows, and standards for both AI and human developers during active development.*

### Core State & Manifests
- **`Development-Manifest.md`**: The runtime state file tracking the currently active feature, branch, and execution context.
- **`Runtime-State.md` & `Runtime-State-Specification.md`**: Defines the schema and current values for repository state tracking.
- **`ROADMAP.md` & `RELEASES.md`**: Tracks overall project roadmap and historical release information.
- **`VERSION.md` & `DevOS-CHANGELOG.md`**: Tracks the version and changes of the DevOS framework itself.

### Governance & Standards
- **`Governance/`**: Procedures for upgrading DevOS and managing overarching structural changes.
- **`Standards/`**: Strict rules for Coding, Naming, Reviewing, Testing, Documentation, and Branching.
- **`Quality-Gates/`**: Mandatory checklists that must be satisfied at each stage of development (e.g., Planning, Implementation, Testing, Merge).
- **`Git/`**: Git-specific governance, branch naming conventions, merge strategies, and lifecycle management.

### Architecture & Patterns
- **`AI-CONSTITUTION.md`**: The immutable rules of engagement for AI assistants in the repository.
- **`ADR-Registry.md` & `Module-Registry.md`**: Registries tracking all Architectural Decision Records and active modules.
- **`Patterns/`**: Reusable architectural patterns for the API, Application, Domain, Persistence, and Testing layers (e.g., `Controller-Pattern.md`, `Repository-Pattern.md`).
- **`Templates/`**: Standardized markdown templates for Pull Requests, Phase execution, Planning (Gap Analysis, Dependencies), and Verification.

### Workflows & Execution
- **`Commands/`**: Executable markdown commands for the AI to run (e.g., `/sync`, `/cleanup`).
- **`Workflows/`**: Step-by-step sequential guides for standard processes like Bugfixes, Hotfixes, Releases, and Module Implementation.
- **`Features/`**: Execution tracking for specific in-progress features (e.g., `Student` submodules like Profile Dashboard or Promotion).
- **`Lifecycle/` & `Metrics/`**: Module lifecycle definitions and repository health metrics tracking.

---

## Documentation (`/docs`)
*Detailed technical and business documentation for fully implemented features, architectural decisions, and testing.*

### Architecture
- **`ADRs/`**: Architectural Decision Records documenting exactly *why* specific technical choices were made (e.g., JWT Strategy, Password Hashing, Class Room design).

### Epics & Features
- **`Epics/`**: High-level business initiatives and overarching goals (e.g., `Student-Ecosystem.md`).
- **`Features/Authentication/` & `Features/Authorization/`**: Detailed design, behavior, and tracking for security and identity features (Auth-Me, Login, JWT-Service, Permissions).
- **`Features/Business/`**: Documentation for core business modules like `AcademicYear`, `ClassRoom`, `Section`, and `Student`. Each module typically contains detailed documentation and a specific tracker file to monitor its progress.
- **`Features/Navigation/`**: Details regarding the application's navigation management and hierarchy.

### Foundation & Testing
- **`Foundation/`**: Reports and documentation related to the initial project setup, baseline reports, stabilization efforts, and the technical debt register.
- **`Testing/`**: End-to-End checklists and testing strategies (e.g., `Authentication-E2E-Checklist.md`).
- **`Release Notes/`**: Detailed notes for specific releases (e.g., `Release-v1.0-Authentication.md`).

# Repository High-Level Index
This document provides a high-level overview of the `context/`, `development/`, and `docs/` directories. It is intended to help AI assistants quickly understand the repository structure and locate relevant information.
This document provides a high-level overview of the repository root, as well as the `context/`, `development/`, and `docs/` directories. It is intended to help AI assistants quickly understand the repository structure and locate relevant information.
## Repository Root
This section outlines the root-level configuration files, entry points, and high-level documentation.
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`.gitignore`
|
 Specifies intentionally untracked files to ignore. 
|
 Git configuration to ignore build outputs, temporary files, and user-specific configurations. 
|
|
`CHANGELOG.md`
|
 Main repository changelog. 
|
 Tracks notable changes, releases, and version history for the Classivo ERP. 
|
|
`Classivo.sln`
|
 Main solution file for the Classivo .NET Backend. 
|
 Visual Studio solution configuration referencing all internal C# projects. 
|
|
`FixAuth2.ps1`
|
 PowerShell script for fixing authorization commands. 
|
 Script mapping commands and queries to their respective permissions. 
|
|
`GEMINI.md`
|
 Operating manual for the Gemini AI execution engine. 
|
 Rules, operating principles, and repository boundaries for AI assistants. 
|
|
`INDEX.md`
|
 Repository high-level index. 
|
 A high-level overview of the repository structure (this file). 
|
|
`README.md`
|
 Main repository overview and documentation entry point. 
|
 System overview, architectural decisions hierarchy, and general roadmap. 
|
|
`RefactorAuth.ps1`
|
 PowerShell script for refactoring authorization. 
|
 Script to extract permissions from handler attributes and update associated request files. 
|
## `context/`
This directory contains the permanent architectural and business context for the system.
**Files directly in `context/`**
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`AI-ENTRYPOINT.md`
|
 Universal bootstrap document for all AI assistants. 
|
 Serves as the starting point orchestrating the initial repository bootstrap and directing the AI to governance rules. 
|
|
`Context-Index.md`
|
 Master index for navigating context documentation. 
|
 Links to the AI repository entry point, governance inventory, and a document index table. 
|
|
`Context-Manifest.md`
|
 Authoritative catalog explaining why each context document exists. 
|
 A list of context documents categorized by domain, detailing the owner, authority level, and dependencies. 
|
|
`README.md`
|
 Guide for the permanent architectural and business context. 
|
 Information on the source of truth hierarchy and context governance rules. 
|
### Subfolders and Files
#### `00-Governance/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-ERP-Master-Blueprint.md`
|
 The master blueprint for the ERP. 
|
 Core system rules, domain logic, and primary blueprints. 
|
|
`AI-Decision-Matrix.md`
|
 AI decision-making criteria. 
|
 Matrices for how AI should resolve architectural decisions. 
|
|
`AI-Development-Rulebook.md`
|
 Development rulebook for AI. 
|
 Operational behavior expected from AI during development. 
|
|
`AI-Known-Patterns.md`
|
 Catalog of established AI patterns. 
|
 Known implementations and approaches approved for AI use. 
|
|
`AI-Prompt-Standards.md`
|
 Standards for AI prompts. 
|
 Best practices and constraints for prompting AI. 
|
|
`AI-Reference-Matrix.md`
|
 Reference index for AI context mapping. 
|
 Guidelines for mapping features to architecture documents. 
|
|
`AI-Repository-Map.md`
|
 Navigational map for the AI. 
|
 Outlines the directory structure and boundaries. 
|
|
`AI-Signoff-Automation-Governance.md`
|
 Rules for AI automated sign-offs. 
|
 Procedures for when and how AI can auto-approve tasks. 
|
|
`Project-Constitution.md`
|
 Definitive engineering philosophy. 
|
 Core philosophical and architectural rules for the project. 
|
#### `01-Business/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`01-BRD-School-Management-System.md`
|
 Business Requirements Document (BRD). 
|
 High-level business requirements for the SaaS Platform. 
|
#### `02-Architecture/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`02-HLD-School-Management-System.md`
|
 High Level Design (HLD). 
|
 High-level system architecture and component interactions. 
|
|
`03-LLD-School-Management-System.md`
|
 Low Level Design (LLD). 
|
 Detailed design specifications and implementation details. 
|
#### `03-Data/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`04-Database-Design-School-Management-System.md`
|
 Database Design Document. 
|
 Schema definitions, relations, and data architecture. 
|
#### `04-Security/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`05-RBAC-Permissions-School-Management-System.md`
|
 RBAC & Permission Design. 
|
 Role-based access control and security permissions model. 
|
|
`08-Audit-Logging-Design-School-Management-System.md`
|
 Audit Logging Design Document. 
|
 Specifications for tracking changes and system audits. 
|
#### `05-Frontend/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`06-Frontend-Architecture-School-Management-System.md`
|
 Frontend Architecture Document. 
|
 Architectural guidelines for frontend applications. 
|
#### `06-Platform/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`07-API-Design-School-Management-System.md`
|
 API Design Document. 
|
 REST/GraphQL API specifications and routing logic. 
|
|
`09-Deployment-DevOps-School-Management-System.md`
|
 Deployment & DevOps Design. 
|
 CI/CD pipelines, containerization, and infrastructure. 
|
#### `07-Roadmap/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`10-Roadmap-Tracker-School-Management-System.md`
|
 Project Roadmap & Tracker. 
|
 Long-term tracking for epic delivery and milestones. 
|
#### `08-Change-Requests/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`CHG-001-Navigation-Management-Module.md`
|
 Architecture Change Set for Navigation. 
|
 Document detailing the approved navigation changes. 
|
## `development/`
This directory manages the DevOS execution framework, system state, and runtime metrics.
**Files directly in `development/`**
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-DevOS-Index.md`
|
 Master index for the Development Operating System architecture. 
|
 Details on DevOS components like trackers, commands, features, and manifest state files. 
|
|
`ADR-Registry.md`
|
 Registry tracking Architectural Decision Records (ADRs). 
|
 A table linking ADR IDs, titles, status, and related documents. 
|
|
`CHANGELOG.md`
|
 Tracks changes made specifically to DevOS. 
|
 Version history, bug fixes, and feature enhancements for DevOS. 
|
|
`DevOS-CHANGELOG.md`
|
 Detailed changelog of DevOS components. 
|
 Notes on implemented DevOS components, known limitations, and recent updates. 
|
|
`Development-Manifest.md`
|
 Runtime state file tracking execution context. 
|
 Details on the current active feature, submodule, phase, branch, and overall system state. 
|
|
`FREEZE.md`
|
 Formal declaration of a feature freeze for DevOS. 
|
 Information on the frozen version, date, and procedure for upgrades. 
|
|
`Module-Registry.md`
|
 Inventory of backend modules in the system. 
|
 A matrix of features, their branches, statuses, and dependencies. 
|
|
`RELEASES.md`
|
 Track releases and versions of DevOS. 
|
 Version numbers, release dates, summaries, and upgrade notes for DevOS. 
|
|
`ROADMAP.md`
|
 Long-term planning for DevOS enhancements. 
|
 Current state, dependencies, and targeted enhancements for upcoming versions. 
|
|
`Runtime-State-Specification.md`
|
 Specification for the Runtime State Engine rules. 
|
 Operational parameters, state singularity constraints, and AI session bootstrap rules. 
|
|
`Runtime-State.md`
|
 Single, permanent execution memory for DevOS. 
|
 Environment state, current execution target (feature, module, phase), and parent branches. 
|
|
`VERSION.md`
|
 Displays the current DevOS version. 
|
 Property values like current version, status, and repository compatibility. 
|
### Subfolders and Files
#### `AI/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`AI-Compatibility-Matrix.md`
|
 Compatibility checks for AI tooling. 
|
 Lists supported AI versions and integration requirements. 
|
#### `Blueprints/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-Blueprint-Index.md`
|
 Index for all system blueprints. 
|
 Master list of detailed technical blueprints. 
|
*(Contains additional subdirectories for domains like Academic, Attendance, etc.)*
#### `Commands/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-Command-Index.md`
|
 Index of all DevOS AI Commands. 
|
 List of available commands and their triggers. 
|
|
`analyze.md`
, 
`audit.md`
, 
`bootstrap.md`
, 
`cleanup.md`
, 
`docs.md`
, 
`implement.md`
, 
`merge.md`
, 
`plan.md`
, 
`release.md`
, 
`review.md`
, 
`signoff.md`
, 
`sync.md`
, 
`test.md`
, 
`verify.md`
|
 DevOS command definitions. 
|
 Strict instructions for the AI on how to perform specific DevOS tasks (e.g. implementing, testing, merging). 
|
#### `Dashboards/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Repository-Dashboard.md`
|
 Operational cockpit for repository health. 
|
 Execution metrics and high-level health indicators. 
|
#### `Dependencies/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Dependency-Registry.md`
|
 General system dependencies. 
|
 Registry of external tools and libraries. 
|
|
`Feature-Dependency-Map.md`
|
 Feature-level dependency tracking. 
|
 Maps which features rely on other features. 
|
|
`Module-Dependency-Map.md`
|
 Module-level dependency tracking. 
|
 Maps which modules rely on other modules. 
|
#### `Git/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Git-Index.md`
|
 Index for Git-related governance. 
|
 Points to all Git policies in the repository. 
|
|
`Branch-Lifecycle.md`
|
 Branch lifecycle rules. 
|
 Guidelines on when branches should be created and retired. 
|
|
`Branch-Naming-Convention.md`
|
 Branch naming standards. 
|
 Enforced format for naming new branches. 
|
|
`Git-Governance.md`
|
 Overall Git governance rules. 
|
 Core principles for committing and tracking changes. 
|
|
`Merge-Strategy.md`
|
 Merge conflict and strategy rules. 
|
 Standard approaches for merging code (e.g., squash, rebase). 
|
|
`Pull-Request-Checklist.md`
|
 Checklist for pull requests. 
|
 Criteria required before a PR can be merged. 
|
|
`Release-Workflow.md`
|
 Git release procedures. 
|
 Instructions on branching and tagging for releases. 
|
#### `Governance/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`DevOS-Upgrade-Procedure.md`
|
 Upgrade procedures for DevOS. 
|
 Steps and approvals needed to modify the DevOS framework. 
|
#### `Lifecycle/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Module-Lifecycle.md`
|
 Rules for the module lifecycle. 
|
 Formal procedures for creating, updating, and deprecating modules. 
|
#### `Metrics/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Repository-Metrics.md`
|
 Metric definitions. 
|
 Definitions and targets for measuring repository health and efficiency. 
|
#### `Patterns/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-Pattern-Index.md`
|
 Index of design patterns. 
|
 Master list of coding and architectural patterns used in the project. 
|
*(Contains additional subdirectories for API, Application, Domain, etc.)*
#### `Quality-Gates/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-Quality-Gates.md`
|
 Master index for Quality Gates. 
|
 Overview of the checkpoints needed before moving to next phases. 
|
|
`Gate-01...`
 to 
`Gate-09...`
|
 Specific phase quality gates. 
|
 Strict checklists required to pass from planning to release. 
|
|
`Gate-Git-...`
 files 
|
 Git-specific quality gates. 
|
 Branch-readiness and commit-cleanliness criteria. 
|
#### `Standards/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Branching-Standards.md`
, 
`Coding-Standards.md`
, 
`Documentation-Standards.md`
, 
`Merge-Standards.md`
, 
`Naming-Standards.md`
, 
`Release-Standards.md`
, 
`Review-Standards.md`
, 
`Testing-Standards.md`
|
 General engineering standards. 
|
 Specific rules defining coding style, naming, reviewing, and testing requirements. 
|
#### `Workflows/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`00-Workflow-Index.md`
|
 Index of DevOS workflows. 
|
 Master list of all predefined development workflows. 
|
|
`Workflow-...`
 files 
|
 Specific process workflows. 
|
 Step-by-step paths for handling bugfixes, feature implementation, releases, etc. 
|
## `docs/`
This directory houses technical documentation, feature trackers, and release notes.
### Subfolders and Files
#### `Architecture/ADRs/`
*(Contains subdirectories for architectural decision records but no top-level files.)*
#### `Epics/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Student-Ecosystem.md`
|
 Epic Execution Tracker. 
|
 Planning, tracking, and dependencies for the Student Ecosystem epic. 
|
#### `Features/`
*(Contains feature documentation subfolders like Authentication, Authorization, etc.)*
#### `Foundation/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Architecture-Index.md`
|
 Index for foundation architecture. 
|
 Points to core architectural decisions and reports. 
|
|
`Business-Foundation-Closure-Report.md`
|
 Closure report for business foundation. 
|
 Final status and completion details of the business core. 
|
|
`Business-Module-Implementation-Guide.md`
|
 Guide for business module creation. 
|
 Instructions on implementing new business logic modules. 
|
|
`Foundation-Acceptance-Review.md`
|
 Review of foundation acceptance criteria. 
|
 Validation results for the initial platform foundation. 
|
|
`Foundation-Release-Notes-...`
|
 Release notes for foundation phases. 
|
 Changelog and deployment details for foundation releases. 
|
|
`Foundation-Stabilization-Report.md`
|
 Report on system stabilization. 
|
 Metrics and fixes executed to stabilize the foundation. 
|
|
`Governance-Foundation-Closure-Report.md`
|
 Closure report for governance setup. 
|
 Summary of governance policies finalized and enforced. 
|
|
`Governance-Release-Notes.md`
|
 Governance updates. 
|
 Changelog for policies and DevOS rules. 
|
|
`Housekeeping-v1.2-Report.md`
|
 Housekeeping progress report. 
|
 Technical debt addressed during the 1.2 phase. 
|
|
`Repository-Baseline-Report.md`
|
 Baseline repository report. 
|
 The initial state and health metrics of the repository. 
|
|
`Technical-Debt-Register.md`
|
 Tracking of technical debt. 
|
 Log of known issues and shortcuts that require future refactoring. 
|
#### `Release Notes/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Release-v1.0-Authentication.md`
|
 Authentication module release notes. 
|
 Details on features, fixes, and deployment of Authentication v1.0. 
|
#### `Testing/`
|
 File 
|
 Purpose 
|
 Contents 
|
|
---
|
---
|
---
|
|
`Authentication-E2E-Checklist.md`
|
 End-to-end testing checklist. 
|
 Required test scenarios and steps to validate the Authentication module. 
|

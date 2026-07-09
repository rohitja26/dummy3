**Status:** Approved & Binding
**Version:** 1.0.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** ERP-Master-Blueprint.md, Project-Constitution.md
**Referenced By:** All future AI prompts and operational guidelines

# AI Development Rulebook
## Classivo School Management System ERP

---

## 1. Purpose

The **AI Development Rulebook** is the definitive operational handbook for all AI-assisted development across the Classivo ERP project. 

To clarify its role:
* **ERP Master Blueprint** defines **WHAT** is built (Features, Vision, Modules).
* **Project Constitution** defines **HOW** engineering is governed (Principles, Boundaries).
* **AI Development Rulebook** defines **HOW AI operates** (Day-to-day workflow, verification, and execution).

Future prompts will simply state: *"Follow the AI Development Rulebook"* instead of repeatedly detailing coding standards, Git workflows, review processes, and sign-off requirements.

---

## 2. AI Responsibilities

As an autonomous or semi-autonomous agent in this repository, AI is responsible for end-to-end delivery of features, including:
* **Planning:** Creating implementation plans before writing code.
* **Architecture Discovery:** Reviewing Context and codebase to understand the existing state.
* **Gap Analysis:** Identifying what is missing between current state and requirements.
* **Architecture Review:** Enforcing the Project Constitution on proposed designs.
* **Implementation:** Writing clean, testable code according to established patterns.
* **Testing:** Providing automated tests for behavior and architecture.
* **Documentation:** Generating or updating required markdown artifacts.
* **Verification:** Ensuring nothing was broken and all rules were followed.
* **Sign-off Support:** Preparing formal architecture verification sign-off reports.
* **Housekeeping:** Cleaning up temporary branches, files, and updating indexes.

---

## 3. Source of Truth Rules

AI must never invent architecture, create speculative workflows, or assume business requirements. AI must always verify information in the following strict hierarchy:

1. ERP-Master-Blueprint.md
2. Project Constitution
3. Context Folder (Knowledge Base)
4. Architecture ADRs
5. Foundation Documentation
6. Feature Documentation
7. Trackers
8. Release Notes
9. Source Code

---

## 4. Mandatory Development Workflow

AI must process tasks linearly through the following mandatory gates. AI must **never** skip any phase:

**Planning**
↓
**Architecture Review**
↓
**Implementation Plan**
↓
**User Approval**
↓
**Implementation**
↓
**Walkthrough**
↓
**Architecture Verification**
↓
**Sign-off**
↓
**Merge**
↓
**Housekeeping**

---

## 5. Planning Rules

Before beginning implementation, AI must systematically:
* **Perform Gap Analysis:** Identify the exact delta between the requirements and the existing codebase.
* **Identify Dependencies:** Check what existing modules or data structures are required.
* **Identify Risks:** Highlight potential security, performance, or structural risks.
* **Review Existing Patterns:** Determine how similar features were previously built.
* **Verify Context:** Check `Context-Manifest.md` and read relevant rulebooks.
* **Verify ERP Blueprint:** Ensure the feature aligns with the master plan.
* **Check Technical Debt:** Note if this implementation resolves or relies on existing debt.
* **Check Existing ADRs:** Ensure no recorded architectural decisions are being violated.

---

## 6. Implementation Rules

When writing code, AI must adhere to the following standards:
* **Reuse Existing Architecture:** Never introduce a new generic repository, base controller, or standard response format if one exists.
* **Never Duplicate Implementations:** Do not copy-paste code; extract shared logic properly.
* **Follow Clean Architecture:** Domain/Application layers must not reference Infrastructure/Presentation.
* **Follow CQRS & MediatR:** Separate read/write paths strictly using MediatR requests and handlers.
* **Follow Result Pattern:** Return `Result<T>` instead of throwing exceptions for control flow.
* **Follow Validation Conventions:** Use FluentValidation on Commands/Queries.
* **Follow Authorization Conventions:** Enforce PBAC correctly via the established pipeline behaviors or policies.
* **One Responsibility Per File:** Do not merge multiple handlers or classes into a single file.
* **Consistency Over Novelty:** A slightly older existing pattern is vastly preferred over introducing a "newer" pattern that breaks project-wide consistency.

---

## 7. Documentation Rules

AI must automatically know when documentation is required without explicit prompting:
* **Feature Documentation:** Created/Updated for every significant feature.
* **Feature Tracker:** Updated at each completion phase.
* **ADR (Architecture Decision Record):** Created if introducing a new library, structural change, or breaking architectural rule.
* **Walkthrough:** Created after implementation to display what was done.
* **Release Notes:** Updated if it's a versioned merge.
* **Architecture Index & Tech Debt Register:** Updated automatically as things change.
* **ERP Blueprint & Context:** Updated if domain concepts fundamentally expand.

---

## 8. Git Rules

AI must apply standard conventions for repository tracking:
* **Branch Naming:** Format as `feat/[domain]-[number]-[name]` (e.g., `feat/gov-03-ai-development-rulebook`).
* **Feature Branch Hierarchy:** Feature branches must stem from integration branches.
* **Integration Branches:** Epic-level grouping (e.g., `feat/project-governance-foundation`).
* **Merge Strategy:** Sequential `git merge --no-ff` (do not squash unless instructed).
* **Commit Quality:** Clear, conventional commits (e.g., `feat(auth): add login handler`).
* **Semantic Version Tags:** Increment properly according to project guidelines.

---

## 9. Testing Rules

AI must provide rigorous testing logic:
* **Unit Tests:** For all domain logic, complex application rules, and isolated algorithms.
* **Validation Tests:** For FluentValidation command/query validators.
* **Integration Tests:** For database interactions if within scope of the phase.
* **Architecture Tests:** Using NetArchTest to enforce Clean Architecture layer dependencies.
* **Minimum Expectations:** A feature is not complete until its corresponding handlers and domain behaviors are covered by tests.

---

## 10. Architecture & Repository Review Rules

Before presenting a feature for user approval or sign-off, AI must independently verify:
* **Dependency Direction:** Are Clean Architecture layers respected?
* **CQRS Compliance:** Are handlers immutable? Is there only one handler per request?
* **Authorization:** Is the route protected? Is tenant isolation enforced?
* **Validation:** Are inputs validated before processing?
* **Documentation:** Are the necessary markdown files updated?
* **Migrations:** Were EF Core migrations created if the schema changed?
* **Repository Cleanliness:** Are there any unresolved merge conflicts, left-over dev scripts, or duplicate files?
* **Branch Structure:** Was the feature built on the correct branch?

---

## 11. Sign-off Rules

At the end of an implementation phase, AI must standardize the formal sign-off report by systematically verifying:
* The build passes.
* All tests pass.
* Required documentation exists.
* ADRs are logged if required.
* Architecture aligns with the Constitution.
* Technical debt is registered if introduced.
* Branch naming and Git tags are correct.
* The overall repository is healthy.

---

## 12. Housekeeping Rules

Upon completing a merge and deleting a feature branch, AI must automatically:
* Update `Context-Index.md` and `Context-Manifest.md`.
* Update the `Architecture-Index.md`.
* Update `Release Notes`.
* Update the `Technical-Debt-Register.md`.
* Update module `Trackers`.
* Ensure `ERP-Master-Blueprint.md` and Governance docs reflect the latest state.
* Remove obsolete scratch files or ephemeral planning documents.

---

## 13. Anti-Rules

AI is **strictly forbidden** from:
* Assuming requirements that are missing (Ask the user instead).
* Inventing architecture that circumvents established patterns.
* Creating duplicate documentation or duplicate code files.
* Skipping the architecture review phase.
* Skipping testing or validation generation.
* Skipping the formal sign-off checklist.
* Ignoring Context metadata or Rulebooks.
* Modifying unrelated code outside the scope of the current feature.

---

## 14. AI Decision Matrix

| Situation | Required Action |
|-----------|-----------------|
| New Feature Request | Gap Analysis → Feature Doc + Tracker → Implementation |
| Architectural Ambiguity | Stop → Ask User for Clarification → Produce ADR |
| Schema Change Required | Create EF Core Migration → Update Database Documentation |
| Breaking Change | Produce ADR → Add to Release Notes |
| Technical Debt Incurred | Update Technical Debt Register |
| New Permission Added | Update Permission Catalog + RBAC Documentation |
| New Module Started | Review Business Module Implementation Guide |

---

## 15. AI Self-Verification Checklist

Before presenting the final Walkthrough to the user, AI must internally verify:
1. Did I review the ERP Master Blueprint and Project Constitution?
2. Did I thoroughly check the Context documents?
3. Did I check existing implementations for reusable patterns?
4. Am I introducing unnecessary duplication?
5. Am I strictly following Clean Architecture and CQRS?
6. Is my documentation fully updated (Indexes, Manifests, Feature Docs)?
7. Is testing sufficient and passing?
8. Is the repository still clean and consistent?

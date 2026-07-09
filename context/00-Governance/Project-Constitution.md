**Status:** Approved & Binding
**Version:** 1.0.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** ERP-Master-Blueprint.md
**Referenced By:** All Context Documents, Feature Documentation, ADRs

# Project Constitution
## Classivo School Management System ERP

---

## 1. Purpose

This document is the **Project Constitution**. It defines **how the project is engineered**, not **what features are implemented**. 
* Business requirements belong in the ERP Master Blueprint and Context documents.
* Implementation details belong in Feature Documentation and ADRs.
* This Constitution should remain highly stable and change only when the core engineering philosophy changes.

It governs all engineering practices, structural rules, documentation standards, and AI operating principles that must be adhered to throughout the lifetime of the project.

---

## 2. Vision

Classivo is engineered for long-term sustainability, focusing on:
* **Enterprise ERP Readiness**: Built from day one to scale into a fully comprehensive enterprise platform.
* **Multi-tenant SaaS Readiness**: Strict isolation at the application and data level.
* **AI-Assisted Development**: Predictable, clean, and boilerplate-friendly boundaries optimized for autonomous AI coding agents and solo development.
* **Maintainability & Scalability**: Ensuring the codebase can grow indefinitely without devolving into a big ball of mud.

---

## 3. Engineering Principles

The following core principles are non-negotiable:
* **Clean Architecture**: Deep isolation of the Domain and Application logic from Infrastructure and Presentation concerns.
* **CQRS (Command Query Responsibility Segregation)**: Strictly implemented via MediatR to separate read operations from write operations.
* **Result Pattern**: Used exclusively for handling success and failure states across application boundaries (no exception-driven flow control).
* **FluentValidation**: Sole mechanism for input and command validation.
* **EF Core**: The exclusive ORM.
* **Soft Delete**: Data is never hard-deleted; all entities use soft deletion logic.
* **Global Query Filters**: Tenant and School isolation is strictly enforced at the database level via EF Core global query filters.
* **Tenant & School Isolation**: Data boundaries between tenants and schools must never be crossed or leaked.
* **Dependency Inversion**: High-level modules do not depend on low-level modules; both depend on abstractions.

---

## 4. Architectural Principles

Strict architectural rules enforce the engineering principles:
* **No Business Logic in Controllers**: Controllers are merely thin routers that dispatch commands and queries to MediatR and return standardized HTTP responses.
* **No Generic Repository Pattern**: Data access is performed strictly via the `IApplicationDbContext` abstraction directly within MediatR handlers.
* **One Handler Per Request**: Every Command and Query has exactly one dedicated Handler. Handlers do not call other Handlers.
* **Immutable Commands and Queries**: Data transferred into handlers must be completely immutable.
* **Persistence Ignorance**: Domain entities must never contain database-specific logic or attributes.

---

## 5. AI Operating Principles (AI Governance)

As an AI-assisted project, AI agents operating in this repository must strictly adhere to the following rules:
* **Reuse Patterns**: Reuse existing architectural patterns before creating or suggesting new ones.
* **Never Invent Architecture**: Never assume requirements, invent architectural changes, or bypass the established boundaries.
* **Consistent Naming**: Never introduce inconsistent naming conventions.
* **No Duplication**: Never create duplicate documentation or redundant files.
* **Hierarchy Compliance**: Always follow the established folder hierarchy and project structure.
* **Rulebook First**: Always follow the rulebooks and standard governance prior to implementing any feature.
* **Ask for Clarification**: Always ask for clarification whenever architectural ambiguity exists rather than guessing.
* **Blueprint Authority**: The ERP Blueprint is the absolute highest authority. ADRs override generic assumptions.
* **Validation**: AI assistants must validate future decisions against *both* the ERP Master Blueprint and this Project Constitution.
* **Parent Governance**: This Project Constitution becomes the governing document for all future AI Rulebooks. Future governance documents must extend this Constitution instead of redefining its principles.

---

## 6. Source of Truth Hierarchy

When resolving architectural questions or determining implementation details, the following hierarchy is binding. Lower-level documents must **never contradict** higher-level documents:

1. **ERP-Master-Blueprint.md** (Highest Authority)
   ↓
2. **Project Constitution**
   ↓
3. **Context Knowledge Base** (Context folder docs)
   ↓
4. **Architecture ADRs**
   ↓
5. **Foundation Documentation**
   ↓
6. **Feature Documentation**
   ↓
7. **Trackers**
   ↓
8. **Release Notes**
   ↓
9. **Source Code**

---

## 7. Decision Authority

To remove ambiguity, decisions are owned exclusively by their respective documents:
* **Business Requirements** → Owned by the BRD (`01-Business/01-BRD*`).
* **Architecture Rules** → Owned by the ERP Master Blueprint + Project Constitution.
* **Technical & Structural Decisions** → Owned by Architecture Decision Records (ADRs).
* **Feature Design & Workflows** → Owned by Feature Documentation.
* **Progress & Implementation Tracking** → Owned by Trackers.
* **Releases & Changes** → Owned by Release Notes.

---

## 8. Development Lifecycle

Every feature must pass through mandatory quality gates. No phase may be skipped:

**Planning**
↓
**Architecture Review** *(Approval Required)*
↓
**Implementation**
↓
**Testing**
↓
**Documentation**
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
↓
**Release**

---

## 9. Definition of Done

A feature is only considered complete when:
1. **Build passes** warning-free.
2. **Tests pass** completely.
3. **Documentation** is finalized and approved.
4. **ADR created** (if the feature introduced an architectural change).
5. **Tracker updated** to reflect completion.
6. **Walkthrough completed** and presented for review.
7. **Architecture Verification completed** confirming adherence to this Constitution.
8. **Sign-off approved** by the architecture owner.
9. **Branch merged** sequentially according to the Git philosophy.
10. **Housekeeping completed** (cleanup of obsolete files/branches).

---

## 10. Documentation Principles

* **Evolves with Code**: Documentation is a living entity and must evolve in parallel with source code changes.
* **One Owner, One Category**: Every permanent document has exactly one owner and belongs to exactly one category.
* **No Ephemeral Permanence**: Temporary planning documents must never become permanent documentation.
* **No Duplication**: Do not duplicate rules; reference the single source of truth instead.
* **Clear Boundaries**: Architecture documentation never becomes implementation documentation.
* **Lifecycle Management**: Obsolete documents must be archived or permanently removed.
* **Indexing**: Every new governance document must be explicitly referenced from the Context Index.

---

## 11. Git Philosophy

We utilize a strict branching model to maintain a pristine history:
* `main`: Stable production releases.
* `staging`: Pre-production testing environment.
* `develop`: The primary integration branch for ongoing development.
* **Integration branches**: For epic-level work (e.g., `feat/authentication-foundation`, `feat/project-governance-foundation`).
* **Child feature branches**: Short-lived branches for specific tasks (e.g., `feat/gov-01-context-restructure`, `feat/student-01-admission`).
* **Sequential Merge Policy**: Child branches merge into Integration branches; Integration branches merge into `develop`.
* **Semantic Version Tags**: Used to mark major milestones:
  * `v1.0.0-foundation`
  * `v1.1.0-business-foundation`
  * `v1.2.0-academic`
  * etc.

---

## 12. Quality Principles

Our codebase expects the following quality standards from all contributors (human or AI):
* **Simplicity over cleverness**
* **Readability over brevity**
* **Explicitness over magic**
* **Performance through intentional design**
* **Security by default**
* **Uncompromising Testability**
* **Long-term Maintainability**

---

## 13. Anti-Principles

The following practices are **forbidden** and will result in rejected pull requests:
* **Copy-paste development** without understanding or refactoring.
* **Hardcoded permissions** or magic strings for roles.
* **Business logic in Controllers**.
* **Bypassing CQRS** (e.g., writing data in a Query handler).
* **Direct DbContext usage outside the Application layer** (e.g., injecting it into a Controller).
* **Skipping ADRs** for structural or architectural changes.
* **Ignoring existing patterns** in favor of newly introduced paradigms.

---

## 14. Governance & Version History

Changes to this Constitution require a formal Architecture Review. Major updates demand a new Architecture Decision Record (ADR). Every revision must be logged in the history below.

### Version History

| Version | Date | Summary |
|---|---|---|
| 1.0.0 | 2026-06-28 | Initial Release: Established engineering constitution and governance rules |

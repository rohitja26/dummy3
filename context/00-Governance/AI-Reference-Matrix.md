---
type: metadata
version: 1.0.0
description: "Master AI navigation engine. Defines mandatory routing, context loading levels, and conflict resolution hierarchies for all AI development tasks."
author: "Architecture Team"
status: "Active"
dependencies: ["00-ERP-Master-Blueprint.md", "Project-Constitution.md"]
---

# AI Reference Matrix

**MANDATORY ENTRY POINT:** Every future AI task must begin by consulting the AI Reference Matrix before any other governance or architecture document. The matrix is responsible only for determining which documents should be loaded. It does not replace or redefine any governance document.

This matrix acts as the definitive routing layer that connects user requests with the correct architectural knowledge, drastically reducing rule complexity and ensuring deterministic context loading.

---

## 1. Document Ownership

To prevent ambiguity, major architectural and governance documents belong to specific owners:

| Document Type | Responsible Owner |
|---|---|
| ERP Master Blueprint | Architecture |
| Technical Debt Register | Architecture |
| Feature Documentation | Feature Team |
| Context Documentation | Architecture |
| Source Code / Implementation | Feature Team |

---

## 2. Context Priority Levels

Not every task requires the full repository context. The AI must evaluate the scope of the request and load the minimum required documentation based on these 4 levels:

### Level 1: Tiny Changes
* **Scope:** Typos, comments, simple string replacements.
* **Load:** `AI Reference Matrix` ONLY.

### Level 2: Small Features
* **Scope:** Small feature additions, localized UI fixes, single endpoint updates.
* **Load:** `AI Reference Matrix`, `Project-Constitution.md`, and relevant Feature Documentation.

### Level 3: Medium Features
* **Scope:** New CRUD modules, complex bug fixes, feature refactoring.
* **Load:** `ERP Master Blueprint`, Context Documents, Governance Rulebooks, ADRs, Feature Documentation.

### Level 4: Architecture Work
* **Scope:** Cross-cutting concerns, new foundation infrastructure, major refactoring.
* **Load:** All Architecture, Governance, and Context documentation.

---

## 3. "Never Load" Rules

To preserve token efficiency and prevent hallucinations, the AI must **never load**:
1. Obsolete or deprecated planning documents.
2. Archived feature documentation.
3. Walkthroughs or conversational history (unless specifically reviewing implementation history).
4. Release Notes (these are for users, not for implementation logic).

---

## 4. Repository Discovery Flow

When assigned a task, the AI must follow this exact algorithm before writing code:

1. **Identify Domain & Layer** based on the user request.
2. **Search Repository** for existing implementations (encourages reuse before creation).
3. **Locate Existing Pattern** mapped in the Reference Matrix.
4. **Load Governance Documents** associated with the pattern.
5. **Load Feature Documentation** associated with the pattern.
6. **Begin Task.**

---

## 5. Navigation Matrices

### 5.1 Source of Truth Navigation
| Activity | Required Documents | Optional Documents |
|---|---|---|
| New Feature | Blueprint, Constitution, AI Rulebook | ADRs |
| Bug Fix | Feature Documentation, AI Rulebook | ADRs |
| Database Change | Database Design, Constitution | ADRs |
| Security Update | RBAC, Audit Logging, Rulebook | Blueprint |

### 5.2 Repository Pattern Navigation
Before implementing anything, the AI must locate and reuse these existing patterns:

| Activity | Preferred Reference Pattern |
|---|---|
| New Business Module | `Student` Module |
| CRUD Module | `AcademicYear` Module |
| Soft Delete | `Student` Entity |
| Restore | `Student` Entity |
| Validation | `Student` Validators |
| Authorization | `Authentication` Module |
| Navigation | `Navigation` Module |
| Pagination | Shared Query Infrastructure |
| EF Configuration | Existing Entity Configurations |
| API Controller | `StudentsController` |
| CQRS Handler | Existing Command/Query Handlers |
| Tests | Existing Unit/Integration Tests |

---

## 6. Conflict Resolution Order

If multiple authoritative documents or files conflict, the AI must resolve the conflict using this exact hierarchy (1 overrides 2, etc.):

1. **ERP Master Blueprint** (Overrides everything)
2. **Project Constitution** (Overrides Rulebooks)
3. **Context Documents**
4. **Architecture Decision Records (ADRs)** (Newer ADR overrides older ADR)
5. **Foundation Documentation**
6. **Feature Documentation** (Cannot override architecture)
7. **Roadmaps & Trackers**
8. **Release Notes**
9. **Source Code** (Source code NEVER overrides governance)

---

## 7. Context Refresh & Cache Rules

### Context Refresh Triggers
The AI must flush and reload context when any of the following occur:
* Switching branches.
* Architecture or ERP Blueprint is updated.
* Project Constitution or Governance documents are modified.
* A new ADR is approved.
* A major feature is merged into `develop`.

### Context Cache Rules
* If a long development session remains within the same feature branch and no governance documents have changed, previously loaded context may be reused.
* Reload context only when routing requirements change.

---

## 8. "Routing Stops" (When to Ask for Clarification)

The AI must **stop execution** and ask the user for clarification if it encounters:
* Multiple authoritative documents that fundamentally conflict and cannot be resolved via the hierarchy.
* Missing Feature Documentation for a core module.
* Missing ADR where one is clearly required for a major architectural change.
* Missing dependency documentation.
* Unclear business requirements or architectural ambiguity.

**Do not guess implementations.** 

---

## 9. Future AI Integration

* **Future Governance:** Any new governance documents (e.g., AI Decision Matrix, DevOps Rulebook) must register themselves in this AI Reference Matrix. The matrix will never absorb their responsibilities; it merely routes to them.
* **Antigravity Rules:** Every Antigravity Rule must consult the AI Reference Matrix before loading additional documents.
* **Hardcoding:** Rulebooks and AI Instructions should never hardcode document paths when the matrix can resolve them.

---

## 10. AI Self-Verification Checklist

Before beginning any task, the AI must internally verify:
* [ ] Have I identified the task and its affected domains?
* [ ] Have I searched the repository for existing implementation patterns?
* [ ] Have I determined the correct Context Priority Level?
* [ ] Am I using authoritative sources according to the Conflict Resolution Order?
* [ ] Am I avoiding unnecessary or "Never Load" context?

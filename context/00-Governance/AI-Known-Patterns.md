---
type: metadata
version: 1.0.0
description: "Canonical implementation catalog. Dictates which existing patterns should be reused or extended to eliminate duplication and maintain architectural consistency."
author: "Architecture Team"
status: "Active"
dependencies: ["AI-Reference-Matrix.md", "AI-Decision-Matrix.md"]
---

# AI Known Patterns Catalog

**PURPOSE & SINGLE RESPONSIBILITY:** This catalog exists solely to answer one question: **"Which existing implementation should be reused or extended?"** It never defines architecture, never makes implementation decisions, and does not replace the AI Reference or Decision Matrices. It is purely the repository's canonical implementation library.

---

## 1. Pattern Philosophy & Discovery Rules

* **Reuse before creation**
* **Consistency over innovation**
* **Extend existing patterns**
* **Avoid duplicate solutions**

### Discovery Rules
When assigned an implementation task, the AI must follow this strict sequence:
1. Search this catalog for an applicable pattern.
2. Always prefer **Canonical** patterns.
3. Reuse existing patterns before extending them.
4. Extend existing patterns before creating new ones.
5. Create a new pattern **only** after Architecture Review approval.

---

## 2. Pattern Classification & Maturity

To maintain a clean and searchable catalog, every pattern uses the following classifications:

**Categories:**
* `Foundation` - Core architectural building blocks.
* `Business Module` - Templates for business domain logic.
* `Cross-Cutting` - Reusable platform implementations (auth, logging).
* `Infrastructure` - Persistence and external integrations.
* `Documentation` - Templates for governance and feature docs.
* `Repository` - Git workflows and CI/CD pipelines.
* `Testing` - Reusable test setups and assertions.

**Maturity Levels:**
* `Draft` - Experimental or under review.
* `Recommended` - Good practice, but not strictly enforced.
* `Standard` - Required practice across most modules.
* `Canonical` - The definitive, undisputed implementation. (Always Preferred)
* `Deprecated` - Must not be used for new development.

---

## 3. Cross-Cutting Patterns Library

| Pattern Name | Category | Maturity | Repository Location / Reference | Typical Usage |
|---|---|---|---|---|
| Result Pattern | Cross-Cutting | Canonical | `Classivo.Shared.Result` | Returning success/failure states from Application layer. |
| CQRS via MediatR | Cross-Cutting | Canonical | `Classivo.Application.Behaviors` | Separating Read/Write operations via commands and queries. |
| FluentValidation | Cross-Cutting | Canonical | `Classivo.Application.Validators` | Validating DTOs and Commands before execution. |
| Soft Delete | Cross-Cutting | Canonical | `ISoftDeletable` / EF Global Filters | Ensuring entities are marked deleted, never dropped. |
| Audit Logging | Cross-Cutting | Canonical | `Classivo.Infrastructure.Audit` | Capturing immutable trails of state changes. |
| Pagination | Cross-Cutting | Standard | `Classivo.Shared.Pagination` | Paging large list responses safely. |
| Global Exception Handling | Cross-Cutting | Canonical | `Classivo.Api.Middleware.ExceptionMiddleware` | Centralized catch blocks mapping to standard HTTP responses. |
| Authentication | Cross-Cutting | Canonical | `Classivo.Infrastructure.Identity` | Token validation and user identity resolution. |
| Authorization | Cross-Cutting | Canonical | `Classivo.Infrastructure.Security.RBAC` | Permission-based endpoint protection. |

---

## 4. Business Module Patterns

| Pattern Name | Maturity | Owner | Repo Location | Usage / Extension Guidelines |
|---|---|---|---|---|
| Student Module | Canonical | Feature Team | `Classivo.Domain.Student` | The template for complex, multi-entity aggregate roots. |
| Academic Year | Standard | Feature Team | `Classivo.Domain.Academic` | The template for simple CRUD reference data. |
| Class Room | Standard | Feature Team | `Classivo.Domain.Facility` | The template for resource allocation. |

---

## 5. Documentation, Git & Testing Patterns

**Documentation Patterns (Category: Documentation | Maturity: Canonical)**
* **Feature Documentation:** Must follow `00-Governance/AI-Prompt-Standards.md` templates.
* **Architecture Decision Records (ADR):** Must be placed in `context/00-Governance/ADRs/` with standard status headers.

**Git Patterns (Category: Repository | Maturity: Canonical)**
* **Feature Branch:** `feat/{name}` branched from `develop`.
* **Release Branch:** `release/v{x.y.z}` branched from `main`.

**Testing Patterns (Category: Testing | Maturity: Standard)**
* **Unit Tests:** `xUnit` with `Moq` covering domain logic.
* **Integration Tests:** `Testcontainers` covering DB/API interactions.

---

## 6. Pattern Promotion & Retirement Rules

**Promotion Rules (Graduating to Reusable Pattern)**
A local implementation is promoted to a Catalog Pattern only if it is:
1. Used successfully in multiple modules.
2. Architecture approved.
3. Stable across major releases.
4. Fully documented and tested.
5. Recommended by Architecture Review.

**Retirement Rules**
* **Deprecated:** The pattern is obsolete. AI must not use it for new features, but existing code remains until refactored.
* **Archived:** The pattern is no longer applicable to the repository (e.g., deprecated frameworks).
* **Replaced:** A successor pattern explicitly takes over. The catalog must link to the new Canonical pattern.

---

## 7. Anti-Patterns

The AI is explicitly forbidden from implementing:
1. **Duplicate implementations** of existing logic (e.g., writing a custom string validator when a shared one exists).
2. **Parallel solutions** resolving the same architectural concern.
3. **Copy-paste development** without extracting reusable components.
4. **Ignoring canonical implementations** in favor of AI-generated alternatives.
5. **Creating new patterns** without explicit Architecture Review justification.

---

## 8. Pattern Selection Workflow & AI Checklist

The full AI reasoning engine follows this sequence:
`AI Reference Matrix -> AI Decision Matrix -> AI Known Patterns Catalog -> Execute`

**AI Self-Verification Checklist:**
Before writing code, the AI must verify:
* [ ] Does a Canonical implementation already exist for this requirement?
* [ ] Can I extend an existing pattern instead of building a new one?
* [ ] Am I introducing duplicate logic?
* [ ] Does my implementation match the Canonical reference exactly?
* [ ] If creating a new pattern, do I have explicit Architecture Review approval?

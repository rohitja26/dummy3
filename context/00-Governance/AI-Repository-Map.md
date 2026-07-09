---
type: metadata
version: 1.0.0
description: "Master physical navigation guide. Defines where every architectural component resides within the repository."
author: "Architecture Team"
status: "Active"
dependencies: ["AI-Reference-Matrix.md", "AI-Decision-Matrix.md", "AI-Known-Patterns.md"]
---

# AI Repository Map

**PURPOSE & EVOLUTION PHILOSOPHY:** This is the authoritative map of the physical repository layout. It documents **where things are**, not **how they work**. The map must actively evolve alongside the repository layout.

---

## 1. Repository Overview

| Directory | Purpose |
|---|---|
| `src/` | Production source code organized by Clean Architecture layers. |
| `tests/` | Automated test suites (Unit, Integration, Validation, Architecture). |
| `docs/` | Feature documentation, architecture overviews, and release notes. |
| `context/` | Governance documents, metadata, and core rules. |
| `scripts/` | Build scripts, migrations, and developer tooling. |
| `infrastructure/` | IaC, Terraform, Docker, and environment configurations. |
| `deployment/` | CI/CD pipeline definitions and workflows. |

---

## 2. Clean Architecture & CQRS Map

| Layer | Repository Location | Responsibilities / CQRS Elements |
|---|---|---|
| **Domain** | `src/Classivo.Domain/` | Entities, Value Objects, Domain Events, Enums, Exceptions. |
| **Application** | `src/Classivo.Application/` | Commands, Queries, Handlers, Validators, DTOs, Mappers. |
| **Infrastructure** | `src/Classivo.Infrastructure/`| Auth, Email, External Services, Background Jobs. |
| **Persistence** | `src/Classivo.Persistence/` | DbContext, Repositories, Entity Configurations, Migrations. |
| **API** | `src/Classivo.API/` | Controllers, Endpoints, Middleware, Program.cs, AppSettings. |

---

## 3. Project-to-Project Dependency Boundaries

| Project | Allowed Dependencies | Forbidden Dependencies |
|---|---|---|
| `Classivo.Domain` | None | Absolutely all other projects. |
| `Classivo.Application` | `Classivo.Domain` | `Infrastructure`, `Persistence`, `API`. |
| `Classivo.Persistence` | `Classivo.Application`, `Classivo.Domain` | `API`, `Infrastructure`. |
| `Classivo.Infrastructure` | `Classivo.Application`, `Classivo.Domain` | `API`, `Persistence`. |
| `Classivo.API` | All Projects (via DI composition) | Direct business logic implementation. |
| `Classivo.Tests` | Target Projects | None |

---

## 4. Business Module Map

| Module | Location | Status |
|---|---|---|
| Academic Year | `src/Classivo.Domain/Academic/` | Current |
| Class Room | `src/Classivo.Domain/Facility/` | Current |
| Section | `src/Classivo.Domain/Facility/` | Current |
| Student | `src/Classivo.Domain/Student/` | Current |
| Attendance | TBD | Future |
| Examination | TBD | Future |
| Fees | TBD | Future |
| Staff | TBD | Future |
| Parents | TBD | Future |
| Library | TBD | Future |
| Transport | TBD | Future |

*(Note: Corresponding application logic lives in `src/Classivo.Application/{Module}/`)*

---

## 5. Documentation Directory Map

| Documentation Type | Location |
|---|---|
| ERP Blueprint & Trackers | `context/07-Roadmap/` and root |
| Governance Rules | `context/00-Governance/` |
| ADRs | `context/00-Governance/ADRs/` |
| Feature Documentation | `docs/Features/{ModuleName}/` |
| Release Notes | `docs/Release Notes/` |
| Technical Debt | `docs/Architecture/Technical-Debt-Register.md` |
| Context Index & Manifest | `context/Context-Index.md` & `context/Context-Manifest.md` |

---

## 6. File Placement Rules

When creating new components, the AI must place them strictly in these physical paths:
* **New Entity:** `src/Classivo.Domain/{Module}/Entities/`
* **New Command:** `src/Classivo.Application/{Module}/Commands/`
* **New Query:** `src/Classivo.Application/{Module}/Queries/`
* **New Validator:** `src/Classivo.Application/{Module}/Validators/`
* **New Handler:** Adjacent to the Command/Query or in `Handlers/`.
* **New Migration:** `src/Classivo.Persistence/Migrations/`
* **New Controller:** `src/Classivo.API/Controllers/{Module}Controller.cs`
* **New Feature Documentation:** `docs/Features/{Module}/`
* **New ADR:** `context/00-Governance/ADRs/ADR-{xxx}-{Name}.md`

---

## 7. Testing Map

| Test Type | Location | Target |
|---|---|---|
| Unit Tests | `tests/Classivo.Tests/Unit/` | Domain logic, Application Handlers. |
| Validation Tests | `tests/Classivo.Tests/Validation/` | FluentValidation rules. |
| Integration Tests | `tests/Classivo.Tests/Integration/` | Persistence, External APIs. |
| Architecture Tests | `tests/Classivo.Tests/Architecture/` | Dependency boundaries. |

---

## 8. Repository Naming Standards

| Element | Naming Convention | Example |
|---|---|---|
| Projects | `Classivo.{Layer}` | `Classivo.Application` |
| Namespaces | Matches folder structure exactly | `Classivo.Application.Student.Commands` |
| Classes/Files | PascalCase | `CreateStudentCommand.cs` |
| Branches | `type/topic` | `feat/student-module`, `fix/login-bug` |
| Feature Folders | PascalCase | `Student`, `AcademicYear` |
| ADR Files | `ADR-{NNN}-{Topic}.md` | `ADR-001-CQRS-Pattern.md` |

---

## 9. Repository Growth & Synchronization

* **New Projects:** Must be registered in this map and follow the `Classivo.{Name}` convention.
* **New Modules:** Must establish a dedicated folder in Domain, Application, and API.
* **Map Synchronization:** This map must be explicitly updated whenever a new project is added, a folder is renamed, a module is relocated, or documentation is restructured.

---

## 10. Repository Anti-Patterns

The AI is explicitly forbidden from:
1. **Duplicate Folders:** Creating `Domain/Student` and `Domain/Students`.
2. **Mixed Responsibilities:** Placing DB queries inside Controllers.
3. **Incorrect Project Placement:** Placing DTOs in the Domain layer.
4. **Cross-Layer Dependencies:** Violating the boundaries outlined in Section 3.
5. **Untracked Documentation:** Placing markdown files randomly in `src/`.

---

## 11. Repository Discovery Examples

* **"Create Attendance Module"** -> Place Domain logic in `src/Classivo.Domain/Attendance/`, Application logic in `src/Classivo.Application/Attendance/`, and Controller in `src/Classivo.API/Controllers/AttendanceController.cs`.
* **"Modify Student Query"** -> Look in `src/Classivo.Application/Student/Queries/`.
* **"Add Migration"** -> Run EF tools targeting `src/Classivo.Persistence/`.
* **"Write Integration Test"** -> Place in `tests/Classivo.Tests/Integration/`.

---

## 12. Final AI Navigation Workflow

```text
User Request
      ↓
AI Reference Matrix (Identifies relevant context)
      ↓
AI Repository Map (Provides physical location of context)
      ↓
Locate Files (Agent physically reads files)
      ↓
AI Decision Matrix (Identifies action required)
      ↓
AI Known Patterns (Identifies existing code to reuse)
      ↓
Implementation (Agent writes the code)
```

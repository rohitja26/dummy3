# Context Manifest

The Context Manifest is the authoritative catalog for every Context document, explaining **why** each document exists and how it fits into the architecture.

## 00-Bootstrap
### [AI-ENTRYPOINT.md](AI-ENTRYPOINT.md)
* **Purpose:** Provides every AI assistant with a single, deterministic starting point for understanding and working within the repository.
* **Authority Level:** Bootstrap (Universal Entry Point)
* **Owner:** Architecture Team
* **Dependencies:** 00-ERP-Master-Blueprint.md, README.md, AI-Reference-Matrix.md
* **Consumers:** AI Agents
* **Update Frequency:** Very Low (Only upon core bootstrap process changes)
* **Status:** Approved & Binding

## 00-Governance
### [Project-Constitution.md](00-Governance/Project-Constitution.md)
* **Purpose:** Defines the definitive engineering philosophy, architectural rules, AI operating principles, and development workflows for the ERP.
* **Authority Level:** Top (Governs how the project is engineered)
* **Owner:** Solo Founder / Architect
* **Dependencies:** ERP-Master-Blueprint.md
* **Consumers:** All Developers, AI Agents
* **Update Frequency:** Very Low (Only upon core philosophy changes)
* **Status:** Approved & Binding

### [AI-Development-Rulebook.md](00-Governance/AI-Development-Rulebook.md)
* **Purpose:** Defines the day-to-day operational behavior expected from AI during development (planning, reviewing, testing, verifying).
* **Authority Level:** High (Governs AI operations)
* **Owner:** Solo Founder / Architect
* **Dependencies:** ERP-Master-Blueprint.md, Project-Constitution.md
* **Consumers:** AI Agents
* **Update Frequency:** Very Low
* **Status:** Approved & Binding

### [AI-Prompt-Standards.md](00-Governance/AI-Prompt-Standards.md)
* **Purpose:** Defines exactly how prompts must be structured (Inputs, Outputs, Validation) to interact with AI, eliminating prompt inconsistency.
* **Authority Level:** High (Governs AI prompt templates)
* **Owner:** Solo Founder / Architect
* **Dependencies:** ERP-Master-Blueprint.md, Project-Constitution.md, AI-Development-Rulebook.md
* **Consumers:** Developers, AI Agents
* **Update Frequency:** Low
* **Status:** Approved & Binding

### [AI-Signoff-Automation-Governance.md](00-Governance/AI-Signoff-Automation-Governance.md)
* **Purpose:** The definitive operational handbook for repository verification, maintenance, automation boundaries, and final sign-off.
* **Authority Level:** High (Governs AI validation and repository changes)
* **Owner:** Solo Founder / Architect
* **Dependencies:** ERP-Master-Blueprint.md, Project-Constitution.md, AI-Development-Rulebook.md, AI-Prompt-Standards.md
* **Consumers:** Developers, AI Agents
* **Update Frequency:** Low
* **Status:** Approved & Binding

### [AI-Reference-Matrix.md](00-Governance/AI-Reference-Matrix.md)
* **Purpose:** Master AI navigation engine. Defines mandatory routing, context loading levels, and conflict resolution hierarchies for all AI tasks.
* **Authority Level:** Top (Governs what AI can load)
* **Owner:** Architecture Team
* **Dependencies:** 00-ERP-Master-Blueprint.md, Project-Constitution.md
* **Consumers:** AI Agents
* **Update Frequency:** Medium (As new patterns/modules are added)
* **Status:** Approved & Binding

### [AI-Decision-Matrix.md](00-Governance/AI-Decision-Matrix.md)
* **Purpose:** Master AI decision engine. Determines exactly what actions the AI must perform based on the task, eliminating ambiguity and centralizing development decisions.
* **Authority Level:** Top (Governs what AI must do)
* **Owner:** Architecture Team
* **Dependencies:** Project-Constitution.md, AI-Development-Rulebook.md, AI-Reference-Matrix.md
* **Consumers:** AI Agents
* **Update Frequency:** Medium (As new decision scenarios arise)
* **Status:** Approved & Binding

### [AI-Known-Patterns.md](00-Governance/AI-Known-Patterns.md)
* **Purpose:** Canonical implementation catalog. Dictates which existing patterns should be reused or extended to eliminate duplication and maintain architectural consistency.
* **Authority Level:** Top (Governs what AI must reuse)
* **Owner:** Architecture Team
* **Dependencies:** AI-Reference-Matrix.md, AI-Decision-Matrix.md
* **Consumers:** AI Agents
* **Update Frequency:** High (Continuously updated as new patterns graduate)
* **Status:** Approved & Binding

### [AI-Repository-Map.md](00-Governance/AI-Repository-Map.md)
* **Purpose:** Master physical navigation guide. Defines exactly where every architectural component resides within the repository.
* **Authority Level:** Top (Governs where things live)
* **Owner:** Architecture Team
* **Dependencies:** AI-Reference-Matrix.md, AI-Decision-Matrix.md, AI-Known-Patterns.md
* **Consumers:** AI Agents
* **Update Frequency:** Medium (Updated upon repository restructuring or new modules)
* **Status:** Approved & Binding

## 01-Business
### [01-BRD-School-Management-System.md](01-Business/01-BRD-School-Management-System.md)
* **Purpose:** Defines exactly what the platform must do, business goals, and explicit out-of-scope items.
* **Authority Level:** Top (Dictates requirements to all other docs)
* **Owner:** Solo Founder / Architect
* **Dependencies:** None
* **Consumers:** HLD, Roadmap
* **Update Frequency:** Low (Only when core business requirements change)
* **Status:** Draft for Review

## 02-Architecture
### [02-HLD-School-Management-System.md](02-Architecture/02-HLD-School-Management-System.md)
* **Purpose:** Maps business requirements to system components and core architectural decisions.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD
* **Consumers:** LLD, DB Design, Frontend, API
* **Update Frequency:** Low
* **Status:** Draft for Review

### [03-LLD-School-Management-System.md](02-Architecture/03-LLD-School-Management-System.md)
* **Purpose:** Defines the domain entities, behaviors, and invariants based on the HLD.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD
* **Consumers:** DB Design, Security, API
* **Update Frequency:** Medium (As domain complexity grows)
* **Status:** Draft for Review

## 03-Data
### [04-Database-Design-School-Management-System.md](03-Data/04-Database-Design-School-Management-System.md)
* **Purpose:** Outlines the schema, persistence logic, global query filters, and EF Core implementation.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD, 03-LLD
* **Consumers:** Security, API, Audit Logging
* **Update Frequency:** Medium
* **Status:** Draft for Review

## 04-Security
### [05-RBAC-Permissions-School-Management-System.md](04-Security/05-RBAC-Permissions-School-Management-System.md)
* **Purpose:** Defines the permission boundaries, predefined roles, and security authorization model.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD, 03-LLD, 04-Database-Design
* **Consumers:** Frontend, API
* **Update Frequency:** Low
* **Status:** Draft for Review

### [08-Audit-Logging-Design-School-Management-System.md](04-Security/08-Audit-Logging-Design-School-Management-System.md)
* **Purpose:** Formalizes the audit strategy and domain event mechanisms for immutable trails.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD, 03-LLD, 04-Database-Design
* **Consumers:** Developers implementing CQRS
* **Update Frequency:** Low
* **Status:** Draft for Review

## 05-Frontend
### [06-Frontend-Architecture-School-Management-System.md](05-Frontend/06-Frontend-Architecture-School-Management-System.md)
* **Purpose:** Provides the structural UI architecture (e.g., React/SPA vs MVC) and routing conventions.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD, 05-RBAC-Permissions
* **Consumers:** API Design
* **Update Frequency:** Low
* **Status:** Draft for Review

## 06-Platform
### [07-API-Design-School-Management-System.md](06-Platform/07-API-Design-School-Management-System.md)
* **Purpose:** Defines REST API standards, request/response formats, error handling, and routing.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD, 03-LLD, 05-RBAC-Permissions, 06-Frontend
* **Consumers:** Developers implementing Controllers/Handlers
* **Update Frequency:** Low
* **Status:** Draft for Review

### [09-Deployment-DevOps-School-Management-System.md](06-Platform/09-Deployment-DevOps-School-Management-System.md)
* **Purpose:** Details hosting strategies, CI/CD pipelines, environment scaling, and configuration.
* **Authority Level:** High
* **Owner:** Solo Founder / Architect
* **Dependencies:** 01-BRD, 02-HLD, 05-RBAC-Permissions, 07-API-Design, 08-Audit-Logging-Design
* **Consumers:** DevOps/Infrastructure
* **Update Frequency:** Low
* **Status:** Draft for Review

## 07-Roadmap
### [10-Roadmap-Tracker-School-Management-System.md](07-Roadmap/10-Roadmap-Tracker-School-Management-System.md)
* **Purpose:** Tracks implementation phases, milestones, features mapped against the project plan.
* **Authority Level:** Medium (Implementation detail)
* **Owner:** Solo Founder / Architect
* **Dependencies:** All preceding documents (01-09)
* **Consumers:** AI/Developers tracking progress
* **Update Frequency:** High (Continuously updated per sprint)
* **Status:** Draft for Review

## 08-Change-Requests
### [CHG-001-Navigation-Management-Module.md](08-Change-Requests/CHG-001-Navigation-Management-Module.md)
* **Purpose:** Logs formally approved architectural change requests, bridging new requirements into the system.
* **Authority Level:** High (Overrides affected sections in foundational docs)
* **Owner:** Solo Founder / Architect
* **Dependencies:** None
* **Consumers:** All foundational documents
* **Update Frequency:** Once (Immutable after approval)
* **Status:** Approved

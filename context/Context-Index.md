# Context Index

This is the master index for navigating the Classivo School Management System ERP context documentation.

## AI Repository Entry Point

* [AI-ENTRYPOINT.md](AI-ENTRYPOINT.md)

## Governance Inventory (v1.0.0 Frozen)

The following documents comprise the permanently established Governance Foundation:
* [ERP-Master-Blueprint.md](../ERP-Master-Blueprint.md)
* [Project-Constitution.md](00-Governance/Project-Constitution.md)
* [AI-Development-Rulebook.md](00-Governance/AI-Development-Rulebook.md)
* [AI-Prompt-Standards.md](00-Governance/AI-Prompt-Standards.md)
* [AI-Signoff-Automation-Governance.md](00-Governance/AI-Signoff-Automation-Governance.md)
* [AI-Reference-Matrix.md](00-Governance/AI-Reference-Matrix.md)
* [AI-Decision-Matrix.md](00-Governance/AI-Decision-Matrix.md)
* [AI-Known-Patterns.md](00-Governance/AI-Known-Patterns.md)
* [AI-Repository-Map.md](00-Governance/AI-Repository-Map.md)
* [Context-Index.md](Context-Index.md)
* [Context-Manifest.md](Context-Manifest.md)

## Document Index

| Document | Category | Purpose | Dependencies |
|---|---|---|---|
| [AI-ENTRYPOINT.md](AI-ENTRYPOINT.md) | Repository Entry Point | Universal starting point for all AI assistants | 00-ERP-Master-Blueprint.md, README.md, AI-Reference-Matrix.md |
| [Project-Constitution.md](00-Governance/Project-Constitution.md) | Governance | Defines the core engineering philosophy, AI governance, and development workflows | ERP-Master-Blueprint.md |
| [AI-Development-Rulebook.md](00-Governance/AI-Development-Rulebook.md) | Governance | Operational handbook detailing how AI must behave during development | ERP-Master-Blueprint.md, Project-Constitution.md |
| [AI-Prompt-Standards.md](00-Governance/AI-Prompt-Standards.md) | Governance | Standardizes the structure, metadata, and lifecycle of all AI prompts | ERP-Master-Blueprint.md, AI-Development-Rulebook.md |
| [AI-Signoff-Automation-Governance.md](00-Governance/AI-Signoff-Automation-Governance.md) | Governance | Defines how AI verifies, approves, merges, releases, and maintains the repository | ERP-Master-Blueprint.md, AI-Prompt-Standards.md |
| [AI-Reference-Matrix.md](00-Governance/AI-Reference-Matrix.md) | Governance | Master navigation engine that determines mandatory context loading and routing for all AI development tasks | 00-ERP-Master-Blueprint.md, Project-Constitution.md |
| [AI-Decision-Matrix.md](00-Governance/AI-Decision-Matrix.md) | Governance | Master AI decision engine determining explicit development actions | AI-Reference-Matrix.md, Project-Constitution.md |
| [AI-Known-Patterns.md](00-Governance/AI-Known-Patterns.md) | Governance | Canonical implementation catalog identifying reusable patterns to prevent duplicate logic | AI-Reference-Matrix.md, AI-Decision-Matrix.md |
| [AI-Repository-Map.md](00-Governance/AI-Repository-Map.md) | Governance | Master physical navigation guide locating all architectural components within the repository | AI-Reference-Matrix.md, AI-Decision-Matrix.md, AI-Known-Patterns.md |
| [01-BRD-School-Management-System.md](01-Business/01-BRD-School-Management-System.md) | Business | Defines business goals and functional requirements | None |
| [02-HLD-School-Management-System.md](02-Architecture/02-HLD-School-Management-System.md) | Architecture | High-level system design | 01-BRD |
| [03-LLD-School-Management-System.md](02-Architecture/03-LLD-School-Management-System.md) | Architecture | Low-level domain model and behaviors | 01-BRD, 02-HLD |
| [04-Database-Design-School-Management-System.md](03-Data/04-Database-Design-School-Management-System.md) | Data | Schema and persistence design | 01-BRD, 02-HLD, 03-LLD |
| [05-RBAC-Permissions-School-Management-System.md](04-Security/05-RBAC-Permissions-School-Management-System.md) | Security | Role and permission design | 01-BRD, 02-HLD, 03-LLD, 04-Database-Design |
| [08-Audit-Logging-Design-School-Management-System.md](04-Security/08-Audit-Logging-Design-School-Management-System.md) | Security | Audit strategy and event structures | 01-BRD, 02-HLD, 03-LLD, 04-Database-Design |
| [06-Frontend-Architecture-School-Management-System.md](05-Frontend/06-Frontend-Architecture-School-Management-System.md) | Frontend | UI architecture | 01-BRD, 02-HLD, 05-RBAC-Permissions |
| [07-API-Design-School-Management-System.md](06-Platform/07-API-Design-School-Management-System.md) | Platform | REST API standards | 01-BRD, 02-HLD, 03-LLD, 05-RBAC-Permissions, 06-Frontend |
| [09-Deployment-DevOps-School-Management-System.md](06-Platform/09-Deployment-DevOps-School-Management-System.md) | Platform | Deployment environments | 01-BRD, 02-HLD, 05-RBAC-Permissions, 07-API-Design, 08-Audit-Logging-Design |
| [10-Roadmap-Tracker-School-Management-System.md](07-Roadmap/10-Roadmap-Tracker-School-Management-System.md) | Roadmap | Phased implementation tracker | All preceding (01-09) |
| [CHG-001-Navigation-Management-Module.md](08-Change-Requests/CHG-001-Navigation-Management-Module.md) | Change Requests | Approved architectural changes | None |

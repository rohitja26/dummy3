---
type: metadata
version: 1.0.0
description: "Universal bootstrap document for all AI assistants working within the repository."
author: "Architecture Team"
status: "Active"
dependencies: ["00-Governance/00-ERP-Master-Blueprint.md", "README.md", "00-Governance/AI-Reference-Matrix.md"]
---

# AI Repository Entry Point & Bootstrap

## 1. Purpose
This document is the mandatory starting point for every AI assistant operating within the Classivo ERP repository. It orchestrates the initial repository bootstrap and ensures AI assistants deterministically locate the correct context without duplicating governance rules.

## 2. Scope (When Not to Use This Document)
This document is designed **exclusively for the initial repository bootstrap phase**. 
Do **not** consult this document if:
* You are continuing an already bootstrapped session.
* You are fulfilling small follow-up requests within the same conversation.
* Your context and boundaries have already been established by the AI Reference Matrix.

## 3. Responsibilities
**Responsibilities:**
* Bootstrap initial repository understanding.
* Route AI to the correct governance documents.
* Establish the foundational context loading process.

**Not Responsible For:**
* Architecture decisions.
* Implementation guidance.
* Decision making.
* Verification.
* Sign-off.

## 4. Repository Overview
Classivo is a multi-tenant Enterprise Resource Planning (ERP) platform built with .NET. It enforces Clean Architecture and CQRS principles. 
*For complete architectural information and system definitions, refer immediately to `00-Governance/00-ERP-Master-Blueprint.md`.*

## 5. Bootstrap Workflow
When initializing a new session, follow this exact sequence:
```text
Start
  ↓
Read ERP Master Blueprint
  ↓
Read Context README
  ↓
Consult AI Reference Matrix
  ↓
The AI Reference Matrix determines which additional documents must be loaded based on the current task.
```

## 6. Governance Dependency Diagram
The bootstrap orchestrates the governance framework as follows:

```text
AI Entry Point
      │
      ▼
ERP Master Blueprint
      │
      ▼
Context README
      │
      ▼
AI Reference Matrix
      │
      ├── Project Constitution
      ├── AI Decision Matrix
      ├── AI Known Patterns
      ├── AI Repository Map
      ├── AI Development Rulebook
      ├── AI Prompt Standards
      └── AI Sign-off Governance
```

## 7. Bootstrap Principles
* **Always begin with the AI Reference Matrix:** Once the blueprint is read, the Reference Matrix drives all context routing.
* **Never bypass the Source of Truth hierarchy.**
* **Never load unnecessary context:** Only load the documents required for the active task.
* **Never duplicate governance logic:** Rely exclusively on the authoritative documents.

## 8. Context Loading Policy
Do not guess which documents are required for a task. **You must consult the `00-Governance/AI-Reference-Matrix.md`** to determine the exact list of required governance, architecture, and documentation files for any specific development task (e.g., creating a module, fixing a bug, adding a migration).

## 9. Version Compatibility
* **Bootstrap Version:** v1.0.0
* **Compatible Governance Version:** v1.0.0+

## 10. Bootstrap Checklist
Before beginning implementation, mentally complete this checklist:
- [ ] Have I read the ERP Master Blueprint?
- [ ] Have I consulted the AI Reference Matrix for this specific task?
- [ ] Have I loaded the exact documents required by the Reference Matrix?
- [ ] Do I understand the boundaries of the task?

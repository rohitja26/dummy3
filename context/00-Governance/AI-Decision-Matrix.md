---
type: metadata
version: 1.0.0
description: "Master AI decision engine. Determines exactly what actions the AI must perform based on the task, eliminating ambiguity and centralizing development decisions."
author: "Architecture Team"
status: "Active"
dependencies: ["Project-Constitution.md", "AI-Development-Rulebook.md", "AI-Reference-Matrix.md"]
---

# AI Decision Matrix

**PURPOSE & RELATIONSHIP BOUNDARIES:** While the AI Reference Matrix determines **where** the AI should look for context, the AI Decision Matrix explicitly answers: **"What action should be taken?"** 
It does **not** duplicate responsibilities owned by the ERP Master Blueprint, Project Constitution, AI Development Rulebook, AI Prompt Standards, AI Reference Matrix, or AI Sign-off Governance. It is the single operational decision engine for all development actions.

---

## 1. Decision Philosophy & Flow

* **Consistency over assumptions**
* **Deterministic outcomes**
* **One decision path**
* **Reuse before creation**
* **Governance before implementation**

### Decision Flow Algorithm

```text
User Request
    ↓
Identify Change Type
    ↓
Determine Risk Classification & Priority
    ↓
Determine Required Documentation Updates
    ↓
Determine Required Tests
    ↓
Determine Required Reviews
    ↓
Determine Required Git Workflow
    ↓
Determine Required Sign-off
    ↓
Execute
```

---

## 2. Change Type Matrix (Priority & Risk)

| Change Type | Priority Level | Risk Level | Description |
|---|---|---|---|
| New Module | High | Architectural | Brand new business capability |
| New Feature | Medium | Medium | Addition to an existing module |
| Enhancement | Low | Low | Improvement of existing feature |
| Bug Fix | Critical | Low | Remediation of unexpected behavior |
| Refactoring | Medium | Medium | Internal restructuring without logic change |
| Performance Optimization | Medium | High | Changes targeting execution speed/efficiency |
| Security Improvement | Critical | Architectural | RBAC, encryption, or vulnerability fixes |
| Documentation-only Change | Low | Low | Typos, context updates |
| Governance Change | High | Architectural | Modifications to 00-Governance/ |
| Database Change | High | Architectural | Schema, constraints, or migrations |
| API Change | High | Architectural | Controller routes, DTOs, request/response formats |
| Architecture Change | Critical | Architectural | New patterns, infrastructure, or middleware |
| Breaking Change | Critical | Architectural | Non-backwards-compatible modification |
| Hotfix | Critical | High | Emergency production patch |
| Release Preparation | High | Low | Tagging, versioning, baselining |
| Technical Debt Resolution | Medium | Medium | Removing legacy or inefficient implementations |

---

## 3. Documentation Decision Matrix

*For every change type, determine exactly what documentation must be produced or updated.*

| Change Type | ERP Blueprint | Feature Docs | ADR | Tracker | Release Notes | Tech Debt Reg. |
|---|---|---|---|---|---|---|
| New Module | Update | Create | Create | Update | Update | Not Required |
| New Feature | Update | Create | Update | Update | Update | Not Required |
| Enhancement | Not Required | Update | Not Required | Update | Update | Not Required |
| Bug Fix | Not Required | Update | Not Required | Update | Update | Not Required |
| Refactoring | Not Required | Not Required | Not Required | Update | Not Required | Update |
| Performance | Not Required | Update | Update | Update | Update | Update |
| Security | Update | Update | Create | Update | Update | Not Required |
| Doc Change | Not Required | Update | Not Required | Not Required | Not Required | Not Required |
| Governance | Update | Not Required | Create | Update | Update | Not Required |
| Database | Update | Update | Create | Update | Update | Not Required |
| API Change | Update | Update | Create | Update | Update | Not Required |
| Architecture | Update | Update | Create | Update | Update | Update |
| Breaking | Update | Update | Create | Update | Update | Not Required |
| Hotfix | Not Required | Update | Update | Update | Update | Update |
| Release Prep | Update | Not Required | Not Required | Update | Create | Not Required |
| Tech Debt | Not Required | Update | Not Required | Update | Not Required | Update |

*(Note: Architecture Index, Context Index, and Context Manifest must be Updated whenever any new document is Created.)*

---

## 4. Git Decision Matrix

| Change Type | Branch Requirement | Branch Naming Convention | Integration Branch | Merge Strategy | Release Tag? |
|---|---|---|---|---|---|
| New Module | Branch Required | `feat/mod-{name}` | `develop` | No-FF Merge | No |
| New Feature | Branch Required | `feat/ft-{name}` | `develop` | No-FF Merge | No |
| Enhancement | Branch Required | `feat/enh-{name}` | `develop` | Squash Merge | No |
| Bug Fix | Branch Required | `fix/{name}` | `develop` | Squash Merge | No |
| Refactoring | Branch Required | `refactor/{name}` | `develop` | Squash Merge | No |
| Architecture | Branch Required | `feat/arch-{name}` | `develop` | No-FF Merge | No |
| Governance | Branch Required | `feat/gov-{name}` | `feat/project-gov...` | No-FF Merge | Tag Baseline |
| Breaking | Stacked Branches | `feat/break-{name}` | `develop` | No-FF Merge | Major Tag |
| Hotfix | Recovery Branch | `hotfix/{name}` | `main` & `develop` | Cherry-pick / Squash | Patch Tag |
| Release Prep | Release Branch | `release/v{x.y.z}` | `main` | No-FF Merge | Minor/Major Tag |

---

## 5. Testing Decision Matrix

| Change Type | Unit Tests | Validation Tests | Integration Tests | Architecture Tests | Regression Testing |
|---|---|---|---|---|---|
| New Module | Required | Required | Required | Required | Full Suite |
| New Feature | Required | Required | Required | Not Required | Module Suite |
| Enhancement | Required | Required | Required | Not Required | Module Suite |
| Bug Fix | Required | Not Required | Required | Not Required | Affected Paths |
| Refactoring | Update Existing | Update Existing | Update Existing | Required | Full Suite |
| Performance | Update Existing | Not Required | Required | Not Required | Full Suite |
| Security | Required | Required | Required | Required | Full Suite |
| Database | Not Required | Not Required | Required | Not Required | Full Suite |
| API Change | Required | Required | Required | Not Required | Full Suite |
| Architecture | Required | Required | Required | Required | Full Suite |

---

## 6. Escalation Matrix

When the AI encounters these triggers, it must **stop and request user approval**.

| Trigger | Reason | AI Action | User Approval Required | Resume Condition |
|---|---|---|---|---|
| Architecture Conflict | Blueprint contradicts requested implementation | Halt execution | Yes (ADR or Blueprint Update) | Conflict is resolved or overridden |
| Missing Context | Essential Context Document missing | Halt execution | Yes (Provide Context) | Missing context supplied |
| Missing ADR | Major architectural shift requested without an ADR | Halt execution | Yes (Draft ADR) | ADR Approved |
| Breaking Change | Change breaks existing consumer contracts | Halt execution | Yes (Review Impact) | Breaking change authorized |
| Database Redesign | Deletion or massive refactoring of tables | Halt execution | Yes (Review Schema) | Schema authorized |
| Security Changes | Changes to RBAC, Auth, or Cryptography | Halt execution | Yes (Security Review) | Security sign-off provided |

---

## 7. Repository Governance & Version Updates

### Schedule & Triggers
* **Repository Cleanup:** Triggered after every merged Release Branch.
* **Housekeeping:** Triggered after every major feature merge.
* **Documentation Sync:** Triggered alongside every Pull Request to `develop`.
* **Context Refresh:** Triggered when switching branches or modifying governance documents.

### Version Governance
This **AI Decision Matrix** must be explicitly updated when:
* A new governance document is introduced.
* A new release workflow or branching strategy is defined.
* A new documentation type or testing strategy is mandated.
* The repository workflow fundamentally changes.

---

## 8. AI Self-Decision Checklist

Before taking action, the AI must verify:
* [ ] What is the Change Type, Priority, and Risk?
* [ ] Which specific documentation artifacts must I Create or Update?
* [ ] What is the Git branching and merging strategy for this task?
* [ ] What tests am I required to write or update?
* [ ] Have I hit any Escalation Triggers that require stopping and asking the user?

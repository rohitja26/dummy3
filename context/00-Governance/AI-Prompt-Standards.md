**Status:** Approved & Binding
**Version:** 1.0.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** ERP-Master-Blueprint.md, Project-Constitution.md, AI-Development-Rulebook.md
**Referenced By:** All AI-assisted development operations

# AI Prompt Standards & Templates
## Classivo School Management System ERP

---

## 1. Purpose

The **AI Prompt Standards & Templates** document standardizes every interaction between the developer and AI across the Classivo ERP lifecycle. 

* The **ERP Master Blueprint** defines **what** is built.
* The **Project Constitution** defines **how engineering is governed**.
* The **AI Development Rulebook** defines **how the AI must operate**.
* This **AI Prompt Standards** document defines **how prompts themselves must be structured**, ensuring consistency, completeness, and predictable outputs across all future development.

Every future prompt must conform to these standards, utilizing reusable, generic templates rather than feature-specific instructions.

---

## 2. Prompt Philosophy

Every prompt constructed for this project must adhere to the following principles:
* **Clarity:** The objective must be unmistakable.
* **Completeness:** All necessary context and constraints must be explicitly provided.
* **Predictability:** The prompt must reliably produce the same structural output every time.
* **Consistency:** The formatting, tone, and directives must remain uniform across all lifecycle phases.
* **Reusability:** Templates must be generic and applicable to any feature or module.
* **Minimal Ambiguity:** The AI must never be left to assume missing business requirements or architectural choices.

---

## 3. Prompt Lifecycle & Dependencies

Prompts map directly to the Mandatory Development Workflow. Each prompt inherently depends on the successful completion of the preceding phase:

**Planning Prompt** *(Depends on: Requirements)*
↓
**Architecture Review Prompt** *(Depends on: Planning)*
↓
**Implementation Prompt** *(Depends on: Approved Implementation Plan)*
↓
**Walkthrough Prompt** *(Depends on: Implementation)*
↓
**Verification Prompt** *(Depends on: Walkthrough)*
↓
**Sign-off Prompt** *(Depends on: Verification)*
↓
**Housekeeping Prompt** *(Depends on: Sign-off)*

---

## 4. Prompt Selection Matrix

To eliminate ambiguity, AI and developers must strictly select prompts based on the current situation:

| Situation | Official Prompt Template |
| --- | --- |
| New Feature | Planning Prompt |
| New Module | Planning Prompt |
| Architecture Change | Architecture Review Prompt |
| Bug Fix | Implementation Prompt |
| Documentation Update | Documentation Prompt |
| Branch Approval | Sign-off Prompt |
| Repository Cleanup | Housekeeping Prompt |

---

## 5. AI Prompt Construction Rules

Every official prompt must be constructed with a consistent, predictable structure. 

All prompts **must** include:
* **Goal:** The specific outcome required.
* **Scope:** The boundaries of the work.
* **Out of Scope:** Explicitly what must *not* be touched.
* **Dependencies:** Pre-requisite files, modules, or prior approvals.
* **Constraints:** Architectural or business rules that apply.
* **Verification Plan:** How the success of the prompt's output will be measured.
* **Expected Deliverables:** The exact files, artifacts, or code blocks to be produced.

Prompts are **strictly prohibited** from:
* Combining multiple lifecycle phases into one prompt (e.g., Implementation + Sign-off).
* Mixing Implementation and Review.
* Mixing Walkthrough and Sign-off.
* Containing hidden assumptions or undefined objectives.

---

## 6. Prompt Validation Rules

Before executing any prompt, the AI must internally validate that the prompt contains all mandatory information:
1. Is the Goal defined?
2. Is the Scope defined?
3. Is the Out of Scope defined?
4. Are Dependencies listed?
5. Is the Verification plan included?
6. Are the Expected Deliverables defined?
7. Is the required Context identified?

If any of these are missing, the AI must pause and request the missing information before proceeding.

---

## 7. Prompt Anti-Patterns & Anti-Duplication Rules

To maintain repository hygiene and avoid context bloat, AI must strictly avoid these anti-patterns:
* **Vague Prompts:** E.g., "Fix the bug in the auth module".
* **Missing Scope / Constraints:** E.g., Failing to mention Clean Architecture boundaries.
* **Missing Verification:** E.g., Implementing code without instructions for tests.
* **Mixed Responsibilities:** E.g., Doing Planning and Implementation in one step.
* **Feature-Specific Templates:** E.g., Hardcoding feature details into the reusable prompt standard itself.

**Anti-Duplication:**
AI must never generate duplicate lifecycle artifacts. This includes explicitly prohibiting:
* Duplicate Walkthroughs
* Duplicate Trackers
* Duplicate ADRs
* Duplicate Sign-off documents
* Duplicate Housekeeping activities

---

## 8. Prompt Metadata Standards

Every official prompt template must begin with a standardized metadata block to keep it self-describing and maintainable:
* **Purpose:** What the prompt achieves.
* **Inputs:** What context/files must be provided to the AI.
* **Outputs:** What the AI is expected to produce.
* **Dependencies:** Which phase must be completed first.
* **Version:** The template version.
* **Status:** Draft / Active / Deprecated.
* **Owner:** The maintainer of the prompt.

---

## 9. Standard Prompt Naming

AI must only use official, standardized names for prompts. Inventing new names is prohibited.
* Planning Prompt
* Architecture Review Prompt
* Implementation Prompt
* Walkthrough Prompt
* Verification Prompt
* Sign-off Prompt
* Housekeeping Prompt

---

## 10. Prompt Versioning

Prompt templates are living governance documents.
* **Template Lifecycle:** Draft → Active → Deprecated.
* **Deprecation Policy:** Old prompts must be explicitly marked deprecated in the Catalog.
* **Replacement Strategy:** New versions replace old versions seamlessly.
* **Backward Compatibility:** Prompts should remain compatible with older features.
* **Governance Approval:** Changes to prompt templates require an Architecture Review and ADR.

---

## 11. Official Prompt Library

### Planning
* **Planning Prompt**
  * *Inputs:* Requirements, ERP Master Blueprint, Context Documents, Existing Architecture.
  * *Outputs:* Discovery Report, Gap Analysis, Risks, Recommendations.
* **Discovery Prompt**
  * *Inputs:* Codebase state, target module.
  * *Outputs:* Dependency map, existing pattern analysis.

### Implementation
* **Implementation Prompt**
  * *Inputs:* Approved Implementation Plan.
  * *Outputs:* Code Changes, Documentation Changes, Test Coverage.
* **Refactoring Prompt**
  * *Inputs:* Existing code, Technical Debt Register, Target pattern.
  * *Outputs:* Refactored code, tests, updated documentation.

### Review
* **Architecture Review Prompt**
  * *Inputs:* Proposed design, Project Constitution.
  * *Outputs:* Architecture validation, dependency check, risk assessment.
* **Verification Prompt**
  * *Inputs:* Walkthrough, Repository Status, Test Results.
  * *Outputs:* Verification Summary, Findings, Risks, Approval Recommendation.

### Documentation
* **ADR Prompt**
  * *Inputs:* Decision context, alternatives considered.
  * *Outputs:* Standardized Architecture Decision Record.
* **Documentation Review Prompt**
  * *Inputs:* Target documentation, governance indexes.
  * *Outputs:* Consistency audit, metadata validation.

### Governance
* **Sign-off Prompt**
  * *Inputs:* Verification report, test suite results, repository status.
  * *Outputs:* Formal Sign-off Document, Merge Readiness confirmation.
* **Housekeeping Prompt**
  * *Inputs:* Signed-off feature branch.
  * *Outputs:* Updated Context Index, Manifest, Architecture Index, Release Notes.
* **Release Review Prompt**
  * *Inputs:* Changelog, merged features.
  * *Outputs:* Semantic version tag recommendation, deployment checklist.

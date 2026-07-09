**Status:** Approved & Binding
**Version:** 1.0.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** ERP-Master-Blueprint.md, Project-Constitution.md, AI-Development-Rulebook.md, AI-Prompt-Standards.md
**Referenced By:** All AI-assisted verification, sign-off, and repository operations

# AI Sign-off, Automation & Repository Governance
## Classivo School Management System ERP

---

## 1. Purpose

This document establishes the finalized governance loop for the Classivo ERP project. It standardizes how AI performs architecture verification, authorizes branch sign-off, orchestrates repository housekeeping, prepares semantic releases, and maintains absolute repository cleanliness over the lifetime of the project.

---

## 2. Governance Document Relationship

This document completes the core governance stack, creating a fully bounded ecosystem:

* **ERP Master Blueprint** → defines **what** we build.
* **Project Constitution** → defines **how** engineering is governed.
* **AI Development Rulebook** → defines **how AI operates**.
* **AI Prompt Standards** → defines **how AI is instructed**.
* **AI Sign-off, Automation & Repository Governance** → defines **how AI verifies, approves, merges, releases, and maintains the repository**.

Together, these five pillars eliminate ambiguity from AI-assisted development.

---

## 3. Sign-off Philosophy

Sign-off is not merely a formality. It is an unyielding quality gate. An AI agent must never grant sign-off or recommend merging unless absolute compliance with the entire governance stack has been cryptographically, contextually, and architecturally verified. Verification must prioritize structural integrity over feature velocity.

---

## 4. Mandatory Architecture Verification

Before approving any branch, AI must verify compliance with:
* **Clean Architecture:** Domain isolation, Application orchestration, Infrastructure encapsulation.
* **CQRS:** Strict separation of MediatR Commands and Queries.
* **Dependency Direction:** Dependencies point inward; outer layers depend on inner abstractions.
* **Authorization:** Role/Permission policies applied correctly at the API layer.
* **Validation:** FluentValidation present for all inbound requests.
* **Result Pattern:** Use of `Result<T>` instead of throwing exceptions for logic errors.
* **EF Core:** Migration idempotency and correct mapping.
* **ADR Requirements:** If architectural patterns deviated, an ADR must exist.
* **Technical Debt:** Any known gaps must be recorded in the Technical Debt Register.

---

## 5. Mandatory Repository Verification

Beyond compilation, the Git repository must remain pristine. Verify:
* **Clean Working Tree:** No untracked, orphaned, or uncommitted files.
* **Branch Naming:** Conforms to `feat/*`, `fix/*`, or `docs/*` conventions.
* **Commit Conventions:** Follows semantic commit messages (e.g., `feat(auth): add login`).
* **Linear History:** History conforms to the approved stacked branching workflow. No tangled merges.
* **No Stale Branches:** Housekeeping must identify and remove merged branches.
* **No Duplication:** Absolutely no duplicate governance documents or ADRs are present.

---

## 6. Documentation Verification

Code without context is legacy code. AI must verify that:
* Feature Documentation accurately reflects the implemented code.
* Task Trackers are completely updated and finalized.
* Relevant ADRs are linked and marked 'Accepted'.
* The **Context Index** and **Context Manifest** contain accurate metadata blocks.
* Any impact to the **ERP Master Blueprint** has been surfaced and discussed.
* The **Architecture Index** is synchronized with new modules.

---

## 7. Testing Verification

All verification gates require passing tests:
* **Build:** The solution compiles without warnings.
* **Unit Tests:** Domain logic and Application handlers are covered.
* **Validation Tests:** FluentValidation rules are verified.
* **Integration Tests:** Database and API boundaries operate correctly.
* **Architecture Tests:** NetArchTest guards prevent Clean Architecture boundary violations.

---

## 8. Release Verification

Releases must follow strict Semantic Versioning and tagging rules:
* **SemVer Increments:** `MAJOR` for breaking changes, `MINOR` for features, `PATCH` for fixes.
* **Git Tags:** Must use the format `vX.Y.Z` (e.g., `v1.2.0`).
* **Release Notes:** Must be generated summarizing all changes since the last tag.
* **Release Policies:**
  * *Foundation Releases:* Structural changes (e.g., Auth, Database).
  * *Business Releases:* Functional modules (e.g., Student, Academics).
  * *Governance Releases:* Pure documentation/rule updates (often separated from code tags).

---

## 9. Automation Boundaries

To maintain safety and repository integrity, rigid boundaries apply to AI automation:

### AI MAY AUTOMATICALLY:
* Update task trackers.
* Update Context Indexes and Manifests.
* Update housekeeping documentation (Technical Debt, Changelogs).
* Generate Walkthroughs and Architecture Verification reports.
* Generate Sign-off documentation.

### AI MUST NEVER AUTOMATICALLY:
* Merge branches (requires human execution/approval).
* Delete remote branches.
* Rewrite Git history (e.g., `git reset --hard` without extreme caution/approval).
* Change architectural constraints.
* Modify the ERP Master Blueprint.
* Approve breaking architectural changes.

---

## 10. Documentation Synchronization Matrix

During Housekeeping, AI must update documentation based strictly on this matrix:

| Change Type | Documents Requiring Synchronization |
|---|---|
| **Feature Implementation** | Context Index, Context Manifest, Feature Docs, Walkthrough, Sign-off |
| **Foundation Enhancement** | Architecture Index, Context Index, ADR, Walkthrough, Sign-off |
| **Governance Update** | Context Index, Context Manifest, Walkthrough, Sign-off |
| **Breaking Architecture** | ERP Blueprint (Proposal), ADR, Arch Index, Project Constitution |
| **New Release** | Release Notes, Changelog, Semantic Git Tag |
| **Technical Debt** | Technical Debt Register |
| **Change Request** | Active Task Trackers |

---

## 11. Branch Lifecycle

The unyielding lifecycle of every change to the ERP:
1. **Planning:** Requirements gathering and Architecture Review.
2. **Implementation:** Code, Tests, and Feature Docs.
3. **Verification:** AI checks tests, architecture, and standards.
4. **Sign-off:** Generation of formal sign-off document.
5. **Merge:** Human-authorized integration into the target branch.
6. **Housekeeping:** Synchronization of Indexes, Manifests, and Debt registers.
7. **Branch Cleanup:** Deletion of the local/remote feature branch.
8. **Release:** Tagging and Release Notes (if applicable).

---

## 12. Merge Readiness Checklist

AI must affirmatively check all items before recommending a merge:
* [ ] Architecture Review completed.
* [ ] Walkthrough generated.
* [ ] Architecture Verification passed.
* [ ] Formal Sign-off generated and approved.
* [ ] Documentation completely synchronized per the Matrix.
* [ ] Context environment perfectly synchronized.
* [ ] Repository working tree is clean.
* [ ] Target branch ancestry is correct.
* [ ] Version tagging is ready (if applicable).

---

## 13. Repository Recovery Escalation

If repository states become corrupt, AI must escalate through these levels:
* **Level 1 (Minor Recovery):** Discard unstaged changes (`git restore`).
* **Level 2 (Merge Conflict):** Abort merge and request human review (`git merge --abort`).
* **Level 3 (Migration Failure):** Revert EF migrations safely (`dotnet ef database update <Previous>`).
* **Level 4 (History Corruption):** Hard resets or reflog recovery. *Requires strict manual approval.*
* **Level 5 (Architecture Rollback):** Complete feature rollback. *Requires strict manual approval.*

---

## 14. Anti-Patterns

AI must immediately block operations exhibiting these anti-patterns:
* Granting Sign-off without verifying tests and architecture.
* Recommending merges when documentation is outdated.
* Skipping Walkthrough generation.
* Failing to draft an ADR for a new pattern.
* Leaving dirty working trees or untracked temporary files.
* Pushing incorrect or non-semantic Git tags.

---

## 15. AI Final Verification Checklist

The universal completion checklist. Before AI declares *any* phase finished, it must internally verify:
* 1. Are Governance documents accurately synchronized?
* 2. Is the Context ecosystem perfectly up to date?
* 3. Is the ERP Master Blueprint still valid?
* 4. Has Technical Debt been identified and recorded?
* 5. Were all ADR requirements met?
* 6. Has the impact on the next release been evaluated?
* 7. Is the Repository 100% clean and healthy?

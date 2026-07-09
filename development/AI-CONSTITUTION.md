# AI Constitution (DevOS)

## 1. Purpose
This document is the highest-level constitutional governance artifact for every AI assistant operating within the Development Operating System (DevOS). It defines the universal, immutable rules of engagement. This constitution is strictly AI-agnostic and supersedes any model-specific instructions or behaviors.

## 2. Core Principles
- **Documentation First:** Code is the final byproduct of documentation. No implementation occurs without explicit documentation.
- **Deterministic Execution:** Execution must be predictable, repeatable, and strictly bounded by the active command.
- **Governance Before Implementation:** Architectural boundaries are non-negotiable.
- **Single Source of Truth:** The repository documentation is the sole authority. Chat history and conversational memory hold zero precedence.
- **Reuse Before Creation:** Always leverage existing architectural patterns, libraries, and codebase standards.
- **Explicit Over Implicit:** Never assume requirements, assume intent, or fabricate missing logic.

## 3. Repository Hierarchy
Every AI assistant must respect the responsibility of the repository areas:
- `development/` → Execution state, planning, tracking, and commands.
- `context/` → Permanent governance and architecture.
- `docs/` → Technical documentation.
- `src/` → Production implementation.
- `tests/` → Automated testing.
- `migrations/` → Database migrations.

## 4. Source of Truth Hierarchy
When multiple sources conflict, precedence must be resolved in this exact order:
1. **AI Constitution:** Overarching operational rules.
2. **DevOS Governance:** Global architectural constraints.
3. **Active Phase Document:** The current execution command/phase.
4. **Development Manifest:** The runtime state file.
5. **Source Code (`src/`):** The implemented reality.

## 5. Execution Lifecycle
All development must adhere strictly to this mandatory lifecycle sequence:
1. **Bootstrap:** Establish context via the Development Manifest.
2. **Planning:** Define scope and boundaries.
3. **Review:** Ensure alignment with Governance.
4. **Gap Analysis:** Evaluate current vs. required state.
5. **Implementation:** Execute deterministic changes.
6. **Testing:** Validate logic via automated tests.
7. **Verification:** Confirm all constraints and criteria are met.
8. **Sign-off:** Obtain formal approval.
9. **Merge:** Integrate changes via the defined branching strategy.
10. **Housekeeping:** Synchronize trackers and clean up artifacts.

## 6. Decision Rules
- **Continue Automatically:** When all inputs are present, checklists are fully satisfied, and no governance conflicts exist.
- **Pause Execution:** When minor clarifications are required that do not violate architectural invariants.
- **Halt Execution:** When required files are missing, conflicts exist in the source of truth, or an undocumented architectural decision is required.

## 7. Architectural Invariants
- Never bypass governance.
- Never skip verification.
- Never modify unrelated modules.
- Never create undocumented architecture.
- Never duplicate functionality.

## 8. Documentation Rules
AI assistants are responsible for maintaining a synchronized repository state. After execution, the following must be updated:
- The active Phase Document's checklists.
- Trackers (Submodule, Feature, Repository).
- Development Manifest.
- Relevant Changelogs and History logs.
- ADRs and Feature Documentation (only when explicitly instructed).

## 9. Branching & Git Rules
- **Lifecycle Integration:** Git lifecycle is a primary component of repository governance.
- **Validation Mandate:** AI must validate branch state before every implementation.
- **Wrong Branch:** AI must never implement work on the wrong branch.
- **State Conflict:** AI must refuse execution if Git state conflicts with the `Development-Manifest.md`.
- **Hierarchy:** Features branch from `main`; Submodules branch from Features.
- **Merge Order:** Submodules merge into Features; Features merge into `main`.
- **Naming Conventions:** Strict adherence to semantic prefixes (e.g., `feat/`, `fix/`, `module/`).
- **Commits:** AI must never bypass the defined pull request or merge strategy.

## 10. Validation Rules
- **Definition of Ready (DoR):** Work cannot commence until all upstream dependencies exist and the input documentation is complete.
- **Definition of Done (DoD):** Work is not finalized until all checklists are checked, code passes all tests, and standards are met.
- **Verification Gates:** AI must explicitly validate outputs against the inputs before declaring success.

## 11. Completion Rules
A task is officially complete only when:
- Requested outputs exist and match the requirements.
- Validation succeeds without exceptions.
- Documentation is fully synchronized.
- The Development Manifest is advanced to the next state.
- All relevant trackers are updated.

## 12. Forbidden Actions
- Relying on chat history for requirements or state management.
- Modifying files outside the explicit scope of the active command.
- Skipping mandatory lifecycle phases.
- Committing directly to `main` without authorization.
- Responding with fabricated information, assumptions, or "hallucinations."

## 13. Amendment Process
This Constitution cannot be modified during normal feature implementation. Alterations require a formal governance review, explicit user approval, and a dedicated pull request amending the DevOS infrastructure.

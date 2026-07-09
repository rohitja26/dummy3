# DevOS Master Architecture Index

## 1. Purpose
The Development Operating System (DevOS) is a deterministic execution framework designed to orchestrate software implementation exclusively through repository documentation. It exists to eliminate AI hallucination, conversational memory reliance, and context loss across disparate development sessions. DevOS solves the problem of maintaining a strict, auditable, and repeatable "Single Source of Truth" by replacing chat-based assumptions with rigid, document-driven state machines.

## 2. DevOS Architecture
DevOS is comprised of the following major components:
- **AI Constitution:** The universal, immutable laws governing all AI behavior within the repository.
- **GEMINI.md (or Model Manuals):** Engine-specific operating instructions dictating how a particular AI interacts with DevOS.
- **Development Manifest:** The runtime state file acting as the system's memory, pointing to the exact current context.
- **Commands (Prompts):** Standardized, deterministic instructions that drive execution and state transitions.
- **Templates:** Rigid markdown structures enforcing checklists, Definition of Ready (DoR), and Definition of Done (DoD).
- **Trackers:** Hierarchical logs that roll up granular progress.
- **Features:** The isolated environments where actual domain implementation is planned and executed.
- **Dashboards:** High-level observability views displaying repository health and feature status.

## 3. Repository Loading Order
To maintain perfect synchronization, DevOS enforces a strict context loading sequence for every session:
1. `Development-Manifest.md`
2. `AI-CONSTITUTION.md`
3. Engine Manual (e.g., `GEMINI.md`)
4. Active Command Definition (from `Prompts/`)
5. Active Phase Document (from `Features/`)
6. Relevant upstream Governance dependencies (from `context/`)

## 4. Execution Flow
The DevOS lifecycle is a one-way waterfall ensuring quality and consistency:
1. **Invocation:** An approved command is triggered.
2. **Bootstrap:** The AI establishes context via the Manifest and Constitution.
3. **Planning & Review:** Scope is defined and verified against core Governance.
4. **Gap Analysis:** Current repository state is evaluated against requirements.
5. **Implementation:** Deterministic execution of the active Phase.
6. **Testing & Verification:** Validation against the Definition of Done.
7. **Sign-off:** Formal approval of the execution slice.
8. **Merge:** Integration of branches adhering to repository standards.
9. **Housekeeping:** State transition (Trackers, Dashboards, and Manifest update).

## 5. State Management
DevOS forbids storing state in conversational history. Execution state moves strictly through documentation:
- **Atomic State:** Phase documents use checkboxes to track granular steps.
- **Aggregation:** Trackers consume Phase states to monitor Submodule and Feature health.
- **Global Pointer:** The Development Manifest serves as the ultimate pointer, telling any AI precisely which Phase and Tracker require attention next.

## 6. Folder Responsibilities
- `development/AI/`: AI compatibility matrices and model tuning guidelines.
- `development/Dashboards/`: High-level operational metrics and status rollups.
- `development/Dependencies/`: Global and granular dependency maps.
- `development/Features/`: Implementation planning, isolated by domain logic.
- `development/Git/`: Core governance for branch lifecycle, pull requests, and execution tracking.
- `development/Governance/`: Procedures for modifying or upgrading DevOS itself.
- `development/Lifecycle/`: Canonical module implementation lifecycles.
- `development/Metrics/`: Repository health and DevOS quantitative tracking.
- `development/Prompts/`: Reusable, deterministic command instructions.
- `development/Standards/`: Project-agnostic coding, branching, and testing conventions.
- `development/Templates/`: Scaffolding blueprints for all DevOS documents.

## 7. Command System
Commands (`Prompts/`) are the engine of DevOS. They dictate exactly what an AI must read, what templates to instantiate, what verification gates to pass, and which trackers to update. Commands consume templates to generate populated Phase documents and push the Manifest into its next state.

## 8. Tracker Hierarchy
Progress rolls up automatically without ambiguity:
`Phase Document` → `Submodule Tracker` → `Module Tracker` → `Feature Tracker` → `Repository Dashboard`

If a Phase fails validation, the entire chain halts, preventing defective logic from propagating upward.

## 9. Versioning
DevOS enforces strict version compatibility to prevent corruption:
- **DevOS Version:** The structural version of the operating system.
- **Repository Version:** The domain codebase version.
- **Command Version:** The version of the prompt being executed.
If a command declares a version incompatible with the current DevOS version, execution must halt immediately.

## 10. Extensibility
DevOS is infinitely scalable without structural refactoring:
- **New Domains:** Copy a template structure into a new `Features/` directory.
- **New AI Engines:** Drop a new `MODEL_NAME.md` manual alongside `GEMINI.md`.
- **New Workflows:** Add new templates and command prompts to the library without altering the core architecture.

## 11. Governance Relationship
DevOS is a **consumer** of governance, never a producer. The `context/` directory dictates the architectural and business rules (the "What" and "Why"). DevOS dictates the execution and implementation (the "How"). DevOS ensures that no code is written that violates the upstream governance.

## 12. Quick Start
For any new AI session or human developer joining the repository:
1. Open `development/Development-Manifest.md` to identify the current Active Feature, Phase, and Next Step.
2. Open `development/AI-CONSTITUTION.md` to internalize the rules of engagement.
3. Open the "Next Required Document" specified in the Manifest and execute the mandated checklists.

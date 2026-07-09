# Module Lifecycle

This document defines the canonical lifecycle of any backend module developed within the DevOS framework. This lifecycle operates in tandem with, but remains independent of, the pure Git lifecycle.

## Lifecycle Phases

1. **Planning:** Initial scoping, requirement gathering, and defining inputs/outputs.
2. **Architecture Review:** Validating the plan against global `context/` governance and ADRs.
3. **Gap Analysis:** Assessing current state against target state (`/analyze`).
4. **Implementation:** Code generation and logic construction (`/implement`).
5. **Testing:** Execution of automated unit, integration, and architecture tests (`/test`).
6. **Verification:** Validating implementation against DoR/DoD and checklists (`/verify`).
7. **Sign-off:** Formal approval locking the module state.
8. **Merged:** Git integration into the parent branch.
9. **Released:** Deployment to production environments.
10. **Archived:** Branch and obsolete trackers cleaned up.

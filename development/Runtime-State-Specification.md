# DevOS Runtime State Engine Specification

This specification dictates the operational parameters, transitions, and rules governing the `Runtime-State.md` file. The Runtime State Engine replaces conversational context entirely.

## 1. Runtime State Specification & Constraints
- **Absolute Singularity:** Only ONE Feature, ONE Module, ONE Phase, ONE Command, and ONE Tracker may be active at any given time.
- **Conflict Resolution:** If multiple targets are detected within `Runtime-State.md`, execution **MUST HALT** immediately.

## 2. Bootstrap Rules
Every AI session MUST begin by reading documents in this exact, rigid sequence:
1. `AI-CONSTITUTION.md`
2. `GEMINI.md` (or relevant model manual)
3. `Runtime-State.md` (to establish exact memory)
4. Active Command Definition (from `Commands/`)
5. Dependencies dictated by the Command
6. Execution

Nothing else may be assumed or read out of order.

## 3. Runtime Validation Rules
The AI must always validate that the state represented in `Runtime-State.md` is physically real.
Before execution, verify:
- [ ] Feature folder exists.
- [ ] Module folder exists.
- [ ] Branch exists in git.
- [ ] Phase document exists.
- [ ] Tracker document exists.
- [ ] Manifest/Runtime State exists.
- [ ] Command file exists in `Commands/`.
- [ ] Input Dependencies exist.
- [ ] Definition of Ready is strictly satisfied.

## 4. Runtime Recovery Rules
If `Runtime-State.md` becomes corrupted, malformed, or contradictory:
1. **STOP** execution immediately.
2. **REPORT** the specific corruption to the user.
3. **NEVER** attempt to repair the state file automatically.
4. **WAIT** for explicit user approval and manual state correction.

## 5. Runtime Transition Diagram (State Machine)

### Legal Transitions (The DevOS Waterfall)
The engine forces strict linear transitions integrating Git branch lifecycle.
`Planning` ↓ `Branch Created` ↓ `Bootstrap Complete` ↓ `Implementation` ↓ `Internal Review` ↓ `Testing` ↓ `Verification` ↓ `Sign-off` ↓ `Ready for PR` ↓ `Ready for Merge` ↓ `Merged` ↓ `Release Candidate` ↓ `Released` ↓ `Archived`

### Illegal Transitions (Execution Fatal)
Transitions bypassing quality gates or Git states are strictly forbidden.
- `Implementation` ↓ `Merged` ❌ **ILLEGAL** (Bypasses verification/testing)
- `Testing` ↓ `Planning` ❌ **ILLEGAL** (Backwards regression without cleanup)
- `Branch Created` ↓ `Ready for PR` ❌ **ILLEGAL** (Bypasses all work phases)

## 6. Runtime Update Policy
Every command **MUST** update `Runtime-State.md` before finalizing its execution turn. 
- If the Runtime State is not updated, the execution is formally considered **FAILED** and the command must not transition to the next step.
- Example: `/implement` must update `Current Phase`, `Build Status`, and `Current Last Updated`.

## 7. Runtime Examples

### Example A: Planning Phase
- **Current Phase:** Planning
- **Current Command:** `/plan`
- **Current Status:** In Progress
- **Current Next Step:** Generate Implementation Plan

### Example B: Implementation Phase
- **Current Phase:** Phase-01-Domain
- **Current Command:** `/implement`
- **Current Status:** Executing
- **Current Build Status:** In Progress

### Example C: Verification Phase
- **Current Phase:** Verification
- **Current Command:** `/verify`
- **Current Verification Status:** Validating Constraints

### Example D: Testing Phase
- **Current Phase:** Testing
- **Current Command:** `/test`
- **Current Test Status:** Executing Integration Tests

### Example E: Blocked / Paused
- **Current Status:** Blocked
- **Current Blockers:** Awaiting Business Logic clarification for API
- **Current Next Step:** User Input Required

### Example F: Completed / Archived
- **Current Phase:** None
- **Current Command:** None
- **Current Status:** Idle
- **Current Next Step:** Await next task assignment

## 8. Runtime Checklist
Before an AI concludes a command, it must internally verify:
- [ ] Was the `Runtime-State.md` updated?
- [ ] Is only one target (Feature/Module/Command) active?
- [ ] Are all transition rules respected?
- [ ] Have all block/risk fields been accurately represented?

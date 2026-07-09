# Audit Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Establishes the standard for conducting an independent, objective evaluation of the completed codebase and DevOS state before authorizing a signoff.

## When to Use
Triggered by the `/audit` command.

## When NOT to Use
For verifying individual features (use Verification Pattern) or testing (use Testing Patterns).

## Dependencies
- DevOS Quality Gates

## Required Standards
- Must evaluate both the codebase and the documentation synchronization.
- Must produce a definitive `Audit-Report.md`.

## Naming Convention
`Audit-Report.md`

## Folder Location
`development/Features/[FeatureName]/Execution/`

## Implementation Rules
- The audit must remain strictly objective.
- Ensure 100% test coverage compliance is verified.

## Coding Rules
- N/A

## Definition of Ready
- [ ] Documentation sync is complete (`/docs`).

## Definition of Done
- [ ] Audit Report is generated with a passing recommendation.

## Common Mistakes
- Approving an audit when documentation (like Swagger or LLD) has drifted from the physical code.

## Repository Constraints
- No signoff can occur without a passing Audit Report.

## Quality Gates
- `Gate-07-Signoff`

## Canonical Repository Example
**Location:** N/A (Generated via Commands)  
**Purpose:** Formal audit output.  
**Why:** Maintains strict architectural separation of concerns.

## Related Patterns
- [Signoff Pattern](Signoff-Pattern.md)

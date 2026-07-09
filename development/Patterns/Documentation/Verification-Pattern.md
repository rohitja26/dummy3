# Verification Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Standardizes the checklist structure used to verify that code matches the planned architecture and business requirements.

## When to Use
Triggered by the `/verify` command.

## When NOT to Use
For running unit tests (that belongs to Testing).

## Dependencies
- `Templates/Verification/Verification-Checklist.md`

## Required Standards
- Must map explicitly to the Requirements document.
- Must verify Clean Architecture constraints.

## Naming Convention
`Verification-Checklist.md`

## Folder Location
`development/Features/[FeatureName]/Verification/`

## Implementation Rules
- Each checkbox must represent a verifiable fact.
- No checkboxes may be left empty upon completion.

## Coding Rules
- N/A

## Definition of Ready
- [ ] Code is compiled.

## Definition of Done
- [ ] Checklist is 100% complete.

## Common Mistakes
- Checking boxes automatically without actual physical code inspection.

## Repository Constraints
- Driven by the DevOS Command system.

## Quality Gates
- `Gate-06-Verification`

## Canonical Repository Example
**Location:** `development/Templates/Verification/Verification-Checklist.md`  
**Purpose:** The standard template for feature verification.  
**Why:** Enforces the "Execution matches Plan" invariant.

## Related Patterns
- [Audit Pattern](Audit-Pattern.md)

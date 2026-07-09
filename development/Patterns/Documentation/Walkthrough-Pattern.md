# Walkthrough Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Standardizes the format for providing a summary presentation of completed implementation work to the user or reviewing developer.

## When to Use
After a phase or feature has been fully implemented and tested.

## When NOT to Use
For purely internal state tracking.

## Dependencies
- None

## Required Standards
- Must be a markdown artifact.
- Must utilize GitHub alerts (`> [!NOTE]`, etc.) to highlight critical decisions.

## Naming Convention
`Walkthrough.md`

## Folder Location
Generated as a dynamic artifact (e.g., `<appDataDir>\brain\<conversation-id>/walkthrough.md`)

## Implementation Rules
- Must document changes made, what was tested, and validation results.
- Embed screenshots or diff examples if relevant.

## Coding Rules
- Use fenced code blocks for any code examples provided in the walkthrough.

## Definition of Ready
- [ ] Implementation and Testing are complete.

## Definition of Done
- [ ] Walkthrough presented to the user.

## Common Mistakes
- Treating the walkthrough as a technical manual rather than a summary of the *delta* (what changed).

## Repository Constraints
- Driven by the DevOS Documentation process.

## Quality Gates
- `Gate-06-Verification`

## Canonical Repository Example
**Location:** N/A (Generated Artifact)  
**Purpose:** Human-readable summary.  
**Why:** It bridges the gap between deterministic DevOS execution and human oversight.

## Related Patterns
- [Verification Pattern](Verification-Pattern.md)

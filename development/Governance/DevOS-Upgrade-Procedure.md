# DevOS Upgrade Procedure

Because DevOS is a frozen, governed product, any modifications to its internal architecture (the `development/` directory) must follow strict protocols.

## Modification Policy
- **Who may modify:** Lead Developers or explicitly authorized AI sessions executing a designated "Chore" branch.
- **Required Approvals:** Formal PR review and human sign-off.
- **Required Quality Gates:** Standard Git Quality Gates apply.
- **Required Verification:** Any change to templates or commands must be tested in an isolated sandbox branch before merging.

## Version Increment Rules
- **Major:** Structural overhaul of the workflow or state machine (e.g., v1.0 to v2.0).
- **Minor:** New subsystems added (e.g., v1.1 Git Execution Engine).
- **Patch:** Governance tweaks, typo fixes, checklist additions (e.g., v1.1.1).

## Release Process
1. Create `chore/devos-upgrade` branch.
2. Update `VERSION.md`, `CHANGELOG.md`, and `RELEASES.md`.
3. Modify target `development/` files.
4. Pass Quality Gates and merge.
5. Re-freeze via `FREEZE.md`.

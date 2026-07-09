# Git Governance

## 1. Absolute Source of Truth
The `Development-Manifest.md` and the `Branch-Manifest.md` act as the ultimate sources of truth for the active branch's metadata and execution state. Git operations must mirror this documented state perfectly.

## 2. DevOS Integration
Git is a primary DevOS subsystem. 
- Execution is inherently tied to a specific branch.
- Modifying code outside the correct branch is strictly prohibited.
- `Git Pre-flight` validation must pass before any DevOS command runs.

## 3. The Golden Rules
1. **Never commit directly to `main` or `develop`.** All work must occur on a module/feature branch.
2. **Never begin execution without Git Validation.** AI assistants must halt if the Git branch contradicts the `Development-Manifest.md`.
3. **Never leave working trees dirty during transitions.** A branch must be clean and committed before moving phases or merging.
4. **Never merge without Quality Gates.** All PRs require the Git Quality Gates to be satisfied.
5. **Always maintain an audit trail.** Trackers and History documents must record the branch and commit for every action.

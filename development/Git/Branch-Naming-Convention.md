# Branch Naming Convention

All branches must follow a deterministic naming structure.

## Structure
`[type]/[epic-or-feature-name]` for parent branches.
`[type]/[sequence]-[submodule-name]` for child branches.

## Types
- `feat/`: New feature or module implementation.
- `fix/`: Bug fixes.
- `chore/`: DevOS infrastructure updates, refactoring, dependency bumps.
- `hotfix/`: Emergency production patches.
- `release/`: Release preparation branches.

## Examples
- Parent Branch: `feat/student-ecosystem`
- Child Branch: `feat/01-parent-management`
- Child Branch: `feat/03-student-documents`
- Chore Branch: `chore/devos-v1-1-git-engine`

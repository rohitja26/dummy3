# Merge Strategy

DevOS uses a strict hierarchical branching and merging strategy.

## Repository Strategy

```text
develop
└── feat/student-ecosystem (Parent Feature Branch)
    ├── feat/01-parent-management (Module Branch)
    ├── feat/03-student-documents (Module Branch)
    ├── feat/04-student-medical (Module Branch)
```

## Merge Direction
- **Module Branches** merge INTO their **Parent Feature Branch**.
- **Parent Feature Branches** merge INTO **develop**.
- **develop** merges INTO **main** (for release).

## Merge Rules
- **Fast-Forward**: Preferred for internal small chore branches.
- **Squash and Merge**: Required for Module Branches into Parent Feature Branches. This keeps the parent feature branch history clean with a single commit per module.
- **Merge Commit**: Required for Parent Feature Branches into `develop` and `main` to retain the context of the Epic/Feature.

## Branch Retirement
After a successful merge, the branch must be retired (deleted) to prevent repository clutter. Archiving must be logged in the `Branch-Manifest.md`.

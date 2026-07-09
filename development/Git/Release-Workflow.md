# Release Workflow

This workflow dictates how DevOS features are promoted to production.

## 1. Preparation
- Create a `release/vX.Y.Z` branch from `develop`.
- Execute `cleanup.md` command.
- Generate final release notes based on `History.md` documents.

## 2. Stabilization
- Perform final integration testing.
- Only `fix/` branches may be merged into the `release/` branch.

## 3. Execution
- Merge `release/vX.Y.Z` into `main` using a merge commit.
- Tag the commit on `main` with `vX.Y.Z`.
- Merge `release/vX.Y.Z` back into `develop` so fixes are synchronized.

## 4. Documentation
- Update global `Development-Manifest.md` with new repository version.
- Archive `release/` branch.

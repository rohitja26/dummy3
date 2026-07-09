# Documentation Audit

## Summary

| Recommendation | File Count |
|---|---:|
| Archive | 10 |
| Archive after extracting reusable template | 81 |
| Genericize | 88 |
| Keep | 32 |
| Keep as feature reference | 26 |
| Keep if actively maintained | 6 |
| Keep only if AI workflow is active | 6 |
| Regenerate on demand | 2 |
| Review | 41 |


## Documentation Type Breakdown

| Type | File Count | Size |
|---|---:|---:|
| Architecture Decision Record | 17 | 38.87 KB |
| Context / Source of Truth | 24 | 493.31 KB |
| Development Governance | 59 | 99.26 KB |
| Feature Documentation | 26 | 72.07 KB |
| Feature Execution Artifact | 81 | 84.88 KB |
| Foundation / Historical Report | 12 | 39.99 KB |
| Other | 4 | 28.23 KB |
| Pattern | 26 | 50.98 KB |
| Quality Gate | 14 | 15.69 KB |
| Repository Root Document | 4 | 26.6 KB |
| Template | 17 | 14.85 KB |
| Workflow | 8 | 14.26 KB |


## Keep

These documents directly help maintain the system:

- README.md
- context/AI-ENTRYPOINT.md
- context/Context-Index.md
- context/Context-Manifest.md
- context/01-Business/*
- context/02-Architecture/*
- context/03-Data/*
- context/04-Security/*
- context/06-Platform/*
- docs/Architecture/ADRs/*
- docs/Features/*
- docs/Foundation/Business-Module-Implementation-Guide.md
- docs/Foundation/Technical-Debt-Register.md
- development/ADR-Registry.md
- development/Module-Registry.md
- development/ROADMAP.md

## Genericize

These are useful ideas but should exist once as reusable templates:

- development/Templates/*
- development/Patterns/*
- development/Workflows/*
- development/Quality-Gates/*
- development/Standards/*
- development/Features/Student/Submodules/*/Planning/*
- development/Features/Student/Submodules/*/Execution/Phase-*.md

## Archive

These are mostly historical:

- Completed Tracker, History, Signoff, and Phase-* files.
- Release notes and closure reports after they are summarized in CHANGELOG.md.
- Repository index files that can be regenerated.
- Old housekeeping, baseline, acceptance, and stabilization reports.

## Disk Reality

Documentation is not the disk problem. The Markdown set is about 978.99 KB. Generated in and obj files are about 109.2 MB and can be recreated by builds.

See inventories/documentation-inventory.csv for the per-file recommendation.


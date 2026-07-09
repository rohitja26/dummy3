# Genericization Map

## Why

Several documents are tied to Student submodules, but the structure is reusable for any business feature. This map tells you what to convert.

| Current Pattern | Generic Replacement |
|---|---|
| Student-Medical.md, Student-Documents.md, Student-Management.md | generic-templates/Feature-Specification.md |
| *-Tracker.md, Submodule-Tracker.md, Module-Tracker.md | generic-templates/Feature-Tracker.md |
| Planning/Implementation-Plan.md | generic-templates/Implementation-Plan.md |
| Planning/Gap-Analysis.md | generic-templates/Gap-Analysis.md |
| Planning/Architecture-Review.md | generic-templates/Architecture-Review.md |
| Execution/Phase-*.md | generic-templates/Execution-Phase.md |
| Execution/Signoff.md | generic-templates/Signoff.md |
| docs/Architecture/ADRs/ADR-STU-*.md style | generic-templates/ADR.md |
| docs/Testing/*Checklist.md | generic-templates/Testing-Checklist.md |

## Generic Naming

Use placeholders instead of feature names:

- [FeatureName]
- [ModuleName]
- [EntityName]
- [PermissionCode]
- [Endpoint]
- [AggregateRoot]
- [DecisionId]
- [ReleaseVersion]

## Feature Documentation Rule

A feature document should explain stable product behavior. It should not become a diary of every implementation step. Put diary/history details into archive after signoff.


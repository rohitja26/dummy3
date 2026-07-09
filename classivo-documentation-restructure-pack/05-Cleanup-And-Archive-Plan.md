# Cleanup And Archive Plan

## Safe Disk Cleanup

The following generated directories are safe to delete when the app is not running and you do not need current build artifacts:

- src/**/bin
- src/**/obj
- 	ests/**/bin
- 	ests/**/obj

They are recreated by dotnet build and dotnet test.

## Documentation Cleanup

1. Keep the durable source-of-truth docs.
2. Convert repeated feature lifecycle docs into the generic templates in this pack.
3. Move completed trackers, phase logs, signoffs, release notes, and closure reports into docs/archive.
4. Keep only one index per major documentation area.
5. Regenerate file inventories when needed instead of maintaining large manual index files.

## Do Not Delete Without Review

- ADRs.
- Business requirements.
- HLD/LLD/database/security/API design docs.
- Technical debt register.
- Any document referenced by onboarding or release workflow.

## Suggested First Pass

- Archive development/Features/Student/Submodules/*/Execution/* once completed.
- Archive old docs/Foundation/*Report.md.
- Replace feature-specific planning docs with generic-templates/*.
- Remove or regenerate Repository-Index.md and Detailed-Repository-Index.md.


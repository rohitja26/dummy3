# Gate-Git-04: Repository Clean

## Purpose
Ensure that after a successful merge or release, the repository state is clean, synchronized, and obsolete branches are retired.

## Inputs
- `Branch-Manifest.md`
- `Development-Manifest.md`

## Preconditions
- Branch Status is "Merged" or "Released".

## Validation Steps
- [ ] Verify the merged branch is archived (deleted locally and remotely).
- [ ] Verify `Development-Manifest.md` is reset to an Idle state or next logical branch.
- [ ] Verify `Branch-Manifest.md` (if kept as record) is marked "Archived".

## Exit Criteria
The repository has no dangling branches or dirty working trees for completed features.

## Failure Actions
- Force delete obsolete branches.
- Manually run `/cleanup` command.

## Next Step
Await new execution directive.

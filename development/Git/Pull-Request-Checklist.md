# Pull Request Checklist

Before a Pull Request can be merged, the following criteria must be satisfied. This is validated by `Gate-Git-03-Ready-for-Merge`.

## 1. Governance
- [ ] PR Template populated and attached.
- [ ] Merge Target is correct per `Merge-Strategy.md`.
- [ ] Branch Manifest status is `Ready for Merge`.

## 2. Code Quality
- [ ] `dotnet build` succeeds.
- [ ] `dotnet test` succeeds (all tests pass).
- [ ] Architecture constraints verified.
- [ ] No regression or tenant leakage.

## 3. Documentation
- [ ] `Implementation-Plan.md` and Phase Documents finalized.
- [ ] `Module-Tracker.md` updated with branch status.
- [ ] `History.md` logged with PR hash.
- [ ] Cross-references validated.

## 4. Approvals
- [ ] Reviewed by Lead Developer / AI Sign-off.
- [ ] Rollback strategy defined.

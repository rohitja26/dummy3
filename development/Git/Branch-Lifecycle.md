# Branch Lifecycle

DevOS tracks branch lifecycle tightly coupled with the Runtime State. The lifecycle is linear.

## Lifecycle States
1. **Planning**: Creating implementation plans, defining definitions of ready/done.
2. **Branch Created**: Git branch instantiated from parent branch. `Branch-Manifest.md` created.
3. **Bootstrap Complete**: DevOS environment configured, trackers initialized.
4. **Implementation**: Active development, code generation, testing.
5. **Internal Review**: Code reviews, AI/human static analysis.
6. **Testing**: Automated unit and integration tests executing.
7. **Verification**: Validating requirements against implementation plans and gap analysis.
8. **Sign-off**: Execution freeze, approval to merge.
9. **Ready for PR**: PR document generated using `Pull-Request.md`.
10. **Ready for Merge**: Quality Gates passed, approvals received.
11. **Merged**: Code pushed to parent target branch.
12. **Release Candidate**: Branch bundled into release tag.
13. **Released**: Code deployed to production.
14. **Archived**: Branch deleted locally and remotely.

Transitions between these states must be explicitly recorded in the `Development-Manifest.md` and `Branch-Manifest.md`.

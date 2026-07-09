# Testing Checklist

Feature: [FeatureName]  
Module: [ModuleName]  
Status: Draft

## Unit Tests

- [ ] Domain behavior.
- [ ] Command handlers.
- [ ] Query handlers.
- [ ] Validators.

## Integration Tests

- [ ] API success path.
- [ ] API validation failure.
- [ ] Authorization failure.
- [ ] Tenant/school isolation.
- [ ] Persistence behavior.

## Architecture Tests

- [ ] Controllers do not contain business logic.
- [ ] Application layer does not depend on API or Infrastructure.
- [ ] Handlers use Result pattern for expected failures.
- [ ] Protected requests declare permissions.

## Manual Verification

| Scenario | Result | Notes |
|---|---|---|
| [Scenario] | [Pass/Fail] | [Notes] |


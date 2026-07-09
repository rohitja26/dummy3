# Feature Specification

Status: Draft  
Owner: [Owner]  
Module: [ModuleName]  
Feature: [FeatureName]  
Last Updated: [YYYY-MM-DD]

## Purpose

Describe the business problem this feature solves and who benefits from it.

## Scope

### In Scope

- [Capability]

### Out of Scope

- [Deferred or excluded capability]

## Users And Permissions

| User / Role | Capability | Permission Code |
|---|---|---|
| [UserType] | [View/Create/Update/Delete/Export/etc.] | [PermissionCode] |

## Business Rules

- [Rule]

## Domain Model

| Entity / Aggregate | Responsibility |
|---|---|
| [AggregateRoot] | [Responsibility] |
| [EntityName] | [Responsibility] |

## CQRS Requests

### Commands

| Command | Purpose | Permission |
|---|---|---|
| [CommandName] | [Purpose] | [PermissionCode] |

### Queries

| Query | Purpose | Permission |
|---|---|---|
| [QueryName] | [Purpose] | [PermissionCode] |

## API Endpoints

| Method | Endpoint | Request | Response |
|---|---|---|---|
| GET | [Endpoint] | [Request] | [Response] |

## Validation And Invariants

- [Validation rule]
- [Aggregate invariant]

## Audit And Events

| Event | Trigger | Audit Requirement |
|---|---|---|
| [DomainEvent] | [Trigger] | [Requirement] |

## Dependencies

- [Upstream module/service]

## Testing

- Unit tests for handlers and validators.
- Integration tests for critical API paths.
- Architecture tests for authorization and layer boundaries.

## Known Limitations

- [Limitation]

## Future Enhancements

- [Enhancement]


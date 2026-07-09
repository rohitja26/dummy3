# Endpoint Pattern

**Pattern Version:** 1.0.0  
**Repository Version:** 1.0.0  
**Last Verified Against Commit:** Initial DevOS v1.0 Baseline  
**Verification Date:** 2026-07-05  
**Verified By:** DevOS Engine  
**Status:** Approved  

## Purpose
Standardizes RESTful routing conventions and payload shapes.

## When to Use
For every HTTP action defined in a Controller.

## When NOT to Use
N/A

## Dependencies
- `Microsoft.AspNetCore.Mvc`

## Required Standards
- URLs must be nouns, lowercase, kebab-case (e.g., `/api/v1/student-enrollments`).
- Must use standard HTTP verbs (GET for read, POST for create, PUT/PATCH for update, DELETE for remove).

## Naming Convention
REST Standard

## Folder Location
Configured via attributes in `src/Classivo.Api/Controllers/v1/`

## Implementation Rules
- Return `201 Created` with a `Location` header upon successful POST.
- Return `200 OK` with data for GET.
- Return `204 No Content` for successful DELETE.

## Coding Rules
- Use `[FromRoute]`, `[FromBody]`, `[FromQuery]` explicitly.

## Definition of Ready
- [ ] Controller is scaffolded.

## Definition of Done
- [ ] Endpoint accurately processes HTTP requests via Postman/Swagger.

## Common Mistakes
- Using verbs in the route (e.g., `/api/v1/students/create` instead of `POST /api/v1/students`).

## Repository Constraints
- API versioning is required in the route (`/api/v{version:apiVersion}/`).

## Quality Gates
- `Gate-04-Implementation`

## Canonical Repository Example
**Location:** `src/Classivo.Api/Controllers/v1/ParentsController.cs`  
**Purpose:** Parent REST Endpoints.  
**Why:** Follows strict RESTful conventions using `[HttpGet("{id:guid}")]`.

## Related Patterns
- [Controller Pattern](Controller-Pattern.md)

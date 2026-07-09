# DevOS Pattern Library v1.0

## Purpose
The Pattern Library is the canonical implementation catalog for the Classivo repository. It dictates *how* software is built by establishing reusable, verified implementation standards derived directly from existing, approved codebase components. Patterns eliminate architectural drift, inconsistent code generation, and AI hallucination by serving as the blueprint for every new feature.

## Pattern Evolution Policy
1. **No Speculative Patterns:** Patterns are only created for architecture that already exists in the repository.
2. **Real References:** Every pattern MUST reference an actual file inside `src/` or `context/`. No hypothetical examples.
3. **Continuous Evolution:** As the School Management System grows, new patterns are extracted from successfully merged PRs and added to this library.
4. **DevOS Freeze:** Following v1.0, any changes to DevOS or the Pattern Library must occur on an isolated `devos/` branch and cannot interrupt standard feature development.

## Pattern Versioning Strategy
- **Pattern Version:** Inherits from DevOS (currently v1.0).
- **Status Types:**
  - `Draft`: Being written.
  - `Experimental`: Code exists but is pending stabilization.
  - `Approved`: Canonical standard for the repository.
  - `Deprecated`: Replaced by a newer pattern.
  - `Archived`: No longer used.

## Pattern Dependency Graph
To ensure a deterministic implementation sequence, patterns follow a strict dependency order:
`Entity Pattern` → `Entity Configuration Pattern` → `Command Pattern` → `Handler Pattern` → `Controller Pattern` → `Testing Pattern` → `Verification Pattern`

## Master Pattern Index

### Domain Patterns
- [Aggregate Pattern](Domain/Aggregate-Pattern.md)
- [Entity Pattern](Domain/Entity-Pattern.md)
- [Enumeration Pattern](Domain/Enumeration-Pattern.md)

### Persistence Patterns
- [Entity Configuration Pattern](Persistence/EntityConfiguration-Pattern.md)
- [DbContext Pattern](Persistence/DbContext-Pattern.md)
- [Migration Pattern](Persistence/Migration-Pattern.md)
- [Soft Delete Pattern](Persistence/SoftDelete-Pattern.md)
- [Multi-Tenant Pattern](Persistence/MultiTenant-Pattern.md)

### Application Patterns
- [Command Pattern](Application/Command-Pattern.md)
- [Query Pattern](Application/Query-Pattern.md)
- [Command Handler Pattern](Application/CommandHandler-Pattern.md)
- [Query Handler Pattern](Application/QueryHandler-Pattern.md)
- [Validator Pattern](Application/Validator-Pattern.md)
- [DTO Pattern](Application/DTO-Pattern.md)
- [Result Pattern](Application/Result-Pattern.md)

### API Patterns
- [Controller Pattern](API/Controller-Pattern.md)
- [Endpoint Pattern](API/Endpoint-Pattern.md)
- [Swagger Pattern](API/Swagger-Pattern.md)

### Testing Patterns
- [Unit Test Pattern](Testing/UnitTest-Pattern.md)
- [Validation Test Pattern](Testing/ValidationTest-Pattern.md)
- [Controller Test Pattern](Testing/ControllerTest-Pattern.md)

### Documentation Patterns
- [Walkthrough Pattern](Documentation/Walkthrough-Pattern.md)
- [Verification Pattern](Documentation/Verification-Pattern.md)
- [Audit Pattern](Documentation/Audit-Pattern.md)
- [Signoff Pattern](Documentation/Signoff-Pattern.md)

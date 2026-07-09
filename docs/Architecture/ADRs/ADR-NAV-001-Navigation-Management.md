# ADR-NAV-001: Navigation Management Architecture

## Status
Approved

## Context
The application requires a context-aware navigation system that determines route availability and visibility based on a user's portal type (School vs. Platform) and their assigned permissions. As the first business module leveraging the Authorization Foundation, its implementation sets the precedent for all future secure modules.

## Decision

1. **Unified Menu Storage**: 
   - All navigation items for all portals are stored in a single table `NavigationMenus`.
   - Items are partitioned by the `PortalType` enum.
   - Items reference `Permissions` via an optional foreign key `RequiredPermissionId`.

2. **Backend as Source of Truth**:
   - The backend is authoritative on routing and visibility. The frontend simply renders the tree returned by the backend.

3. **Runtime CRUD Operations**:
   - Despite initial deployment relying on seeded data, full runtime CRUD operations have been implemented via CQRS (e.g., `CreateNavigationCommand`, `UpdateNavigationCommand`). 
   - This architectural decision guarantees future extensibility for dynamic and user-defined navigation without requiring schema or code changes.

4. **Self-Authorizing Current User Query**:
   - The endpoint `GET /api/v1/navigation/menu` is exposed to all authenticated users. It purposely omits `IAuthorizableRequest`.
   - Authorization is implemented as a data-filtering concern inside the handler. The handler evaluates the caller's effective permissions and prunes inaccessible leaf nodes and subsequently empty parent nodes.

5. **Strict Administrative Authorization**:
   - All platform management endpoints (`/api/v1/platform/navigation-menus`) implement `IAuthorizableRequest`.
   - Read operations require `PermissionCodes.Navigation.View`.
   - Write operations require `PermissionCodes.Navigation.Manage`.

## Consequences

**Positive:**
- Centralized routing configuration prevents frontend drift and security bugs.
- Extensible design supports both immutable seeded deployments and dynamic runtime modifications.
- Clear separation between data-filtering (Current User Tree) and strict authorization (Administrative CRUD) ensures consistent security boundaries.

**Negative:**
- Generating the tree per user requires loading permissions dynamically, which necessitated the introduction of a caching layer (`IMemoryCache` with a 5-minute TTL per user) to maintain performance at scale.

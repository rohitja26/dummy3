# Navigation Management Module — Architecture Change Set
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Approved
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** None
**Referenced By:** 01-BRD, 02-HLD, 03-LLD, 04-Database-Design, 05-RBAC-Permissions, 06-Frontend-Architecture, 07-API-Design

---

## 1. Change Summary

### 1.1 What Changed and Why

The original architecture (06-Frontend-Architecture, Section 7) defined sidebar navigation as a **static configuration array** (`schoolNavConfig.ts`, `platformNavConfig.ts`) compiled into the frontend bundle. This created three production risks that were accepted as shortcuts during initial design and are now being corrected before implementation begins:

| Original Approach | Problem |
|---|---|
| `schoolNavItems` hardcoded in React | Adding a new menu item requires a frontend code change, build, and deploy — even though the business rule driving visibility is a backend permission |
| `navItems.filter(item => hasPermission(item.permission))` in Sidebar | The permission string is hardcoded in both the frontend nav config and the backend permission catalog — two separate places that can diverge silently |
| No parent-child menu support | The nav array was flat; nested menus (e.g., Reports → Attendance / Exams / Financial) require a full frontend refactor later |
| No feature flag hook | Conditional visibility based on subscription tier or feature rollout requires a frontend code change |

**Decision:** Navigation menu structure is migrated to a backend-managed, database-driven system. The frontend receives a permission-filtered, hierarchical navigation tree from the API and renders it dynamically. The frontend contains **zero hardcoded menu configuration**.

### 1.2 Scope of Changes Per Document

| Document | Change Type | Sections Affected |
|---|---|---|
| 01-BRD | Addition | New FR-NAV-01–06 functional requirements; Section 4.1 (in-scope) |
| 02-HLD | Addition | New component in backend container; caching strategy note |
| 03-LLD | Addition | New domain entity `NavigationMenu`; new `GetNavigationMenuQuery`; new sequence diagram |
| 04-Database-Design | **Major addition** | New `NavigationMenus` table DDL; ERD update; indexes; seed data; SchoolId decision justification |
| 05-RBAC-Permissions | Addition | Navigation linked to permissions; new `Navigation.Manage` permission; matrix update |
| 06-Frontend-Architecture | **Breaking change** | Removal of `schoolNavConfig.ts`/`platformNavConfig.ts`; new `useNavigationMenu` hook; dynamic Sidebar component |
| 07-API-Design | Addition | `GET /api/v1/navigation/menu`; platform management endpoints; request/response models; caching strategy |

### 1.3 Architecture Principles Upheld

This change is consistent with all existing platform principles:

- ✓ **GUID PKs with `NEWSEQUENTIALID()`** — applied to `NavigationMenus`
- ✓ **Soft delete** — `IsDeleted`, `DeletedAt`, `DeletedBy` on `NavigationMenus`
- ✓ **Standard audit columns** — full `[StandardAuditColumns]` applied
- ✓ **RowVersion concurrency** — present on `NavigationMenus`
- ✓ **Permission-driven, not role-hardcoded** — `RequiredPermissionId` FK links nav items directly to the `Permissions` table
- ✓ **No cascade delete** — `ON DELETE NO ACTION` on all FKs
- ✓ **Tenant isolation** — see Section 2.1 for the SchoolId architectural decision

---

## 2. Database Design Changes (04-Database-Design — Patch)

### 2.1 SchoolId Architectural Decision

**Question from requirements:** Should `NavigationMenus` include `SchoolId`?

**Decision: No. Navigation is platform-managed, not tenant-managed.**

**Rationale:**

| Argument | Explanation |
|---|---|
| **Navigation structure is permission-derived, not tenant-specific** | Every school using the School Portal sees the same menu items, filtered by the same permission set. The per-user difference is already handled by `RequiredPermissionId → Permissions → RolePermissions → UserRoles`. There is nothing a school-specific `SchoolId` would add to this filtering. |
| **Tenant-aware visibility is already handled** | The API resolves the caller's tenant context from the JWT (HLD Section 7.1) and filters navigation by `PortalType` matching the caller's `TenantType`. School users receive School Portal menus; Platform users receive Platform Portal menus. No `SchoolId` column is needed to achieve this. |
| **Adding SchoolId would create a management burden with no MVP benefit** | If `SchoolId` were present, every school would need its own copy of the navigation seed data — either injected at school creation or duplicated from a template. This is operational overhead with no business value, since no two schools have different navigation structures at MVP. |
| **Future per-school customization is a separate extension** | If a future requirement calls for a School Admin to add/hide/rename menu items for their specific school, the correct extension is a `SchoolNavigationOverrides` table (a delta table, not a full duplicate), not `SchoolId` on the base `NavigationMenus` table. This avoids polluting the base model now for a deferred requirement. |
| **Feature flags already handle conditional visibility** | The `FeatureFlag` column (e.g., `FEATURE_REPORTS_V2`) provides the mechanism for future subscription-tier-based or rollout-based menu visibility without needing per-school rows. |

**Conclusion:** `NavigationMenus` is a platform-level, globally-managed catalog. It carries `PortalType` (which determines which portal context a menu item belongs to) but not `SchoolId`.

---

### 2.2 Updated ERD — Navigation Module

```mermaid
erDiagram
    NAVIGATION_MENUS ||--o{ NAVIGATION_MENUS : "parent-child (self-ref)"
    NAVIGATION_MENUS }o--o| PERMISSIONS : "requires (nullable)"

    NAVIGATION_MENUS {
        uniqueidentifier Id PK
        nvarchar Name
        nvarchar Code UK
        nvarchar Route
        nvarchar Icon
        uniqueidentifier ParentId FK "nullable self-ref"
        tinyint PortalType "1=Platform,2=School"
        uniqueidentifier RequiredPermissionId FK "nullable"
        int DisplayOrder
        bit IsVisible
        bit IsEnabled
        nvarchar FeatureFlag "nullable"
        datetime2 CreatedAt
        uniqueidentifier CreatedBy
        datetime2 UpdatedAt
        uniqueidentifier UpdatedBy
        datetime2 DeletedAt
        uniqueidentifier DeletedBy
        bit IsDeleted
        rowversion RowVersion
    }
    PERMISSIONS {
        uniqueidentifier Id PK
        nvarchar Resource
        nvarchar Action
        nvarchar Code
    }
```

---

### 2.3 NavigationMenus Table DDL

```sql
CREATE TABLE NavigationMenus (
    Id                   UNIQUEIDENTIFIER  NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    Name                 NVARCHAR(100)     NOT NULL,                -- Display label, e.g. 'Students'
    Code                 NVARCHAR(100)     NOT NULL,                -- Stable machine key, e.g. 'school.students'
    Route                NVARCHAR(200)     NOT NULL,                -- Frontend route, e.g. '/students'
    Icon                 NVARCHAR(100)     NULL,                    -- Icon identifier, e.g. 'PeopleIcon'
    ParentId             UNIQUEIDENTIFIER  NULL
                         REFERENCES NavigationMenus(Id)
                         ON DELETE NO ACTION,                       -- Self-referential; no cascade
    PortalType           TINYINT           NOT NULL,                -- 1=Platform, 2=School
    RequiredPermissionId UNIQUEIDENTIFIER  NULL
                         REFERENCES Permissions(Id)
                         ON DELETE NO ACTION,                       -- NULL = visible to all authenticated users of this portal
    DisplayOrder         INT               NOT NULL DEFAULT (0),    -- Ascending sort within the same ParentId
    IsVisible            BIT               NOT NULL DEFAULT (1),    -- Controls whether the item appears in the menu at all
    IsEnabled            BIT               NOT NULL DEFAULT (1),    -- Controls greyed-out / clickable state
    FeatureFlag          NVARCHAR(100)     NULL,                    -- e.g. 'FEATURE_AI_ASSISTANT' — reserved for future conditional rollout

    -- Standard audit columns (Section 2.2 of Database Design Document)
    CreatedAt            DATETIME2         NOT NULL DEFAULT (SYSUTCDATETIME()),
    CreatedBy            UNIQUEIDENTIFIER  NOT NULL,
    UpdatedAt            DATETIME2         NULL,
    UpdatedBy            UNIQUEIDENTIFIER  NULL,
    DeletedAt            DATETIME2         NULL,
    DeletedBy            UNIQUEIDENTIFIER  NULL,
    IsDeleted            BIT               NOT NULL DEFAULT (0),
    RowVersion           ROWVERSION        NOT NULL
);

-- Unique code per portal type (a platform menu and school menu may share a code like 'dashboard'
-- if desired, but within one portal type all codes must be unique)
CREATE UNIQUE INDEX IX_NavigationMenus_Code
    ON NavigationMenus(PortalType, Code)
    WHERE IsDeleted = 0;

-- Primary query pattern: "give me all top-level school portal menu items, ordered"
CREATE INDEX IX_NavigationMenus_Portal_Parent_Order
    ON NavigationMenus(PortalType, ParentId, DisplayOrder)
    WHERE IsDeleted = 0 AND IsVisible = 1;

-- Lookup by permission: "which menu items require this permission?" (used in admin UI, future)
CREATE INDEX IX_NavigationMenus_Permission
    ON NavigationMenus(RequiredPermissionId)
    WHERE RequiredPermissionId IS NOT NULL AND IsDeleted = 0;
```

**Column semantics clarified:**

| Column | IsVisible = 0 | IsEnabled = 0 | IsDeleted = 1 |
|---|---|---|---|
| **Meaning** | Item is completely hidden from menu (even if user has permission) | Item is shown but greyed-out and not clickable (feature coming soon, subscription tier) | Soft-deleted; never returned by any query |
| **Use case** | Hiding a menu item for all users during a platform maintenance window | Showing "AI Assistant 🔜" to all users while the feature is in development | Permanently removing a deprecated menu item without losing audit trail |

---

### 2.4 Soft Delete Behavior

`NavigationMenus` follows the standard soft-delete pattern:
- The EF Core Global Query Filter applies `WHERE IsDeleted = 0` automatically to all queries against this table.
- Deleting a **parent** menu item (one with children) is blocked at the application layer with a `Conflict` result ("This menu item has child items. Remove child items first.") — consistent with the platform's no-cascade-delete policy.
- The filtered unique index `WHERE IsDeleted = 0` on `(PortalType, Code)` allows a soft-deleted menu item's code to be reused in a new row without constraint violation.

---

### 2.5 Seed Data (EF Core HasData Migration)

This seed data is inserted via EF Core `HasData()` in the initial migration. All rows use deterministic GUIDs (generated once at design time and hardcoded) so re-running migrations is idempotent.

#### Platform Portal Seed

```sql
-- Platform Portal: PortalType = 1
-- All items at root level (ParentId = NULL) unless noted
-- RequiredPermissionId values reference the Permissions seed from 04-Database-Design Section 9.3

INSERT INTO NavigationMenus
    (Id, Name, Code, Route, Icon, ParentId, PortalType, RequiredPermissionId, DisplayOrder, IsVisible, IsEnabled, FeatureFlag, CreatedAt, CreatedBy)
VALUES
    ('a1000001-0000-0000-0000-000000000001', 'Dashboard',    'platform.dashboard',    '/dashboard',    'DashboardIcon',  NULL, 1, NULL,                                          1,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('a1000001-0000-0000-0000-000000000002', 'Schools',      'platform.schools',      '/schools',      'SchoolIcon',     NULL, 1, /* Platform.OnboardSchool permId */NULL,       2,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('a1000001-0000-0000-0000-000000000003', 'Subscriptions','platform.subscriptions','/subscriptions','SubscriptionsIcon',NULL,1,/* Platform.ManageSubscriptions */NULL,       3,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('a1000001-0000-0000-0000-000000000004', 'Admins',       'platform.admins',       '/admins',       'AdminPanelIcon', NULL, 1, /* Platform.ManageAdmins */NULL,               4,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('a1000001-0000-0000-0000-000000000005', 'Support',      'platform.support',      '/support',      'SupportIcon',    NULL, 1, /* Audit.ViewAnySchool */NULL,                 5,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('a1000001-0000-0000-0000-000000000006', 'Audit Logs',   'platform.audit',        '/audit',        'HistoryIcon',    NULL, 1, /* Audit.ViewAnySchool */NULL,                 6,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('a1000001-0000-0000-0000-000000000007', 'Settings',     'platform.settings',     '/settings',     'SettingsIcon',   NULL, 1, /* Platform.ViewSettings */NULL,              7,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001');
```

#### School Portal Seed

```sql
-- School Portal: PortalType = 2
-- Note: Items with RequiredPermissionId = NULL are visible to ALL authenticated School Portal users
-- 'Reports' is a parent item with children — demonstrates hierarchical structure

INSERT INTO NavigationMenus
    (Id, Name, Code, Route, Icon, ParentId, PortalType, RequiredPermissionId, DisplayOrder, IsVisible, IsEnabled, FeatureFlag, CreatedAt, CreatedBy)
VALUES
    -- Root level items
    ('b2000001-0000-0000-0000-000000000001', 'Dashboard',     'school.dashboard',     '/dashboard',     'DashboardIcon',   NULL,                                    2, NULL,                              1,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000002', 'Students',      'school.students',      '/students',      'PeopleIcon',      NULL,                                    2, /* Student.View */NULL,            2,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000003', 'Teachers',      'school.teachers',      '/teachers',      'SchoolIcon',      NULL,                                    2, /* Teacher.View */NULL,            3,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000004', 'Parents',       'school.parents',       '/parents',       'FamilyIcon',      NULL,                                    2, /* Parent.View */NULL,             4,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000005', 'Classes',       'school.classes',       '/classrooms',    'ClassIcon',       NULL,                                    2, /* ClassRoom.View */NULL,          5,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000006', 'Attendance',    'school.attendance',    '/attendance',    'CheckIcon',       NULL,                                    2, /* Attendance.Mark */NULL,         6,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000007', 'Exams',         'school.exams',         '/exams',         'QuizIcon',        NULL,                                    2, /* Exam.View */NULL,               7,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000008', 'Fees',          'school.fees',          '/fees',          'PaymentIcon',     NULL,                                    2, /* Fee.ViewInstallments */NULL,    8,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000009', 'Assignments',   'school.assignments',   '/assignments',   'AssignmentIcon',  NULL,                                    2, /* Assignment.ViewClass */NULL,    9,  1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000010', 'Leave',         'school.leave',         '/leaves',        'EventNoteIcon',   NULL,                                    2, /* Leave.View */NULL,              10, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000011', 'Notifications', 'school.notifications', '/notifications', 'NotificationsIcon',NULL,                                   2, /* Notification.View */NULL,       11, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),

    -- Reports: parent item (no permission — the children each have their own)
    ('b2000001-0000-0000-0000-000000000012', 'Reports',       'school.reports',       '/reports',       'BarChartIcon',    NULL,                                    2, NULL,                              12, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),

    -- Reports children (ParentId = b2000001-0000-0000-0000-000000000012)
    ('b2000001-0000-0000-0000-000000000013', 'Student Report',    'school.reports.students',    '/reports/students',    'PeopleIcon',    'b2000001-0000-0000-0000-000000000012', 2, /* Report.ViewStudentList */NULL, 1, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000014', 'Attendance Report', 'school.reports.attendance',  '/reports/attendance',  'CheckIcon',     'b2000001-0000-0000-0000-000000000012', 2, /* Report.ViewAttendance */NULL,  2, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000015', 'Exam Report',       'school.reports.exams',       '/reports/exams',       'QuizIcon',      'b2000001-0000-0000-0000-000000000012', 2, /* Report.ViewExam */NULL,        3, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),
    ('b2000001-0000-0000-0000-000000000016', 'Financial Report',  'school.reports.financial',   '/reports/financial',   'MoneyIcon',     'b2000001-0000-0000-0000-000000000012', 2, /* Report.ViewFinancial */NULL,   4, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),

    -- Audit Log (School Admin only)
    ('b2000001-0000-0000-0000-000000000017', 'Audit Log',     'school.audit',         '/audit',         'HistoryIcon',     NULL,                                    2, /* Audit.ViewSchool */NULL,        13, 1, 1, NULL, SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001'),

    -- AI Assistant (future — IsEnabled=0, FeatureFlag set)
    ('b2000001-0000-0000-0000-000000000018', 'AI Assistant',  'school.ai',            '/ai',            'AutoAwesomeIcon', NULL,                                    2, NULL,                              14, 1, 0, 'FEATURE_AI_ASSISTANT', SYSUTCDATETIME(), '00000000-0000-0000-0000-000000000001');
```

**Note on `RequiredPermissionId` seed values:** The `NULL` placeholders above must be replaced with the actual `Permissions.Id` GUIDs from the permissions seed (04-Database-Design Section 9.2 / 05-RBAC-Permissions Section 9.1). In the EF Core `HasData()` implementation, this is done by joining on `Permission.Code` during the seeder, not by hardcoding GUIDs in migration scripts.

---

### 2.6 Query Patterns

**Pattern 1: Get all navigation items for a portal (base query — pre-permission filter)**
```sql
SELECT Id, Name, Code, Route, Icon, ParentId, RequiredPermissionId, DisplayOrder, IsVisible, IsEnabled, FeatureFlag
FROM NavigationMenus
WHERE PortalType = @portalType
  AND IsDeleted = 0
  AND IsVisible = 1
ORDER BY ParentId NULLS FIRST, DisplayOrder ASC;
-- Note: EF Core's Global Query Filter applies IsDeleted = 0 automatically
```

**Pattern 2: After base fetch, filter by caller's permissions (in application layer, not SQL)**
```csharp
// Application layer filters in-memory after the base DB fetch
// This avoids a complex JOIN against the caller's permission set in SQL,
// which would vary per-user and defeat query plan caching.
var allItems = await _db.NavigationMenus
    .Where(n => n.PortalType == portalType)
    .OrderBy(n => n.ParentId).ThenBy(n => n.DisplayOrder)
    .ToListAsync();

var userPermissionCodes = _currentUser.Permissions; // from in-memory permission cache

var visibleItems = allItems.Where(n =>
    n.RequiredPermissionId == null ||                                    // no permission required
    userPermissionCodes.Contains(n.RequiredPermission.Code)             // user has required permission
).ToList();
```

**Why filter in-memory rather than SQL JOIN?** The user's permission set is already in the in-memory permission cache (HLD Section 7.2). Doing the filter in SQL would require passing a variable-length permission list as a parameter or using a `WHERE EXISTS (SELECT ...)` correlated subquery — both defeat SQL Server's query plan caching. Since `NavigationMenus` is a small, stable table (< 50 rows), loading all items for the portal type and filtering in memory is faster and simpler.

---

### 2.7 Indexes (consolidated)

```sql
-- Already defined in Section 2.3 above; consolidated here for the document record:

-- 1. Primary API query: portal + parent + order (covers GetNavigationMenuQuery exactly)
CREATE INDEX IX_NavigationMenus_Portal_Parent_Order
    ON NavigationMenus(PortalType, ParentId, DisplayOrder)
    WHERE IsDeleted = 0 AND IsVisible = 1;

-- 2. Unique code per portal (prevents duplicate menu codes; soft-delete-aware)
CREATE UNIQUE INDEX IX_NavigationMenus_Code
    ON NavigationMenus(PortalType, Code)
    WHERE IsDeleted = 0;

-- 3. Permission lookup (platform admin UI — which menus require this permission)
CREATE INDEX IX_NavigationMenus_Permission
    ON NavigationMenus(RequiredPermissionId)
    WHERE RequiredPermissionId IS NOT NULL AND IsDeleted = 0;
```

---

## 3. BRD Changes (01-BRD — Patch)

### 3.1 Section 4.1 — In Scope Additions

Add to the In Scope list:
> - Backend-driven navigation: menu structure, hierarchy, permission mapping, and visibility are stored in the database and served via API. The frontend contains no hardcoded navigation configuration.

### 3.2 New Functional Requirements (append to Section 7)

**Section 7.18 — Navigation Management**

| ID | Requirement | Priority |
|---|---|---|
| FR-NAV-01 | All sidebar navigation items for both portals must be stored in the database (`NavigationMenus`) and served to the frontend via API | M |
| FR-NAV-02 | The navigation API must return only items the authenticated user has permission to access, based on the `RequiredPermissionId` → `Permissions` linkage | M |
| FR-NAV-03 | Navigation must support parent-child hierarchy (nested menus) of at least two levels deep | M |
| FR-NAV-04 | Navigation items must support independent `IsVisible` (hidden) and `IsEnabled` (disabled/greyed-out) states | M |
| FR-NAV-05 | Navigation items must support a `FeatureFlag` field that can be used to conditionally show/hide items based on platform-level feature toggles | S |
| FR-NAV-06 | Super Admin must be able to update navigation item visibility, enabled state, display order, and name through a platform management API without a frontend code change or deployment | S |

---

## 4. HLD Changes (02-HLD — Patch)

### 4.1 Section 5 — Component Diagram Update

Add `NavigationModule` to the Application Layer components:

```mermaid
flowchart TB
    subgraph AppLayer["Application Layer (addition)"]
        NAV["Navigation Module<br/>GetNavigationMenuQuery<br/>(filters by PortalType + caller permissions)<br/>ManageNavigationMenuCommand (Super Admin only)"]
    end
    NAV --> REPO["Repositories"]
    REPO --> EFC["EF Core (NavigationMenus — no Global Tenant Filter;<br/>this table is platform-managed, not tenant-scoped)"]
```

**Important EF Core filter note:** `NavigationMenus` does **not** have the tenant isolation Global Query Filter applied (unlike `Students`, `Teachers`, etc.) because it is not a tenant-scoped table. It has only the soft-delete Global Query Filter (`WHERE IsDeleted = 0`). This is intentional and consistent with other platform-level tables (`Schools`, `Subscriptions`, `Services`).

### 4.2 Section 8 — Cross-Cutting Concerns Addition

**Section 8.5 — Navigation Caching**

The navigation menu is an ideal caching candidate:
- The underlying data changes rarely (only when a Super Admin updates menu configuration)
- It is read on every page load (Sidebar renders on mount)
- The data is small (< 50 rows)

**Caching strategy:**
- Navigation is cached per `(PortalType, UserId)` in the backend in-memory cache with a **5-minute TTL**.
- When a Super Admin executes `ManageNavigationMenuCommand` (update/reorder/toggle visibility), the navigation cache for the affected `PortalType` is invalidated immediately (all users of that portal type).
- The frontend also caches the navigation response via React Query with a **5-minute `staleTime`** and refetches on window focus.
- This means a navigation change made by a Super Admin propagates to all users within at most 5 minutes — acceptable for a configuration change (not a real-time event).

---

## 5. LLD Changes (03-LLD — Patch)

### 5.1 New Domain Entity: NavigationMenu

Add to Section 3 (Domain Model):

```mermaid
classDiagram
    class NavigationMenu {
        +Guid Id
        +string Name
        +string Code
        +string Route
        +string? Icon
        +Guid? ParentId
        +PortalType PortalType
        +Guid? RequiredPermissionId
        +int DisplayOrder
        +bool IsVisible
        +bool IsEnabled
        +string? FeatureFlag
        +UpdateVisibility(bool isVisible, Guid actorId)
        +UpdateEnabled(bool isEnabled, Guid actorId)
        +Reorder(int newDisplayOrder, Guid actorId)
    }
    class PortalType {
        <<enumeration>>
        Platform
        School
    }
    class Permission {
        +Guid Id
        +string Resource
        +string Action
        +string Code
    }
    NavigationMenu --> PortalType
    NavigationMenu "0..1" --> "1" Permission : "requires (nullable)"
    NavigationMenu "0..1" --> "*" NavigationMenu : "parent-child"
```

`NavigationMenu` is a **platform entity** (not a `TenantEntity` subclass from LLD Section 2.4) — it inherits from `SoftDeletableEntity` only, not from `TenantEntity`. This is consistent with `School`, `Subscription`, and `Service`.

### 5.2 New Command & Query

Add to Section 5 (Module Service Interactions Table):

| Module | New Commands | New Queries | New Domain Events |
|---|---|---|---|
| Navigation | `UpdateNavigationMenuCommand`, `ReorderNavigationMenuCommand` | `GetNavigationMenuQuery` | `NavigationMenuUpdatedEvent` |

### 5.3 New Sequence Diagram: Navigation Resolution on Login

```mermaid
sequenceDiagram
    participant SPA
    participant NavCtrl as NavigationController
    participant Cache as IMemoryCache
    participant H as GetNavigationMenuQueryHandler
    participant Perm as ICurrentUserService
    participant Repo as NavigationMenuRepository

    SPA->>NavCtrl: GET /api/v1/navigation/menu (after login)
    NavCtrl->>Cache: Check cache key: nav_{portalType}_{userId}
    alt Cache hit (within 5-min TTL)
        Cache-->>NavCtrl: Cached hierarchical tree
        NavCtrl-->>SPA: 200 + tree (fast path)
    else Cache miss
        NavCtrl->>H: Send(GetNavigationMenuQuery)
        H->>Perm: Get caller's PortalType + permission set
        H->>Repo: Fetch all NavigationMenus WHERE PortalType = @portalType AND IsDeleted = 0
        Repo-->>H: Flat list of NavigationMenu entities
        H->>H: Filter: keep items where RequiredPermissionId is NULL<br/>OR caller.Permissions contains item.Permission.Code
        H->>H: Filter: keep items where IsEnabled = false (include but mark disabled)<br/>Filter: remove items where IsVisible = false
        H->>H: Build tree: group by ParentId, sort by DisplayOrder
        H->>Cache: Store result with 5-min TTL under key nav_{portalType}_{userId}
        H-->>NavCtrl: Result<NavigationTreeResponse>
        NavCtrl-->>SPA: 200 + hierarchical tree
    end
```

**Key behavior clarified:**
- `IsVisible = false` → item **excluded** from response entirely
- `IsEnabled = false` → item **included** in response with `isEnabled: false` so frontend can render it greyed-out
- `RequiredPermissionId = null` → item visible to **all authenticated users** of that portal type (e.g., Dashboard, Notifications)
- Items the user lacks permission for → **excluded** from response (not sent at all, not just hidden — defense in depth)

---

## 6. RBAC Changes (05-RBAC-Permissions — Patch)

### 6.1 New Permission: Navigation Management

Add to Section 4.1 (Platform Permissions):

| Code | Description |
|---|---|
| `Navigation.View` | View navigation menu configuration (Super Admin / Admin) |
| `Navigation.Manage` | Create, update, reorder, enable/disable navigation menu items (Super Admin only) |

### 6.2 Permission Matrix Updates

**Platform Portal Matrix** (add rows):

| Permission | SuperAdmin | Admin | SupportExec |
|---|:---:|:---:|:---:|
| `Navigation.View` | ✓ | ✓ | — |
| `Navigation.Manage` | ✓ | — | — |

### 6.3 Navigation → Permission Linkage Model

The `NavigationMenus.RequiredPermissionId` foreign key creates a direct database relationship between a menu item and its gating permission. This is the authoritative mapping — not a string match, not a convention. This means:

```
NavigationMenu("Students", RequiredPermissionId → Permission("Student.View"))
```

When the `GetNavigationMenuQueryHandler` runs, it loads navigation items with their `Permission.Code` (via a single JOIN at query time) and filters against the caller's in-memory permission set. There is exactly one place this mapping lives — the `NavigationMenus` table — eliminating the previous dual-definition problem (permission string in `schoolNavConfig.ts` AND in the permissions catalog).

### 6.4 Permissions Seed Addition

Add to Section 9.2 of RBAC document:

```sql
INSERT INTO Permissions (Id, Resource, Action) VALUES
  (NEWID(), 'Navigation', 'View'),
  (NEWID(), 'Navigation', 'Manage');
```

Add to RolePermissions seed:
```sql
-- Super Admin gets both
INSERT INTO RolePermissions ...
WHERE r.Name = 'SuperAdmin' AND p.Code IN ('Navigation.View', 'Navigation.Manage');

-- Admin gets View only
INSERT INTO RolePermissions ...
WHERE r.Name = 'Admin' AND p.Code = 'Navigation.View';
```

### 6.5 Updated Architecture Test

The architecture test from 09-Deployment-DevOps Section 3.1 must be extended:

```csharp
[Fact]
public void Every_Command_Must_Have_RequiresPermission_Attribute()
{
    // Now includes ManageNavigationMenuCommand
    // GetNavigationMenuQuery is exempt — it is self-authorizing
    // (all authenticated users can call it; the handler applies permission filtering internally)
    var commandTypes = typeof(Application.AssemblyMarker).Assembly
        .GetTypes()
        .Where(t => t.IsAssignableTo(typeof(ICommand<>)));  // Queries exempted from this check

    foreach (var type in commandTypes)
    {
        Assert.True(
            type.GetCustomAttribute<RequiresPermissionAttribute>() != null,
            $"{type.Name} is missing [RequiresPermission] attribute."
        );
    }
}
```

Note: `GetNavigationMenuQuery` does **not** need a `[RequiresPermission]` attribute — it is callable by any authenticated user of either portal type. The filtering of what they actually see is done inside the handler (Section 5.3 above), not at the pipeline gate level.

---

## 7. API Design Changes (07-API-Design — Patch)

### 7.1 New Navigation Endpoints

Insert as a new section between Section 11 (Communication) and Section 12 (Reporting):

**Section 11.5 — Navigation**

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/navigation/menu` | Authenticated (any role) | Get permission-filtered hierarchical navigation tree for the caller's portal type |
| `GET` | `/api/v1/platform/navigation-menus` | `Navigation.View` | List all navigation items (flat, with hierarchy metadata) for platform admin review |
| `PUT` | `/api/v1/platform/navigation-menus/{id}` | `Navigation.Manage` | Update name, icon, visibility, enabled state, display order |
| `PATCH` | `/api/v1/platform/navigation-menus/{id}/reorder` | `Navigation.Manage` | Update display order only (optimized for drag-and-drop reorder UI) |

**Note:** `POST` (create) and `DELETE` (remove) navigation items are intentionally omitted from the MVP management API. Navigation items are seeded via database migration. Super Admins can toggle visibility/enabled state and reorder — they cannot add or delete items through the UI in MVP. This prevents accidental creation of orphaned routes. Add create/delete endpoints when a full navigation builder UI is warranted.

---

### 7.2 GET /api/v1/navigation/menu

**Request:** No body. No query parameters. The API infers `PortalType` from the caller's resolved `TenantType` (HLD Section 6.2 — `admin.smsplatform.com` → Platform; any school subdomain → School).

**Response:** `200`

```json
{
  "data": [
    {
      "id": "b2000001-0000-0000-0000-000000000001",
      "name": "Dashboard",
      "code": "school.dashboard",
      "route": "/dashboard",
      "icon": "DashboardIcon",
      "displayOrder": 1,
      "isEnabled": true,
      "children": []
    },
    {
      "id": "b2000001-0000-0000-0000-000000000002",
      "name": "Students",
      "code": "school.students",
      "route": "/students",
      "icon": "PeopleIcon",
      "displayOrder": 2,
      "isEnabled": true,
      "children": []
    },
    {
      "id": "b2000001-0000-0000-0000-000000000012",
      "name": "Reports",
      "code": "school.reports",
      "route": "/reports",
      "icon": "BarChartIcon",
      "displayOrder": 12,
      "isEnabled": true,
      "children": [
        {
          "id": "b2000001-0000-0000-0000-000000000013",
          "name": "Student Report",
          "code": "school.reports.students",
          "route": "/reports/students",
          "icon": "PeopleIcon",
          "displayOrder": 1,
          "isEnabled": true,
          "children": []
        },
        {
          "id": "b2000001-0000-0000-0000-000000000016",
          "name": "Financial Report",
          "code": "school.reports.financial",
          "route": "/reports/financial",
          "icon": "MoneyIcon",
          "displayOrder": 4,
          "isEnabled": true,
          "children": []
        }
      ]
    },
    {
      "id": "b2000001-0000-0000-0000-000000000018",
      "name": "AI Assistant",
      "code": "school.ai",
      "route": "/ai",
      "icon": "AutoAwesomeIcon",
      "displayOrder": 14,
      "isEnabled": false,
      "children": []
    }
  ]
}
```

**Behavior notes:**
- Items the user lacks permission for are **not present** in the response (not just `isEnabled: false`).
- Items with `IsVisible = false` are **not present** in the response.
- Items with `IsEnabled = false` **are present** (e.g., AI Assistant above) so the frontend can render a "coming soon" disabled item.
- The response is a **tree**, not a flat list. `children` is always an array (never null) — empty array for leaf nodes.
- A parent item (e.g., Reports) is included in the response even if the user has permission for only one of its children. It would be excluded only if the user has permission for **none** of its children (handler prunes empty parent groups).
- `isVisible` is **not** returned in the response body — items not returned are implicitly not visible. This prevents the frontend from having to filter again.

**TypeScript response type:**

```typescript
interface NavigationItem {
  id: string;
  name: string;
  code: string;
  route: string;
  icon: string | null;
  displayOrder: number;
  isEnabled: boolean;
  children: NavigationItem[];    // recursive; empty array for leaf nodes
}

interface NavigationMenuResponse {
  data: NavigationItem[];
}
```

---

### 7.3 PUT /api/v1/platform/navigation-menus/{id}

**Request:**
```json
{
  "name": "Schools",
  "icon": "BusinessIcon",
  "isVisible": true,
  "isEnabled": true,
  "displayOrder": 2,
  "featureFlag": null
}
```

**Response:** `200`
```json
{
  "data": { "id": "..." }
}
```

**Behavior:**
- `route`, `code`, `parentId`, `portalType`, `requiredPermissionId` are **not updatable via this endpoint**. These are structural properties managed via migration. A platform admin can change display properties (name, icon, order, visibility, enabled state) but not the URL a menu item points to or its permission gate — those are schema-level decisions.
- On success, the navigation cache for the affected `PortalType` is invalidated (Section 4.2 of this document).
- Raises `NavigationMenuUpdatedEvent` → audit log (FR-AUD-01 coverage maintained).

---

### 7.4 Caching Headers

The `GET /api/v1/navigation/menu` response carries:

```
Cache-Control: private, max-age=300
ETag: "<hash of the returned tree>"
```

`private` prevents shared/proxy caching (each user's response is permission-filtered differently). `max-age=300` (5 minutes) aligns with the backend cache TTL. `ETag` enables the frontend React Query to use `If-None-Match` for conditional requests — if the nav hasn't changed, the server returns `304 Not Modified` with no body, saving bandwidth on the frequent polling.

---

## 8. Frontend Architecture Changes (06-Frontend-Architecture — Patch)

### 8.1 Breaking Changes to Existing Design

The following elements from the original 06-Frontend-Architecture are **removed**:

| Removed | Replacement |
|---|---|
| `src/portals/platform/routes/platformNavConfig.ts` | Navigation data fetched from `GET /api/v1/navigation/menu` |
| `src/portals/school/routes/schoolNavConfig.ts` | Same |
| `schoolNavItems.filter(item => hasPermission(item.permission))` in `Sidebar.tsx` | Removed — backend handles permission filtering before sending the response |
| Static `NavItem[]` type with hardcoded permission strings | `NavigationItem` type (Section 7.2 above) |

**No changes required to:**
- `PermissionGuard` route guards (still needed — route-level auth remains; nav API drives *display*, route guards drive *access*)
- `usePermissions` hook (still used for non-nav permission checks: show/hide buttons, inline actions)
- Redux `authSlice` / `tenantSlice`

**Important:** The removal of the static nav config does **not** remove route-level `PermissionGuard` wrappers. Navigation controls what the user *sees* in the sidebar. Route guards control what happens if they *navigate directly* to a URL. Both layers are required — the nav API is not a replacement for route authorization.

---

### 8.2 New API Module

Add to `src/shared/api/`:

```typescript
// src/shared/api/navigationApi.ts
import api from './axiosInstance';
import { NavigationItem } from '../types/navigation.types';

export const navigationApi = {
  getMenu: () =>
    api.get<{ data: NavigationItem[] }>('/api/v1/navigation/menu').then(r => r.data),
};
```

---

### 8.3 New Hook: useNavigationMenu

```typescript
// src/shared/hooks/useNavigationMenu.ts
import { useQuery } from '@tanstack/react-query';
import { navigationApi } from '../api/navigationApi';

export const navigationKeys = {
  menu: ['navigation', 'menu'] as const,
};

export function useNavigationMenu() {
  return useQuery({
    queryKey: navigationKeys.menu,
    queryFn: navigationApi.getMenu,
    staleTime: 5 * 60 * 1000,         // 5 minutes — matches backend cache TTL
    gcTime: 10 * 60 * 1000,           // Keep in React Query cache for 10 min
    refetchOnWindowFocus: true,        // Picks up changes if user returns after a nav update
    select: (res) => res.data,         // Unwrap the envelope
  });
}
```

---

### 8.4 Updated Sidebar Component

Replace the previous static-config Sidebar with:

```typescript
// src/shared/components/layout/Sidebar.tsx
import { useNavigationMenu } from '../../hooks/useNavigationMenu';
import { NavItem } from './NavItem';
import { NavGroup } from './NavGroup';
import { NavigationItem } from '../../types/navigation.types';

export function Sidebar() {
  const { data: navItems = [], isLoading } = useNavigationMenu();

  if (isLoading) return <SidebarSkeleton />;

  return (
    <nav>
      {navItems.map(item =>
        item.children.length > 0
          ? <NavGroup key={item.id} item={item} />     // nested menu group
          : <NavItem key={item.id} item={item} />      // leaf item
      )}
    </nav>
  );
}
```

**`NavItem` component (leaf node):**

```typescript
// src/shared/components/layout/NavItem.tsx
interface NavItemProps {
  item: NavigationItem;
  depth?: number;
}

export function NavItem({ item, depth = 0 }: NavItemProps) {
  const location = useLocation();
  const isActive = location.pathname.startsWith(item.route);

  return (
    <Tooltip title={item.isEnabled ? '' : 'Coming Soon'} placement="right">
      <span>  {/* Tooltip requires a non-disabled child */}
        <MuiListItemButton
          component={item.isEnabled ? RouterLink : 'div'}
          to={item.isEnabled ? item.route : undefined}
          disabled={!item.isEnabled}
          selected={isActive && item.isEnabled}
          sx={{ pl: 2 + depth * 2 }}   // indent children by depth
        >
          <ListItemIcon>
            <DynamicIcon name={item.icon} />
          </ListItemIcon>
          <ListItemText primary={item.name} />
          {!item.isEnabled && (
            <Chip label="Soon" size="small" variant="outlined" />
          )}
        </MuiListItemButton>
      </span>
    </Tooltip>
  );
}
```

**`NavGroup` component (parent with children):**

```typescript
// src/shared/components/layout/NavGroup.tsx
export function NavGroup({ item }: { item: NavigationItem }) {
  const [open, setOpen] = useState(true);     // expanded by default
  const location = useLocation();
  const isAnyChildActive = item.children.some(c => location.pathname.startsWith(c.route));

  return (
    <>
      <MuiListItemButton onClick={() => setOpen(o => !o)} selected={isAnyChildActive}>
        <ListItemIcon><DynamicIcon name={item.icon} /></ListItemIcon>
        <ListItemText primary={item.name} />
        {open ? <ExpandLessIcon /> : <ExpandMoreIcon />}
      </MuiListItemButton>
      <Collapse in={open}>
        <List disablePadding>
          {item.children.map(child =>
            child.children.length > 0
              ? <NavGroup key={child.id} item={child} />    // supports 3rd level if ever needed
              : <NavItem key={child.id} item={child} depth={1} />
          )}
        </List>
      </Collapse>
    </>
  );
}
```

**`DynamicIcon` component (resolves icon string to MUI icon):**

```typescript
// src/shared/components/ui/DynamicIcon.tsx
// MUI icons are individually imported to prevent bundle bloat.
// The icon map is the ONLY place icon strings are resolved —
// adding a new icon to the DB only requires adding it to this map.
const ICON_MAP: Record<string, React.ComponentType> = {
  DashboardIcon,
  PeopleIcon,
  SchoolIcon,
  CheckIcon,
  QuizIcon,
  PaymentIcon,
  AssignmentIcon,
  EventNoteIcon,
  NotificationsIcon,
  BarChartIcon,
  HistoryIcon,
  AutoAwesomeIcon,
  FamilyIcon,
  ClassIcon,
  BusinessIcon,
  SubscriptionsIcon,
  AdminPanelIcon,
  SupportIcon,
  SettingsIcon,
  MoneyIcon,
};

export function DynamicIcon({ name }: { name: string | null }) {
  if (!name) return <CircleIcon fontSize="small" />;    // fallback
  const Icon = ICON_MAP[name] ?? CircleIcon;
  return <Icon />;
}
```

---

### 8.5 Badge Support

To display a notification count badge on the Notifications menu item (unread count), the frontend cannot rely on the navigation API to supply dynamic badge counts (that would make the nav endpoint non-cacheable). Instead:

```typescript
// NavItem renders a badge if the item code matches a known badge source
function NavItemBadge({ itemCode }: { itemCode: string }) {
  const { unreadCount } = useSelector((s: RootState) => s.notifications);

  if (itemCode === 'school.notifications' && unreadCount > 0) {
    return <Badge badgeContent={unreadCount} color="error" max={99} />;
  }
  return null;
}
```

The badge data comes from the Redux `notificationsSlice` (polled independently), not from the navigation API. This keeps the navigation response cacheable and the badge real-time.

---

### 8.6 Folder Structure Changes

**Remove:**
```
src/portals/platform/routes/platformNavConfig.ts    ← DELETED
src/portals/school/routes/schoolNavConfig.ts         ← DELETED
```

**Add:**
```
src/shared/
├── api/
│   └── navigationApi.ts             ← NEW
├── hooks/
│   └── useNavigationMenu.ts         ← NEW
├── types/
│   └── navigation.types.ts          ← NEW
└── components/
    └── layout/
        ├── Sidebar.tsx              ← REWRITTEN (dynamic, no static config)
        ├── NavItem.tsx              ← NEW
        ├── NavGroup.tsx             ← NEW
        └── DynamicIcon.tsx          ← NEW
```

---

### 8.7 Adding a New Menu Item — Zero Frontend Changes

The payoff of this architecture: when a new feature is added (e.g., "Timetable" module), the workflow is:

1. Add an EF Core migration inserting a new `NavigationMenus` row with the route, icon, required permission, and display order.
2. Add the corresponding route in `schoolRoutes.tsx` with a `PermissionGuard`.
3. Add the icon to `DynamicIcon.tsx`'s `ICON_MAP` if it's a new icon.
4. Deploy.

Steps 1 and 2 are required regardless of architecture. Step 3 is the only new step, and it's a 2-line change. There is no `navConfig.ts` to update, no sidebar array to modify, no permission string to coordinate between frontend and backend configs.

---

## 9. Migration Impact Analysis

### 9.1 New Database Migration Required

```
Migration name: 20260622_AddNavigationMenus
Contains:
  - CREATE TABLE NavigationMenus (full DDL from Section 2.3)
  - CREATE INDEX (3 indexes from Section 2.7)
  - HasData() seed rows (all platform + school nav items from Section 2.5)
  - INSERT INTO Permissions ('Navigation', 'View'), ('Navigation', 'Manage')
  - INSERT INTO RolePermissions (Super Admin → both; Admin → View only)
```

This migration is **non-destructive** — it adds a new table and new seed rows. No existing tables are modified. It is safe to apply to an existing database at any phase.

### 9.2 Frontend Migration — Breaking Change

The static nav config removal is a **breaking change to the frontend** if the Sidebar has already been implemented. The migration path:

1. Remove `platformNavConfig.ts` and `schoolNavConfig.ts` files.
2. Remove the import and `filter()` call in the existing `Sidebar.tsx`.
3. Replace with `useNavigationMenu()` hook + dynamic render.
4. Add `navigationApi.ts`, `NavItem.tsx`, `NavGroup.tsx`, `DynamicIcon.tsx`.
5. Verify that all existing `PermissionGuard` route wrappers are **still in place** (they are not replaced by this change).

**If Phase 3 (School Foundation) hasn't started yet:** This change has zero migration cost — the static Sidebar was never built. Apply immediately.

**If Sidebar was already built:** Estimated 8–12 hours to refactor.

### 9.3 Testing Additions

New tests required for the navigation module:

| Test | Type | What it verifies |
|---|---|---|
| `Teacher_receives_teacher_navigation` | Integration | A Teacher JWT returns only items matching Teacher's permissions (no Fees, no Audit) |
| `Parent_receives_parent_navigation` | Integration | A Parent JWT returns Dashboard, Fees (linked), Notifications only |
| `StudentA_token_navigation_is_not_SchoolB_navigation` | Cross-tenant | Navigation endpoint returns items regardless of school (platform-managed), but only via correct portal |
| `SuperAdmin_can_disable_menu_item` | Integration | `PUT /platform/navigation-menus/{id}` with `isEnabled: false` → subsequent `GET /navigation/menu` does not include that item |
| `Disabled_item_appears_greyed` | Frontend | `isEnabled: false` item renders with `disabled` prop and "Soon" chip |
| `Cache_invalidated_on_nav_update` | Integration | After `PUT`, a fresh `GET /navigation/menu` returns updated data (not stale cached data) |
| `Empty_parent_group_excluded` | Integration | If a user has no permissions for any child of "Reports", the "Reports" parent item is also excluded from the response |

### 9.4 Phase 3 Sprint Impact (10-Roadmap-Tracker — Note)

In the Sprint Plan (Section 3 of 10-Roadmap-Tracker), **Sprint S09** ("School structure is ready") should include:

- T-NEW-01: `NavigationMenus` migration + seed data | Priority P1 | 4h | Phase 3
- T-NEW-02: `GetNavigationMenuQuery` handler + caching | Priority P1 | 5h | Phase 3
- T-NEW-03: `NavigationController` + `PUT` management endpoint | Priority P2 | 3h | Phase 3
- T-NEW-04: Frontend: `navigationApi`, `useNavigationMenu`, `NavItem`, `NavGroup`, `DynamicIcon` | Priority P1 | 8h | Phase 3
- T-NEW-05: Navigation integration tests (Section 9.3 above) | Priority P1 | 4h | Phase 3

**Estimated additional hours: 24h** (approximately 1 additional sprint week, absorbed within the Phase 3 buffer or added as Sprint S09b).

---

## 10. Recommendations

### 10.1 Icon Strategy

The `DynamicIcon` map approach (Section 8.4) is pragmatic but has a ceiling — if the platform grows to 50+ menu items with diverse icons, maintaining the map becomes tedious. When that threshold is reached, consider migrating to a CSS icon class string (e.g., Material Symbols font) stored in the `Icon` column, eliminating the map entirely. The `Icon` column stores an opaque string — the format it expects is an implementation detail that can evolve without a schema change.

### 10.2 Future: School-Level Navigation Overrides

When schools request the ability to rename or reorder menu items for their own portal (e.g., renaming "Students" to "Learners"), the correct extension is:

```sql
CREATE TABLE SchoolNavigationOverrides (
    Id            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SchoolId      UNIQUEIDENTIFIER NOT NULL REFERENCES Schools(Id),
    NavigationMenuId UNIQUEIDENTIFIER NOT NULL REFERENCES NavigationMenus(Id),
    OverrideName  NVARCHAR(100) NULL,      -- If set, replaces the base Name for this school
    IsVisible     BIT NULL,               -- If set, overrides base IsVisible for this school
    DisplayOrder  INT NULL,               -- If set, overrides base DisplayOrder for this school
    [StandardAuditColumns]
);
```

The `GetNavigationMenuQuery` handler would LEFT JOIN this table on `(SchoolId, NavigationMenuId)` and apply overrides after the base fetch. The base `NavigationMenus` table remains unchanged. This is the cleanest extension path that requires zero changes to the existing architecture.

### 10.3 Feature Flag Evaluation

The `FeatureFlag` column currently stores a string that the backend evaluates against a platform-level feature flag dictionary (stored in `AppConfiguration` or environment variables). A more robust future implementation would be a `FeatureFlags` table with per-school, per-plan, or A/B rollout support. The `FeatureFlag` column in `NavigationMenus` is intentionally opaque so that the evaluation logic can change without a schema migration.

---

## 11. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-22 | Initial Navigation Management Module Architecture Change Set |

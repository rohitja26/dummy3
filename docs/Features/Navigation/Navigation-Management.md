# Navigation Management Module

## Overview

The Navigation Management Module is the first fully secured business module built on top of the Authorization Foundation. It is responsible for delivering context-aware, permission-filtered hierarchical menus to clients (both Platform and School portals) and providing administrative CRUD operations.

## Architecture & Design Decisions

### 1. Unified Navigation Catalog (CHG-001)
To ensure the backend acts as the single source of truth, all route configurations, display properties, and permission linkages are stored centrally in the `NavigationMenus` table. This model avoids duplicating routing logic across frontends. 

### 2. Runtime CRUD vs. Seeding
While the MVP establishes the initial navigation structure via data seeding (which runs on deployment), we intentionally implemented full CRUD operations (`Create`, `Update`, `Delete`, `Reorder`, `ToggleStatus`).

**Why implement runtime CRUD if the data is seeded?**
This is a proactive architectural decision to support future runtime navigation management (e.g. dynamic features, white-labeling, user-defined menus) while remaining fully compatible with the initial seeded structure. 

### 3. Permission Handling

#### Administrative Management
All write operations (`CreateNavigationCommand`, `UpdateNavigationCommand`, etc.) and administrative read operations (`GetCompleteNavigationTreeQuery`, etc.) implement `IAuthorizableRequest`. They are strictly gated by `PermissionCodes.Navigation.Manage` and `PermissionCodes.Navigation.View` respectively, via the `AuthorizationBehavior`.

#### Current User Context (Self-Authorizing)
The primary endpoint `GET /api/v1/navigation/menu` (`GetNavigationMenuForCurrentUserQuery`) is accessible to **any authenticated user**. It does **not** implement `IAuthorizableRequest`. Instead, it resolves the caller's identity and effective permissions through `ICurrentUserService` and `IPermissionService`, and internally prunes any navigation nodes the user is not authorized to see. Empty parent nodes are also recursively pruned.

## CQRS Structure

| Operation | CQRS Handler | Required Permission |
| --- | --- | --- |
| Get Tree (Current User) | `GetNavigationMenuForCurrentUserQuery` | None (Filtered) |
| Get Complete Tree (Admin) | `GetCompleteNavigationTreeQuery` | `Navigation.View` |
| Get By ID | `GetNavigationByIdQuery` | `Navigation.View` |
| Get By Parent | `GetNavigationByParentQuery` | `Navigation.View` |
| Get Enabled | `GetEnabledNavigationQuery` | `Navigation.View` |
| Create Node | `CreateNavigationCommand` | `Navigation.Manage` |
| Update Node | `UpdateNavigationCommand` | `Navigation.Manage` |
| Delete Node | `DeleteNavigationCommand` | `Navigation.Manage` |
| Reorder Node | `ReorderNavigationCommand` | `Navigation.Manage` |
| Toggle Status | `ToggleNavigationStatusCommand` | `Navigation.Manage` |

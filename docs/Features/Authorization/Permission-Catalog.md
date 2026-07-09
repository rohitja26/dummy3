# Permission Catalog

The `PermissionCatalog` and `PermissionCodes` establish a strongly typed, centralized source of truth for all permissions within the Classivo platform.

## Purpose

Instead of hardcoding string literals (e.g., `"Student.View"`) throughout commands, queries, and UI authorization, the platform uses strongly typed constants (e.g., `PermissionCodes.Student.View`). This approach ensures:

1. **Compile-Time Safety**: Prevents typos when asserting permissions.
2. **Discoverability**: Developers can easily discover all available permissions by inspecting the `PermissionCodes` class.
3. **Synchronization**: The catalog is verified by unit tests to ensure every constant exists in the database seed and follows the required naming conventions.

## Organization & Naming Conventions

Permissions are grouped into static nested classes inside `PermissionCodes`. The nested class name corresponds to the **Resource** and the constant variable corresponds to the **Action**. The actual string value must be exactly `{Resource}.{Action}`.

### Example

```csharp
public static class PermissionCodes
{
    public static class Student
    {
        public const string View = "Student.View";
        public const string Create = "Student.Create";
        // ...
    }
}
```

## The Permission Catalog

The `PermissionCatalog` exposes a read-only collection containing all permission constants.

```csharp
var allPermissions = PermissionCatalog.All; 
```

The catalog uses reflection at static initialization time to discover every constant defined in `PermissionCodes`. This result is cached, meaning reflection incurs zero runtime penalty during normal application execution. 

## Usage Examples

**In CQRS Requests:**
```csharp
[RequiresPermission(PermissionCodes.Student.Create)]
public record CreateStudentCommand(...) : ICommand<Guid>;
```

**In Authorization Service:**
```csharp
if (!await _permissionService.HasPermissionAsync(PermissionCodes.Platform.ManageSubscriptions))
{
    return Result.Failure(Errors.Authorization.Forbidden);
}
```

## Future Extension Strategy

When new permissions are needed (e.g., for a new feature or module), you must:
1. Document the permission in `context/04-Security/05-RBAC-Permissions-School-Management-System.md`.
2. Seed the permission in `SystemPermissions.cs` and `DatabaseSeeder.cs`.
3. Add the corresponding constant to `PermissionCodes.cs`.

The test suite (`PermissionCatalogTests`) will automatically ensure that the application layer constants remain in exact synchronization with the domain layer seeds.

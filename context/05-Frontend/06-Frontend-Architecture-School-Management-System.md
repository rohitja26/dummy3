# Frontend Architecture Document
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 05-RBAC-Permissions
**Referenced By:** 07-API-Design

---

## 1. Purpose

This document defines the complete frontend architecture: folder structure, state management, routing strategy, portal separation, permission-driven navigation, API layer design, and component architecture. Every decision here is implementation-ready for a solo developer using AI-assisted tooling — ambiguity about where to put something or how to wire up a new feature is answered by this document, not left to per-feature judgment.

---

## 2. Technology Stack (confirmed from BRD)

| Concern | Library |
|---|---|
| Framework | React 18 + TypeScript |
| Global State | Redux Toolkit |
| Server State / Data Fetching | React Query (TanStack Query v5) |
| UI Component Library | Material UI (MUI) v5 |
| Routing | React Router v6 |
| Form Handling | React Hook Form + Zod (validation) |
| HTTP Client | Axios (with interceptors) |
| Build Tool | Vite |
| Testing | Vitest + React Testing Library |

---

## 3. Portal Separation Strategy

### 3.1 Single Codebase, Runtime Portal Resolution

As decided in HLD Section 4, one React application serves both portals. Portal identity is determined at runtime from `window.location.hostname`.

```typescript
// src/lib/portal.ts
export type PortalType = 'platform' | 'school';

export function resolvePortal(): PortalType {
  const host = window.location.hostname;
  if (host === 'admin.smsplatform.com' || host === 'admin.localhost') {
    return 'platform';
  }
  return 'school';
}

export const PORTAL = resolvePortal();
export const IS_PLATFORM = PORTAL === 'platform';
export const IS_SCHOOL = PORTAL === 'school';
```

### 3.2 Lazy-Loaded Portal Route Trees

```typescript
// src/App.tsx
const PlatformApp = lazy(() => import('./portals/platform/PlatformApp'));
const SchoolApp   = lazy(() => import('./portals/school/SchoolApp'));

export default function App() {
  return (
    <Suspense fallback={<FullScreenLoader />}>
      {IS_PLATFORM ? <PlatformApp /> : <SchoolApp />}
    </Suspense>
  );
}
```

The `PlatformApp` and `SchoolApp` chunks are independently code-split. A school user never downloads Platform Portal code. This satisfies the bandwidth concern from HLD Section 4's decision block.

### 3.3 Subdomain in Local Development

```
# .env.development
VITE_PORTAL_OVERRIDE=school        # 'platform' | 'school' | '' (auto-detect)
VITE_API_BASE_URL=http://localhost:5000
```

---

## 4. Folder Structure

```
src/
├── app/                            # App entry, global providers, store setup
│   ├── App.tsx
│   ├── store.ts                    # Redux store configuration
│   └── providers.tsx               # QueryClient, ThemeProvider, Router, Store
│
├── portals/
│   ├── platform/                   # Platform Portal (admin.smsplatform.com)
│   │   ├── PlatformApp.tsx         # Platform shell: layout, navigation, routes
│   │   ├── routes/
│   │   │   └── platformRoutes.tsx  # All Platform Portal route definitions
│   │   ├── pages/
│   │   │   ├── dashboard/
│   │   │   ├── schools/
│   │   │   ├── subscriptions/
│   │   │   ├── admins/
│   │   │   └── audit/
│   │   └── components/             # Platform-specific components
│   │
│   └── school/                     # School Portal (schoolname.smsplatform.com)
│       ├── SchoolApp.tsx           # School shell: layout, navigation, routes
│       ├── routes/
│       │   └── schoolRoutes.tsx    # All School Portal route definitions
│       ├── pages/
│       │   ├── dashboard/
│       │   ├── students/
│       │   ├── teachers/
│       │   ├── parents/
│       │   ├── classes/
│       │   ├── subjects/
│       │   ├── attendance/
│       │   ├── exams/
│       │   ├── fees/
│       │   ├── assignments/
│       │   ├── leaves/
│       │   ├── notifications/
│       │   └── reports/
│       └── components/             # School-specific components
│
├── shared/                         # Shared across both portals
│   ├── components/                 # Pure UI components (no business logic)
│   │   ├── ui/                     # Wrappers around MUI: Button, DataTable, Modal, etc.
│   │   ├── auth/
│   │   │   ├── PermissionGuard.tsx
│   │   │   └── AuthGuard.tsx
│   │   ├── layout/
│   │   │   ├── Sidebar.tsx
│   │   │   ├── TopBar.tsx
│   │   │   └── PageLayout.tsx
│   │   └── feedback/
│   │       ├── ErrorBoundary.tsx
│   │       ├── FullScreenLoader.tsx
│   │       └── EmptyState.tsx
│   │
│   ├── hooks/                      # Shared custom hooks
│   │   ├── usePermissions.ts
│   │   ├── useTenantContext.ts
│   │   ├── useDebounce.ts
│   │   └── usePagination.ts
│   │
│   ├── api/                        # API layer (Section 8)
│   │   ├── axiosInstance.ts        # Configured Axios client
│   │   ├── authApi.ts
│   │   ├── studentApi.ts
│   │   ├── teacherApi.ts
│   │   ├── attendanceApi.ts
│   │   ├── examApi.ts
│   │   ├── feeApi.ts
│   │   ├── platformApi.ts
│   │   └── ...
│   │
│   ├── store/                      # Redux slices
│   │   ├── authSlice.ts            # User, permissions, tokens
│   │   ├── tenantSlice.ts          # Current school context
│   │   └── notificationsSlice.ts   # In-app notification badge count
│   │
│   ├── types/                      # TypeScript interfaces/types
│   │   ├── auth.types.ts
│   │   ├── student.types.ts
│   │   ├── fee.types.ts
│   │   └── ...
│   │
│   └── lib/
│       ├── portal.ts               # Section 3.1
│       ├── permissions.ts          # Permission constant strings
│       └── utils.ts
│
└── assets/
```

### Decision Block: Pages vs. Components Boundary

- **Assumption:** A solo developer with AI assistance needs a clear rule for where to put new code, not flexible conventions.
- **Design Decision:** `pages/` = one file per route, contains data-fetching hooks + layout composition only, no raw MUI components. `components/` = reusable, data-agnostic presentational pieces. A page is never imported by another page; a component is never responsible for fetching its own data.
- **Alternatives Considered:** Feature-folder structure (e.g., `features/students/StudentsList.tsx`, `features/students/studentsApi.ts`) — more scalable for large teams, but for a solo developer the page/component split is simpler to navigate and easier to prompt AI assistants with ("add a column to the students list page" unambiguously targets `portals/school/pages/students/`).

---

## 5. State Management Strategy

### 5.1 Two-State-System Rule

| State Type | Tool | What lives here |
|---|---|---|
| **Server state** (data from the API) | React Query | Student lists, exam results, fees, attendance, notifications — everything fetched from the backend |
| **Global client state** (authentication, permissions, UI prefs) | Redux Toolkit | Logged-in user, permission array, current tenant info, notification badge count |
| **Local UI state** | `useState` / `useReducer` | Form state (via React Hook Form), open/close modals, local pagination |

**Rule:** Nothing fetched from the API lives in Redux. Redux holds only what React Query cannot — authentication tokens (which need to survive across React Query's cache invalidation on logout) and permissions (which are the static result of login, not a queryable resource in the same sense).

### 5.2 Redux Slices

#### authSlice

```typescript
interface AuthState {
  user: {
    id: string;
    email: string;
    role: string;
    tenantType: 'platform' | 'school';
    schoolId: string | null;
  } | null;
  permissions: string[];           // e.g. ['Student.View', 'Student.Create', ...]
  accessToken: string | null;      // stored in memory, never localStorage
  isAuthenticated: boolean;
}
```

`accessToken` lives **in memory (Redux)** — never in `localStorage` or `sessionStorage`. This prevents XSS token theft. The refresh token travels only in an `httpOnly` cookie, set by the backend on `/api/v1/auth/login` and read automatically by the browser on `/api/v1/auth/refresh` — the frontend never touches it directly.

#### tenantSlice

```typescript
interface TenantState {
  schoolId: string | null;
  schoolName: string | null;
  logoUrl: string | null;
  themeColor: string | null;
  subdomain: string | null;
}
```

Populated at login from the `GET /api/v1/auth/me` response; used to apply school-specific branding (BRD FR-SCH-02) by passing `themeColor` into the MUI `createTheme` call at runtime.

#### notificationsSlice

```typescript
interface NotificationsState {
  unreadCount: number;
}
```

Polled every 60 seconds via a background React Query interval; badge displayed in `TopBar`.

---

## 6. Routing Strategy

### 6.1 Platform Portal Routes

```typescript
// src/portals/platform/routes/platformRoutes.tsx
const platformRoutes: RouteObject[] = [
  {
    path: '/',
    element: <AuthGuard><PlatformShell /></AuthGuard>,
    children: [
      { index: true, element: <Navigate to="/dashboard" /> },
      {
        path: 'dashboard',
        element: (
          <PermissionGuard requires="Platform.ViewAnalytics">
            <PlatformDashboardPage />
          </PermissionGuard>
        )
      },
      {
        path: 'schools',
        children: [
          {
            index: true,
            element: <PermissionGuard requires="Platform.OnboardSchool"><SchoolListPage /></PermissionGuard>
          },
          {
            path: ':schoolId',
            element: <PermissionGuard requires="Platform.UpdateSchool"><SchoolDetailPage /></PermissionGuard>
          }
        ]
      },
      {
        path: 'subscriptions',
        element: <PermissionGuard requires="Platform.ManageSubscriptions"><SubscriptionsPage /></PermissionGuard>
      },
      {
        path: 'admins',
        element: <PermissionGuard requires="Platform.ManageAdmins"><AdminsPage /></PermissionGuard>
      },
      {
        path: 'audit',
        element: <PermissionGuard requires="Audit.ViewAnySchool"><PlatformAuditPage /></PermissionGuard>
      },
    ]
  },
  { path: '/login', element: <LoginPage /> },
  { path: '/unauthorized', element: <UnauthorizedPage /> },
  { path: '*', element: <NotFoundPage /> },
];
```

### 6.2 School Portal Routes

```typescript
// src/portals/school/routes/schoolRoutes.tsx
const schoolRoutes: RouteObject[] = [
  {
    path: '/',
    element: <AuthGuard><SchoolShell /></AuthGuard>,
    children: [
      { index: true, element: <Navigate to="/dashboard" /> },
      { path: 'dashboard', element: <DashboardPage /> },
      {
        path: 'students',
        children: [
          { index: true, element: <PermissionGuard requires="Student.View"><StudentListPage /></PermissionGuard> },
          { path: 'new', element: <PermissionGuard requires="Student.Create"><StudentCreatePage /></PermissionGuard> },
          { path: ':studentId', element: <PermissionGuard requires="Student.View"><StudentDetailPage /></PermissionGuard> },
          { path: ':studentId/edit', element: <PermissionGuard requires="Student.Update"><StudentEditPage /></PermissionGuard> },
        ]
      },
      {
        path: 'attendance',
        children: [
          { index: true, element: <PermissionGuard requires={['Attendance.Mark','Attendance.ViewClass']} requiresAny><AttendancePage /></PermissionGuard> },
        ]
      },
      {
        path: 'exams',
        children: [
          { index: true, element: <PermissionGuard requires="Exam.View"><ExamListPage /></PermissionGuard> },
          { path: ':examId/marks', element: <PermissionGuard requires="Exam.EnterMarks"><MarkEntryPage /></PermissionGuard> },
          { path: ':examId/results', element: <PermissionGuard requires={['Exam.ViewResults','Exam.ViewOwnResults','Exam.ViewLinkedResults']} requiresAny><ExamResultsPage /></PermissionGuard> },
        ]
      },
      {
        path: 'fees',
        children: [
          { index: true, element: <PermissionGuard requires={['Fee.ViewInstallments','Fee.ViewLinkedFees']} requiresAny><FeesPage /></PermissionGuard> },
          { path: 'payments/new', element: <PermissionGuard requires="Fee.RecordPayment"><RecordPaymentPage /></PermissionGuard> },
          { path: 'reports', element: <PermissionGuard requires="Fee.ViewReports"><FeeReportsPage /></PermissionGuard> },
        ]
      },
      // ... assignments, leaves, notifications, reports, audit, settings
    ]
  },
  { path: '/login', element: <LoginPage /> },
  { path: '/activate', element: <AccountActivationPage /> },
  { path: '/forgot-password', element: <ForgotPasswordPage /> },
  { path: '/reset-password', element: <ResetPasswordPage /> },
  { path: '/unauthorized', element: <UnauthorizedPage /> },
  { path: '*', element: <NotFoundPage /> },
];
```

### 6.3 AuthGuard

```typescript
// src/shared/components/auth/AuthGuard.tsx
export function AuthGuard({ children }: { children: ReactNode }) {
  const { isAuthenticated } = useSelector((s: RootState) => s.auth);
  const location = useLocation();

  if (!isAuthenticated) {
    return <Navigate to="/login" state={{ from: location }} replace />;
  }
  return <>{children}</>;
}
```

### 6.4 PermissionGuard

```typescript
// src/shared/components/auth/PermissionGuard.tsx
interface PermissionGuardProps {
  requires: string | string[];
  requiresAny?: boolean;           // true = OR logic; false (default) = AND logic
  fallback?: ReactNode;
  children: ReactNode;
}

export function PermissionGuard({ requires, requiresAny = false, fallback, children }: PermissionGuardProps) {
  const { hasPermission, hasAnyPermission } = usePermissions();
  const permitted = requiresAny
    ? hasAnyPermission(Array.isArray(requires) ? requires : [requires])
    : hasPermission(Array.isArray(requires) ? requires[0] : requires);

  if (!permitted) {
    return fallback ? <>{fallback}</> : <Navigate to="/unauthorized" replace />;
  }
  return <>{children}</>;
}
```

---

## 7. Permission-Driven Navigation

The sidebar navigation is built dynamically from a **nav config array** filtered at render time by the user's permission set — not by role name.

```typescript
// src/shared/lib/permissions.ts — canonical permission strings, never hardcoded in components
export const Permissions = {
  Student: { View: 'Student.View', Create: 'Student.Create', Update: 'Student.Update' },
  Fee: { RecordPayment: 'Fee.RecordPayment', ViewReports: 'Fee.ViewReports' },
  Exam: { View: 'Exam.View', EnterMarks: 'Exam.EnterMarks' },
  Audit: { ViewSchool: 'Audit.ViewSchool' },
  // ... etc
} as const;

// src/portals/school/routes/schoolNavConfig.ts
export const schoolNavItems: NavItem[] = [
  { label: 'Dashboard', icon: DashboardIcon, path: '/dashboard', permission: null },  // always shown
  { label: 'Students',  icon: PeopleIcon,    path: '/students',  permission: Permissions.Student.View },
  { label: 'Attendance',icon: CheckIcon,     path: '/attendance',permission: 'Attendance.Mark' },
  { label: 'Exams',     icon: QuizIcon,      path: '/exams',     permission: 'Exam.View' },
  { label: 'Fees',      icon: PaymentIcon,   path: '/fees',      permission: 'Fee.ViewInstallments' },
  { label: 'Assignments',icon: AssignmentIcon,path: '/assignments',permission:'Assignment.ViewClass'},
  { label: 'Leave',     icon: EventIcon,     path: '/leaves',    permission: 'Leave.View' },
  { label: 'Reports',   icon: BarChartIcon,  path: '/reports',   permission: 'Report.ViewStudentList'},
  { label: 'Audit Log', icon: HistoryIcon,   path: '/audit',     permission: 'Audit.ViewSchool' },
];

// In Sidebar.tsx:
const visibleNavItems = schoolNavItems.filter(
  item => item.permission === null || hasPermission(item.permission)
);
```

A Teacher sees: Dashboard, Attendance, Exams, Assignments. An Accountant sees: Dashboard, Students, Fees, Reports. A Parent sees: Dashboard, Fees (linked only). Navigation is never controlled by `if (role === 'Teacher')` — only by `hasPermission(...)`.

---

## 8. API Layer Design

### 8.1 Axios Instance

```typescript
// src/shared/api/axiosInstance.ts
import axios from 'axios';
import { store } from '../app/store';
import { logout, setAccessToken } from '../store/authSlice';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL,
  withCredentials: true,           // sends httpOnly refresh token cookie automatically
  headers: { 'Content-Type': 'application/json' },
});

// Request interceptor: inject access token from Redux memory
api.interceptors.request.use(config => {
  const token = store.getState().auth.accessToken;
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

// Response interceptor: silent token refresh on 401
let isRefreshing = false;
let failedQueue: Array<{ resolve: Function; reject: Function }> = [];

api.interceptors.response.use(
  response => response,
  async error => {
    const originalRequest = error.config;

    if (error.response?.status === 401 && !originalRequest._retry) {
      if (isRefreshing) {
        return new Promise((resolve, reject) => {
          failedQueue.push({ resolve, reject });
        }).then(token => {
          originalRequest.headers.Authorization = `Bearer ${token}`;
          return api(originalRequest);
        });
      }

      originalRequest._retry = true;
      isRefreshing = true;

      try {
        const { data } = await api.post('/api/v1/auth/refresh');   // cookie sent automatically
        store.dispatch(setAccessToken(data.accessToken));
        failedQueue.forEach(({ resolve }) => resolve(data.accessToken));
        failedQueue = [];
        originalRequest.headers.Authorization = `Bearer ${data.accessToken}`;
        return api(originalRequest);
      } catch {
        failedQueue.forEach(({ reject }) => reject(error));
        failedQueue = [];
        store.dispatch(logout());
        window.location.href = '/login';
        return Promise.reject(error);
      } finally {
        isRefreshing = false;
      }
    }

    return Promise.reject(error);
  }
);

export default api;
```

The refresh-queue pattern (lines above) handles the race condition where multiple requests fire simultaneously with an expired token — only one refresh call is made; the rest queue and replay with the new token. This is a production correctness requirement, not an optimization.

### 8.2 API Module Pattern

```typescript
// src/shared/api/studentApi.ts
import api from './axiosInstance';
import { Student, CreateStudentRequest, StudentListResponse, PaginationParams } from '../types/student.types';

export const studentApi = {
  list: (params: PaginationParams & { sectionId?: string }) =>
    api.get<StudentListResponse>('/api/v1/students', { params }).then(r => r.data),

  getById: (id: string) =>
    api.get<Student>(`/api/v1/students/${id}`).then(r => r.data),

  create: (data: CreateStudentRequest) =>
    api.post<{ id: string }>('/api/v1/students', data).then(r => r.data),

  update: (id: string, data: Partial<CreateStudentRequest>) =>
    api.put<void>(`/api/v1/students/${id}`, data),

  deactivate: (id: string) =>
    api.delete<void>(`/api/v1/students/${id}`),

  promote: (data: { studentIds: string[]; newSectionId: string; newAcademicYearId: string }) =>
    api.post<void>('/api/v1/students/promote', data),
};
```

### 8.3 React Query Integration

```typescript
// src/portals/school/pages/students/hooks/useStudents.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { studentApi } from '../../../../shared/api/studentApi';

export const studentKeys = {
  all: ['students'] as const,
  list: (filters: object) => [...studentKeys.all, 'list', filters] as const,
  detail: (id: string) => [...studentKeys.all, 'detail', id] as const,
};

export function useStudentList(filters: object) {
  return useQuery({
    queryKey: studentKeys.list(filters),
    queryFn: () => studentApi.list(filters),
    staleTime: 30_000,             // 30s — student list doesn't change second-to-second
  });
}

export function useCreateStudent() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: studentApi.create,
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: studentKeys.all });
    },
  });
}
```

All React Query keys are centralized per-resource (the `studentKeys` factory above) so that `invalidateQueries` calls after mutations are type-safe and don't require magic string coordination across files.

### 8.4 Standardized Error Handling

```typescript
// src/shared/api/apiError.ts
export interface ApiError {
  type: 'Validation' | 'NotFound' | 'Conflict' | 'Forbidden' | 'Unauthorized' | 'Server';
  message: string;
  errors?: Record<string, string[]>;  // for validation errors
}

// In components, Axios errors are unwrapped at the mutation onError callback:
const createStudent = useCreateStudent();

createStudent.mutate(formData, {
  onSuccess: () => { navigate('/students'); },
  onError: (err: AxiosError<ApiError>) => {
    if (err.response?.data.type === 'Validation') {
      setServerErrors(err.response.data.errors ?? {});  // set per-field errors in RHF
    } else {
      showSnackbar(err.response?.data.message ?? 'Something went wrong', 'error');
    }
  }
});
```

---

## 9. Component Architecture

### 9.1 Component Categories

| Category | Location | Rules |
|---|---|---|
| **Page** | `portals/*/pages/` | One per route. Owns layout, React Query hooks, top-level error/loading states. No raw MUI. |
| **Feature Component** | `portals/*/components/` | Composed of shared UI components. Receives data as props, emits events via callbacks. |
| **Shared UI** | `shared/components/ui/` | Pure presentational. Zero business logic. Thin wrappers around MUI that apply the system design tokens. |
| **Guard** | `shared/components/auth/` | `AuthGuard`, `PermissionGuard`. Logic only, no visual output (except redirect). |
| **Layout** | `shared/components/layout/` | `PageLayout`, `Sidebar`, `TopBar`. |

### 9.2 DataTable Component

A core reusable component because every module (Students, Fees, Attendance, Audit Logs) has a server-paginated list view:

```typescript
// src/shared/components/ui/DataTable.tsx
interface DataTableProps<T> {
  columns: ColumnDef<T>[];         // TanStack Table column definitions
  data: T[];
  isLoading: boolean;
  totalCount: number;
  page: number;
  pageSize: number;
  onPageChange: (page: number) => void;
  onRowClick?: (row: T) => void;
  actions?: (row: T) => ReactNode; // per-row action buttons (delete, edit, view)
  emptyState?: ReactNode;
}
```

Used as: `<DataTable columns={studentColumns} data={students.data} isLoading={students.isLoading} ... />`

Pagination is server-side: `page`/`pageSize` are passed to the API as query params; `totalCount` drives the MUI `Pagination` component.

### 9.3 Form Architecture (React Hook Form + Zod)

```typescript
// Every form in the system follows this pattern:
const schema = z.object({
  firstName: z.string().min(1, 'Required').max(100),
  admissionNumber: z.string().min(1, 'Required'),
  sectionId: z.string().uuid('Select a section'),
  // ...
});

type FormValues = z.infer<typeof schema>;

function StudentCreateForm({ onSuccess }: { onSuccess: () => void }) {
  const { control, handleSubmit, setError } = useForm<FormValues>({
    resolver: zodResolver(schema),
  });
  const createStudent = useCreateStudent();

  const onSubmit = handleSubmit(data => {
    createStudent.mutate(data, {
      onSuccess,
      onError: err => mapApiErrorsToForm(err, setError),  // maps server validation to field errors
    });
  });

  return (
    <form onSubmit={onSubmit}>
      <Controller name="firstName" control={control}
        render={({ field, fieldState }) => (
          <TextField {...field} label="First Name" error={!!fieldState.error}
            helperText={fieldState.error?.message} />
        )} />
      {/* ... */}
    </form>
  );
}
```

Zod schema is the **single validation definition** — it covers both client-side validation (before the API call) and type inference for the form values. This eliminates the class of bugs where frontend validation allows a value the backend rejects, by making the schema directly reusable as TypeScript types.

### 9.4 School Branding Application

```typescript
// src/portals/school/SchoolApp.tsx
import { createTheme, ThemeProvider } from '@mui/material';
import { useSelector } from 'react-redux';

export default function SchoolApp() {
  const { themeColor } = useSelector((s: RootState) => s.tenant);

  const theme = createTheme({
    palette: {
      primary: { main: themeColor ?? '#1976d2' },  // fallback to MUI default if no branding
    },
  });

  return (
    <ThemeProvider theme={theme}>
      {/* school routes */}
    </ThemeProvider>
  );
}
```

This satisfies BRD FR-SCH-02 (school branding reflects in Portal UI) without a page reload — the theme is derived from Redux state populated at login.

---

## 10. Key Hooks

### usePermissions

```typescript
// src/shared/hooks/usePermissions.ts
export function usePermissions() {
  const { permissions } = useSelector((s: RootState) => s.auth);

  return {
    hasPermission: (code: string) => permissions.includes(code),
    hasAnyPermission: (codes: string[]) => codes.some(c => permissions.includes(c)),
    hasAllPermissions: (codes: string[]) => codes.every(c => permissions.includes(c)),
  };
}
```

### useTenantContext

```typescript
// src/shared/hooks/useTenantContext.ts
export function useTenantContext() {
  return useSelector((s: RootState) => s.tenant);
}
```

---

## 11. Concurrency Conflict UI Pattern

As established in LLD Section 7.1, the backend returns a `Conflict` error when RowVersion mismatches on marks/attendance corrections. The frontend standard response:

```typescript
onError: (err: AxiosError<ApiError>) => {
  if (err.response?.data.type === 'Conflict') {
    showSnackbar(
      'This record was modified by someone else while you were editing. Please reload and try again.',
      'warning'
    );
    queryClient.invalidateQueries({ queryKey: markKeys.detail(markId) });  // force fresh fetch
  }
}
```

This is defined once here and followed consistently across every mutation that edits attendance/marks/grades — no per-feature variation.

---

## 12. Risks

| Risk | Mitigation |
|---|---|
| Permission strings in components drift from the canonical list in `permissions.ts` and `05-RBAC-Permissions.md` | All permission strings are imported from `src/shared/lib/permissions.ts` (the `Permissions` const object in Section 7); TypeScript's `as const` ensures any stale string reference is a compile error |
| React Query cache returns stale data after a school deactivation (where the platform admin has just removed access) | On the next API call with a revoked session, the backend returns 401; the Axios interceptor tries one refresh, which also fails (refresh token is invalidated per HLD Section 7.1 logout flow), then dispatches `logout()` and redirects to `/login` |
| Two portal shells rendering simultaneously on a misconfigured hostname | `resolvePortal()` returns exactly one value; the conditional in `App.tsx` renders exactly one portal — there is no "both portals" branch |

---

## 13. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial Frontend Architecture Document |

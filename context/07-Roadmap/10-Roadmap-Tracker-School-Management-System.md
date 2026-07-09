# Project Roadmap & Tracker
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Governance Baseline Frozen (Active Business Development)
**Version:** 1.1.0-governance-foundation
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 03-LLD, 04-Database-Design, 05-RBAC, 06-Frontend, 07-API, 08-Audit, 09-DevOps
**Referenced By:** None

---

## 1. Roadmap Overview

```mermaid
gantt
    title SMS SaaS Platform — MVP Delivery Timeline
    dateFormat  YYYY-MM-DD
    axisFormat  Week %W

    section Phase 0
    Planning & Setup          :p0, 2026-06-22, 1w

    section Phase 1
    Foundation                :p1, after p0, 4w

    section Phase 2
    Platform Portal           :p2, after p1, 4w

    section Phase 3
    School Foundation         :p3, after p2, 3w

    section Phase 4
    User Management           :p4, after p3, 3w

    section Phase 5
    Academic Operations       :p5, after p4, 6w

    section Phase 6
    Financial Operations      :p6, after p5, 4w

    section Phase 7
    Communication             :p7, after p6, 2w

    section Phase 8
    Reporting                 :p8, after p7, 3w

    section Phase 9
    Hardening & Release       :p9, after p8, 3w
```

**Total estimated duration:** ~33 weeks (~8 months) at 20–25 hrs/week.
**Total estimated hours:** 680–720 hours.

---

## 2. Development Phases

### Phase 0 — Planning

**Duration:** 1 week | **Estimated Hours:** 20h

#### Objectives
- Establish the development environment, toolchain, and project scaffolding.
- Confirm all 10 architecture documents are reviewed and self-approved before writing a single line of production code.
- Set up CI/CD pipeline (even if it only builds an empty project on day 1).

#### Deliverables
- GitHub repository created, branch strategy configured (`main`, `staging`, `develop`)
- Local dev environment: Docker Compose with SQL Server + ASP.NET Core API + Vite dev server
- Azure resources provisioned (App Service, Static Web Apps, Azure SQL, App Configuration) via `azure-setup.sh`
- GitHub Actions CI workflow running (build + placeholder test step)
- Project tracker (this document's Section 5 table) imported into a tracking tool of choice
- All 10 architecture documents reviewed and signed off (Section 11 checklist)
- EF Core solution structure scaffolded: `SMS.API`, `SMS.Application`, `SMS.Domain`, `SMS.Infrastructure`, `SMS.Tests`
- Vite + React + TypeScript + MUI project scaffolded under `sms-frontend/`

#### Dependencies
- None (first phase)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| GitHub repo + branch strategy | 1 |
| Docker Compose local dev setup | 3 |
| Azure resource provisioning | 3 |
| GitHub Actions CI skeleton | 2 |
| ASP.NET Core solution scaffold (Clean Architecture) | 4 |
| React/Vite/TypeScript/MUI scaffold | 4 |
| Architecture doc self-review + sign-off | 3 |
| **Total** | **20** |

#### Risks
- Azure free-tier quota limits already consumed on the account → use a fresh Azure subscription or apply for startup credits.

#### Exit Criteria
- `dotnet build` passes on the scaffolded solution
- `vite build` passes on the scaffolded frontend
- GitHub Actions CI shows green on the `develop` branch
- `azure-setup.sh` runs without errors

---

### Phase 1 — Foundation

**Duration:** 4 weeks | **Estimated Hours:** 90h

#### Objectives
- Implement the non-negotiable infrastructure that every feature in Phases 2–9 depends on: multi-tenant middleware, JWT auth, permission pipeline, audit logging framework, EF Core setup with global filters, and the base entity model.

#### Deliverables
- **Database:** Full EF Core migration with all tables from 04-Database-Design; seed data for 9 system roles and all permissions
- **Middleware:** `TenantResolutionMiddleware`, `TenantAuthorizationBehavior`, `PermissionAuthorizationBehavior`, `ValidationBehavior`, `DomainEventDispatchBehavior`
- **Auth:** `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`, `GET /auth/me` — JWT + refresh token + MFA framework (TOTP library integrated)
- **Audit:** `AuditLoggingHandler` subscribed to `IDomainEvent`; `AuditLogs` table write-only
- **Result pattern + error middleware:** `GlobalExceptionHandlerMiddleware`, `Result<T>`, `ApiError`
- **Architecture tests:** All three tests from 09-Deployment-DevOps Section 3.1 running in CI
- **Cross-tenant isolation test harness:** Baseline test scaffolding (empty but wired)
- **Frontend:** Axios instance with token refresh queue; `authSlice`; `tenantSlice`; `PermissionGuard`; `AuthGuard`; portal resolution (`resolvePortal()`)

#### Dependencies
- Phase 0 complete (scaffolding)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| EF Core DbContext + all entity configs + global query filters | 10 |
| Full initial migration + seed data (roles, permissions, RolePermissions) | 6 |
| MediatR pipeline setup (all 5 behaviors) | 6 |
| JWT + Refresh Token service | 6 |
| Login / Logout / Refresh endpoints + handlers | 6 |
| MFA TOTP setup (library integration + endpoints) | 5 |
| Password reset flow (email token generation) | 4 |
| `GET /auth/me` with permissions list | 3 |
| `AuditLoggingHandler` + `ICurrentUserService` | 5 |
| `TenantResolutionMiddleware` + subdomain cache | 5 |
| Architecture tests + CI integration | 4 |
| Cross-tenant test harness scaffolding | 3 |
| Frontend: Axios instance + token refresh queue | 5 |
| Frontend: Redux store + authSlice + tenantSlice | 5 |
| Frontend: `AuthGuard` + `PermissionGuard` + portal resolution | 4 |
| Frontend: Login page (both portals) | 4 |
| Frontend: Forgot/Reset password pages | 4 |
| Buffer (debugging, integration issues) | 5 |
| **Total** | **90** |

#### Risks
- MFA TOTP library integration friction with ASP.NET Core identity pipeline.
- EF Core Global Query Filter interaction with nullable `SchoolId` (platform users) requires careful test coverage.

#### Exit Criteria
- Login returns JWT + sets httpOnly refresh cookie
- MFA challenge flow works end-to-end
- Cross-tenant isolation baseline test: School A token on School B subdomain → 403
- `AuditLogs` row inserted on every login attempt
- Architecture tests all green in CI

---

### Phase 2 — Platform Portal

**Duration:** 4 weeks | **Estimated Hours:** 85h

#### Objectives
- Build the complete vendor-facing Platform Portal: school onboarding, subscription lifecycle management, platform user management, and the platform audit log viewer.

#### Deliverables
**Backend:**
- School CRUD: `POST /platform/schools`, `GET /platform/schools`, `GET /platform/schools/{id}`, `PUT /platform/schools/{id}`
- School activation/deactivation: `POST /platform/schools/{id}/actions/activate`, `/deactivate`
- Subscription management: full CRUD + `TransitionSubscriptionCommand` with state machine enforcement
- Services management: `POST/DELETE /platform/schools/{id}/subscription/services`
- Platform user management: Admin + Support Executive CRUD
- Platform analytics: `GET /platform/analytics/overview`
- Platform audit log viewer: `GET /platform/audit-logs` + per-school scoped variant
- Super Admin max-count enforcement (max 2)
- `SubscriptionExpiryJob` background service

**Frontend (Platform Portal):**
- Platform shell: sidebar, topbar, branding
- Dashboard with analytics widgets
- School list + onboarding wizard
- School detail + subscription management panel
- Subscription state transition UI (with reason input)
- Platform user management (Admin + Support Executive)
- Platform audit log page with filters

#### Dependencies
- Phase 1 complete (auth, middleware, audit framework)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| School onboarding command + handler | 5 |
| School CRUD endpoints | 5 |
| School activate/deactivate + domain event | 3 |
| Subscription domain model + `TransitionTo()` state machine | 6 |
| Subscription management endpoints | 5 |
| Services management endpoints | 4 |
| Platform user CRUD (with Super Admin count enforcement) | 6 |
| Platform analytics query | 4 |
| Platform audit log query (all schools + per-school) | 4 |
| `SubscriptionExpiryJob` hosted service | 5 |
| Cross-tenant tests for all new Platform Portal endpoints | 4 |
| Frontend: Platform shell + navigation | 5 |
| Frontend: School list + onboarding wizard | 6 |
| Frontend: Subscription management panel + state machine UI | 5 |
| Frontend: Platform user management page | 4 |
| Frontend: Platform analytics dashboard | 4 |
| Frontend: Platform audit log page | 5 |
| Buffer | 5 |
| **Total** | **85** |

#### Risks
- Subscription state machine edge cases (e.g., re-activating a suspended school) need careful handler testing.
- Platform analytics query may be slow on shared DB if not properly indexed — verify `IX_Subscriptions_Status_Expiry` is hit.

#### Exit Criteria
- Vendor Admin can onboard a school and the subdomain resolves correctly
- Subscription state transitions enforce the lifecycle diagram from BRD Section 6.2
- Deactivating a school immediately returns 401 for any school user login attempt
- Platform audit log shows entries for all Platform actions
- Super Admin count enforced (third creation attempt rejected)

---

### Phase 3 — School Foundation

**Duration:** 3 weeks | **Estimated Hours:** 65h

#### Objectives
- Build the School Portal shell and the academic structure backbone: school profile, branding, academic years, classrooms, sections, and subjects. No people or operations yet — just the structural master data every subsequent phase depends on.

#### Deliverables
**Backend:**
- School profile + branding: `GET/PUT /school/profile`, `PUT /school/branding`
- Academic years: full CRUD + `SetActiveAcademicYear`
- Classrooms + sections: full CRUD
- Subjects: full CRUD
- Class-subject assignments: `POST/DELETE /classrooms/{id}/subjects`

**Frontend (School Portal):**
- School portal shell: sidebar (permission-driven nav), topbar with school branding
- School profile + branding settings page
- Academic year management page
- Classroom + section management pages
- Subject management page
- School-specific theme applied from `tenantSlice.themeColor`

#### Dependencies
- Phase 1 complete
- Phase 2 complete (school must exist before school portal can be used)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| School profile/branding endpoints + handlers | 5 |
| Academic year CRUD + SetActive command | 6 |
| Classroom + Section CRUD | 6 |
| Subject CRUD + class-subject assignment | 5 |
| Cross-tenant tests for all school structure endpoints | 4 |
| Frontend: School portal shell + permission-driven nav | 7 |
| Frontend: School branding settings (logo upload + color picker) | 4 |
| Frontend: Academic year management page | 5 |
| Frontend: Classroom + section management pages | 6 |
| Frontend: Subject management page | 4 |
| Frontend: Dynamic MUI theme from tenantSlice | 3 |
| Buffer | 5 |
| **Total** | **65** |

#### Risks
- Logo file upload needs Azure Blob Storage — must not use ephemeral App Service disk.
- Class deletion with active students must return a meaningful error (DB Design Section 8).

#### Exit Criteria
- School Admin can complete the full academic structure setup for a school year
- School branding (logo + color) renders correctly in the portal after update
- Active academic year is enforced (only one active year per school at a time)
- Setting a new active year does not delete historical data

---

### Phase 4 — User Management

**Duration:** 3 weeks | **Estimated Hours:** 70h

#### Objectives
- Implement the full people layer: Students, Parents (with invitation flow), Teachers (with subject assignment), and generic school user management (Accountant, Receptionist). This phase makes the school portal usable by real school staff.

#### Deliverables
**Backend:**
- Student CRUD + deactivate + bulk promote + document upload
- Parent create + invite (email activation flow) + student link
- Teacher CRUD + subject assignment endpoints
- Generic school user CRUD (Accountant, Receptionist)
- Role assignment endpoint
- `ParentStudents` scoping (parent can only see their linked students)
- Teacher subject-scope enforcement (FR-TCH-03)

**Frontend:**
- Student list + search + filter + pagination (`DataTable`)
- Student registration form (with Zod schema validation)
- Student detail + edit page
- Student document management
- Bulk promote wizard
- Parent management + invite flow
- Teacher management + subject assignment UI
- School user management + role assignment

#### Dependencies
- Phase 3 complete (classrooms, sections, subjects must exist)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| Student CRUD commands/queries + handlers | 8 |
| Student document upload (Blob Storage integration) | 4 |
| Bulk promote command | 4 |
| Parent create + invite + activation token + email | 6 |
| Parent-student link + scoping enforcement | 4 |
| Teacher CRUD + subject assignment | 6 |
| Generic school user CRUD + role assignment | 5 |
| Teacher scope enforcement tests (FR-TCH-03) | 3 |
| Parent data isolation tests | 3 |
| Frontend: Student list + DataTable + search | 6 |
| Frontend: Student registration form | 5 |
| Frontend: Student detail/edit + documents | 5 |
| Frontend: Bulk promote wizard | 4 |
| Frontend: Parent management + invite UI | 5 |
| Frontend: Teacher management + subject assignment | 4 |
| Frontend: School user management + role assignment | 3 |
| Buffer | 5 |
| **Total** | **80** |

#### Risks
- Parent invitation email activation link must expire (time-limited token) — ensure token TTL and invalidation on use.
- Bulk promotion is the riskiest command in Phase 4 — must be transactional (all students promoted or none).

#### Exit Criteria
- School Admin can register a student, link a parent, send invitation, and parent activates via email
- Teacher can only view their assigned students' data (verified by integration test)
- Parent sees only their linked students (verified by integration test)
- Bulk promotion moves all selected students and leaves prior-year records intact (Status = Promoted)

---

### Phase 5 — Academic Operations

**Duration:** 6 weeks | **Estimated Hours:** 130h

#### Objectives
- The largest and most complex phase: Attendance (mark + correct), Examination (create, enter marks, revise, generate report cards), and Assignment management. Leave management included here as a simpler module.

#### Deliverables
**Backend:**
- Attendance: bulk mark, correct with reason, summary query, own/linked view
- Exams: create + subjects, marks entry (bulk), revision with reason, results query
- Report card: generation (individual + bulk via background job), PDF storage, view
- `GradingService` domain service (computes percentage, grade)
- Report card PDF rendering (use QuestPDF or a lightweight template library)
- Assignments: create, update, student view, submission tracking
- Leave: submit, approve, reject

**Frontend:**
- Attendance marking page (class register grid — section + date picker → bulk mark)
- Attendance correction modal with reason field
- Attendance summary view (per student percentage)
- Exam creation + subject configuration
- Mark entry grid (spreadsheet-style for efficiency)
- Mark revision modal with reason field
- Results view (class view + student view)
- Report card generation + PDF download
- Assignment creation + student view
- Assignment submission tracking
- Leave request + approval pages

#### Dependencies
- Phase 4 complete (students, teachers, classes must exist)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| Attendance bulk mark command + handler | 6 |
| Attendance correction (RowVersion + domain method) | 4 |
| Attendance summary query (percentage computation) | 4 |
| Attendance views (own + linked parent) | 3 |
| Exam + ExamSubject CRUD | 6 |
| Bulk marks entry command | 6 |
| Marks revision command (with reason, RowVersion) | 4 |
| Results query + report card generation command | 6 |
| GradingService domain service | 4 |
| Report card PDF rendering (QuestPDF integration) | 8 |
| Report card background job (bulk class generation) | 5 |
| Assignment CRUD + submission tracking | 6 |
| Leave request + approve/reject | 5 |
| Concurrency conflict tests (marks + attendance) | 4 |
| Cross-tenant isolation tests for all new endpoints | 4 |
| Frontend: Attendance class register grid | 8 |
| Frontend: Attendance correction modal | 3 |
| Frontend: Attendance summary + parent/student views | 4 |
| Frontend: Exam management + subject config | 5 |
| Frontend: Mark entry grid (spreadsheet UX) | 8 |
| Frontend: Mark revision modal | 3 |
| Frontend: Results pages (class + student + parent + student-self) | 6 |
| Frontend: Report card generation + PDF viewer/download | 5 |
| Frontend: Assignments + submission tracking | 5 |
| Frontend: Leave request + approval UI | 4 |
| Buffer | 8 |
| **Total** | **134** |

#### Risks
- PDF report card generation is the highest-unknown-effort item — QuestPDF (or chosen library) may require significant template work to produce a professional layout.
- Attendance bulk-mark UI (class register grid) is the most complex frontend component — 40+ students × status selection in one form.
- Mark entry grid requires a spreadsheet-style UX for teacher efficiency; off-the-shelf `DataTable` may not suffice.

#### Exit Criteria
- Teacher can mark full class attendance, submit, and correct with a reason
- Original attendance status is visible in audit log (OldValue captured)
- Teacher can enter marks for all students in an exam subject in a single form submission
- Mark revision persists old marks in audit log
- Report card PDF generates with correct percentage and grade
- Parent can see attendance % and results for linked student only

---

### Phase 6 — Financial Operations

**Duration:** 4 weeks | **Estimated Hours:** 85h

#### Objectives
- Complete fee management: fee structure definition, installment generation, payment recording (cash/UPI), receipt PDF generation, and financial reporting.

#### Deliverables
**Backend:**
- Fee structure CRUD + items
- Installment generation (bulk, for all students in a class/year)
- Payment recording + `FeeInstallment.ApplyPayment()` domain method
- Receipt PDF generation (QuestPDF, same library as report cards)
- Receipt number sequencing (school-scoped, gapless)
- Financial report queries: collections by date range, defaulter list
- Parent fee view (linked students only)

**Frontend:**
- Fee structure definition page (component breakdown)
- Installment generation wizard
- Student fee overview (installments + payment history)
- Record payment modal (amount, mode, date)
- Receipt download
- Collections report (filterable by date range)
- Defaulter list with export
- Parent fee view (read-only)

#### Dependencies
- Phase 4 complete (students must exist to assign installments)
- Phase 3 complete (classrooms + academic years for fee structure)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| Fee structure CRUD + items | 5 |
| Installment generation command (bulk, per class) | 6 |
| Payment recording command + `ApplyPayment()` | 6 |
| Receipt generation + PDF + receipt number sequencing | 7 |
| Collections report query | 4 |
| Defaulter list query | 3 |
| Parent fee view (scoped) | 3 |
| Concurrency + overpayment guard tests | 3 |
| Frontend: Fee structure page | 6 |
| Frontend: Installment generation wizard | 5 |
| Frontend: Student fee overview + payment history | 6 |
| Frontend: Record payment modal | 5 |
| Frontend: Receipt download link | 2 |
| Frontend: Collections report | 6 |
| Frontend: Defaulter list + export button (format selector) | 5 |
| Frontend: Parent fee view | 4 |
| Buffer | 9 |
| **Total** | **85** |

#### Risks
- Receipt number must be gapless and school-scoped (audit requirement for financial records) — requires a careful sequence strategy (not GUID-based).
- Partial payment validation (`AmountPaid <= AmountDue`) must be enforced at both domain and DB constraint level.

#### Exit Criteria
- Accountant can define a fee structure, generate installments for a class, record partial + full payments
- Receipt PDF generates immediately on payment recording
- Receipt number is sequential and school-scoped (no gaps)
- Parent sees correct outstanding amount for linked students
- Collections report filters correctly by date range
- `CK_FeeInstallments_AmountPaid` DB constraint rejects any payment that would exceed `AmountDue`

---

### Phase 7 — Communication

**Duration:** 2 weeks | **Estimated Hours:** 40h

#### Objectives
- Wire up the notification system: in-app notifications (badge + list) and email notifications triggered by domain events (fee paid, leave approved, parent invited, report card generated). Abstraction verified — provider-swappable.

#### Deliverables
**Backend:**
- `NotificationDispatchHandler` subscribed to key domain events (Fee.PaymentRecorded, LeaveRequest.Approved, Parent.Invited, ReportCard.Generated)
- `EmailNotificationProvider` (SendGrid adapter)
- `InAppNotificationProvider` (writes to `Notifications` table)
- Notification read/unread endpoints: `GET /notifications`, `GET /notifications/unread-count`, mark-read
- Email templates (HTML): fee receipt, leave approval, parent invitation, report card ready

**Frontend:**
- Topbar unread badge (polled every 60s via React Query interval)
- Notifications dropdown (top 5 unread)
- Notifications page (full paginated list, mark-read)

#### Dependencies
- Phase 5 + 6 complete (events must exist to trigger notifications)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| `NotificationDispatchHandler` + event subscriptions | 5 |
| `EmailNotificationProvider` (SendGrid) | 4 |
| `InAppNotificationProvider` | 3 |
| Email HTML templates (4 templates) | 5 |
| Notification read/unread endpoints | 4 |
| Frontend: Topbar badge + polling | 3 |
| Frontend: Notifications dropdown | 3 |
| Frontend: Notifications page | 5 |
| Provider abstraction test (swap email provider in tests) | 3 |
| Buffer | 5 |
| **Total** | **40** |

#### Risks
- SendGrid 100 emails/day free-tier limit may be hit during testing if seeded with many users — use test API key with sandbox mode.

#### Exit Criteria
- Parent receives email when their account is invited
- Parent receives email when a fee payment is recorded for their linked student
- In-app notification badge updates within 60 seconds of event
- Swapping `EmailNotificationProvider` for a mock in tests requires zero application code changes

---

### Phase 8 — Reporting

**Duration:** 3 weeks | **Estimated Hours:** 60h

#### Objectives
- Build all export endpoints (PDF/Excel/CSV) for student list, attendance, exam, and financial reports. Implement the async export job pattern for large datasets.

#### Deliverables
**Backend:**
- Student list export (PDF/Excel/CSV)
- Attendance report export
- Exam performance export
- Financial report export (collections + defaulters)
- Async export job (DB-queue based for MVP, SQS-ready interface)
- `GET /jobs/{jobId}/status` polling endpoint
- Audit log export (for Super Admin — optional, low priority)

**Frontend:**
- Export buttons on all list pages (format picker: PDF / Excel / CSV)
- Async job progress indicator (polling UI for large exports)

#### Dependencies
- Phases 5 + 6 complete (data must exist to export)

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| Student list report query + PDF/Excel/CSV rendering | 7 |
| Attendance report query + export | 6 |
| Exam performance report + export | 6 |
| Financial reports + export (collections + defaulters) | 6 |
| Async export job infrastructure (DB queue + background processor) | 8 |
| `GET /jobs/{jobId}/status` endpoint | 3 |
| Frontend: Export button + format picker (reusable component) | 4 |
| Frontend: Async job progress indicator | 4 |
| Export permission + tenant isolation tests | 4 |
| Buffer | 7 |
| **Total** | **55** |

#### Risks
- Excel export for large datasets (all students, full year attendance) can be memory-intensive — use streaming export (ClosedXML or EPPlus with streaming API).
- PDF report rendering quality (page layout, school logo embedding) may require iteration.

#### Exit Criteria
- All four report types export correctly in all three formats
- Exports respect tenant isolation (School A's Accountant cannot trigger an export that returns School B data)
- Large export (>100 students) dispatches a background job and returns a `jobId`
- Client can poll `/jobs/{jobId}/status` until `status = completed` and then download

---

### Phase 9 — Hardening & Release

**Duration:** 3 weeks | **Estimated Hours:** 65h

#### Objectives
- Production hardening: security review, performance testing, full end-to-end test run, monitoring configuration, documentation finalization, and the first production deployment.

#### Deliverables
- Complete cross-tenant isolation test suite (all endpoints covered)
- Performance test: simulate 20 concurrent schools × 25 users, measure P95 response times
- Security review: OWASP Top 10 checklist, CSP headers, rate limiting verified
- Monitoring + alerts configured in Azure Application Insights (all items from 09-Deployment-DevOps Section 6.2)
- SQL login least-privilege confirmed (`DENY UPDATE/DELETE ON AuditLogs`)
- Azure Blob Storage confirmed as file storage (replacing ephemeral disk)
- All architecture documents updated for any decisions made during implementation
- First production deployment (slot swap pattern)
- Onboarding guide for first pilot school

#### Estimated Hours Breakdown
| Task | Hours |
|---|---|
| Complete cross-tenant isolation test suite | 10 |
| Performance testing + bottleneck fixes | 8 |
| OWASP Top 10 review + fixes | 6 |
| Azure Blob Storage migration (replace ephemeral disk) | 4 |
| SQL login least-privilege provisioning | 2 |
| Application Insights alerts + dashboards | 5 |
| Dockerfile finalization + ECR push test | 3 |
| Full E2E test run (manual walkthrough of all user flows) | 8 |
| Architecture doc updates (decisions made during implementation) | 4 |
| Production deployment (first slot swap) | 3 |
| Pilot school onboarding guide | 5 |
| Post-deploy monitoring (15 min watch) | 2 |
| Buffer | 5 |
| **Total** | **65** |

#### Risks
- Performance test reveals P95 > 2s on free-tier compute — upgrade to Azure B1 tier (~₹550/month) before pilot.
- Security review surfaces a CSP or header misconfiguration that requires frontend rebuild.

#### Exit Criteria (MVP Release Gates)
- Zero cross-tenant isolation test failures
- P95 response time < 2s on student list, attendance, fee summary pages
- OWASP Top 10 checklist complete with no Critical/High findings open
- Audit log write failure alert tested and confirmed working
- Health check `/health` returns 200 in production
- First pilot school successfully onboarded and can perform a full day's operations

---

## 3. Sprint Plan

**Velocity assumption:** 20–22 hours/sprint (1 week sprints). Each sprint maps to the phase it primarily falls in.

| Sprint | Phase | Sprint Goal | Key User Stories | Est. Hours |
|---|---|---|---|---|
| S01 | P0 | "Foundations are set" | Repo, CI, scaffolding, Azure provisioning, architecture sign-off | 20 |
| S02 | P1 | "I can log in" | EF Core + migrations + seed, `TenantResolutionMiddleware`, JWT login/logout | 22 |
| S03 | P1 | "Auth is bulletproof" | MFA flow, refresh token, password reset, `AuthGuard`, `PermissionGuard`, architecture tests | 22 |
| S04 | P1 | "Audit and pipeline are live" | `AuditLoggingHandler`, `DomainEventDispatchBehavior`, all MediatR behaviors, cross-tenant test harness | 22 |
| S05 | P2 | "Vendor can onboard a school" | School onboarding, subscription creation, school list page (Platform Portal) | 22 |
| S06 | P2 | "Subscriptions are managed" | Subscription state machine, service management, Platform user CRUD | 21 |
| S07 | P2 | "Platform Portal is complete" | Analytics dashboard, platform audit log, school activate/deactivate, `SubscriptionExpiryJob` | 22 |
| S08 | P2 | "Platform Portal is polished" | Frontend: school detail page, subscription panel, platform audit page, buffer | 20 |
| S09 | P3 | "School structure is ready" | School profile/branding, academic years, classrooms, sections | 22 |
| S10 | P3 | "School foundation is complete" | Subjects, class-subject assignments, school portal shell, nav, dynamic theme | 22 |
| S11 | P3/P4 | "Students can be registered" | Student CRUD backend, document upload, student list + form frontend | 21 |
| S12 | P4 | "Parents are invited" | Parent create + invite + activation flow, parent-student link, parent portal view | 22 |
| S13 | P4 | "Teachers are assigned" | Teacher CRUD + subject assignment, teacher scope enforcement, generic user management | 22 |
| S14 | P4 | "Promotion and user management complete" | Bulk promote, role assignment, all user management pages frontend | 21 |
| S15 | P5 | "Attendance can be marked" | Attendance bulk mark, attendance page (class register grid) | 22 |
| S16 | P5 | "Attendance corrections are audited" | Attendance correction (RowVersion), correction modal frontend, attendance summary, own/linked views | 21 |
| S17 | P5 | "Exams are created and marks entered" | Exam CRUD, exam subjects, marks bulk entry, mark entry grid frontend | 22 |
| S18 | P5 | "Marks revisions are tracked" | Marks revision + audit, results queries, results pages (all roles) | 22 |
| S19 | P5 | "Report cards are generated" | GradingService, report card generation, PDF rendering (QuestPDF) | 22 |
| S20 | P5 | "Academic ops complete" | Bulk report card job, assignments CRUD, leave requests, leave approval | 22 |
| S21 | P5 | "Academic ops frontend polished" | Report card download, assignment submission tracking, leave UI | 20 |
| S22 | P6 | "Fee structures are defined" | Fee structure CRUD, items, installment generation, fee structure page | 22 |
| S23 | P6 | "Fees can be collected" | Payment recording, ApplyPayment domain method, receipt PDF, receipt number | 22 |
| S24 | P6 | "Financial reporting works" | Collections report, defaulter list, parent fee view, export buttons | 21 |
| S25 | P6 | "Financial ops polished" | Financial page frontend polish, export formats, parent fee view UI | 20 |
| S26 | P7 | "Notifications are sent" | `NotificationDispatchHandler`, email templates, `EmailNotificationProvider` | 22 |
| S27 | P7 | "In-app notifications work" | `InAppNotificationProvider`, notification endpoints, notification UI (badge, page) | 20 |
| S28 | P8 | "Reports export correctly" | Student list + attendance + exam exports (PDF/Excel/CSV) | 22 |
| S29 | P8 | "Financial exports and async jobs work" | Financial exports, async export job, job polling endpoint + UI | 22 |
| S30 | P9 | "The system is secure" | Complete isolation tests, OWASP review, security headers, rate limiting | 22 |
| S31 | P9 | "The system is monitored" | Application Insights alerts, health checks, SQL least-privilege, Blob Storage migration | 20 |
| S32 | P9 | "We are live" | E2E test run, performance test, production deployment, pilot onboarding guide | 22 |

---

## 4. Milestone Tracker

| # | Milestone | Description | Target Week | Dependencies | Completion Criteria |
|---|---|---|---|---|---|
| M01 | Development Environment Ready | All devs (solo) can run the full stack locally; CI is green | Week 1 | Phase 0 | `dotnet build` + `vite build` + GitHub Actions green |
| M02 | Auth System Live | Login, MFA, refresh, logout, password reset all working end-to-end | Week 5 | Phase 1 | All auth integration tests pass; cross-tenant isolation baseline: 403 |
| M03 | Audit Logging Structural | Every domain event writes an immutable audit log entry automatically | Week 5 | Phase 1 | 100% of Phase 1 commands covered in AuditLogs; write-only SQL confirmed |
| M04 | Platform Portal Complete | Vendor team can onboard schools and manage subscriptions | Week 9 | Phase 2 | School onboarding E2E walkthrough complete; subscription state machine tested |
| M05 | School Foundation Ready | A school admin can configure their academic structure for a year | Week 12 | Phase 3 | Full academic year setup walkthrough (year → class → section → subject) |
| M06 | School Fully Staffed | Students, parents, teachers registered; invitation flow tested | Week 15 | Phase 4 | Parent invitation email received; parent sees linked student data only; teacher scope verified |
| M07 | Academic Operations Complete | Full academic cycle possible: attendance → marks → report card | Week 22 | Phase 5 | Report card PDF generated; marks revision audit trail verified |
| M08 | Financial Operations Complete | Fee collection cycle: structure → installment → payment → receipt | Week 26 | Phase 6 | Receipt PDF downloaded; defaulter list accurate; parent sees correct dues |
| M09 | Communication Live | Email + in-app notifications firing on all key events | Week 28 | Phase 7 | Parent receives fee receipt email within 60s of payment recording |
| M10 | Reporting Complete | All exports working in all formats; async job for large exports | Week 31 | Phase 8 | 200-student attendance export as Excel completes via async job |
| M11 | MVP Release | Production deployment; zero isolation test failures; first pilot onboarded | Week 33 | Phase 9 | All release gates from Phase 9 exit criteria met; pilot school operational |

---

## 5. Project Tracker (Excel-Compatible Table)

> **Instruction for Excel import:** Copy the table below and paste into Excel/Google Sheets. Each row is a trackable task. `Status` values: `Not Started`, `In Progress`, `Done`, `Blocked`.

| ID | Epic | Feature | Task | Priority | Phase | Status | Assignee | Est. Hrs | Actual Hrs | Start Date | End Date | Dependencies | Remarks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| T001 | Setup | DevOps | GitHub repo + branch strategy | P1 | P0 | Not Started | Solo Dev | 1 | | | | — | |
| T002 | Setup | DevOps | Docker Compose (API + SQL Server) | P1 | P0 | Not Started | Solo Dev | 3 | | | | T001 | |
| T003 | Setup | DevOps | Azure resource provisioning (azure-setup.sh) | P1 | P0 | Not Started | Solo Dev | 3 | | | | T001 | |
| T004 | Setup | DevOps | GitHub Actions CI skeleton | P1 | P0 | Not Started | Solo Dev | 2 | | | | T001 | |
| T005 | Setup | Backend | ASP.NET Core solution scaffold (Clean Architecture) | P1 | P0 | Not Started | Solo Dev | 4 | | | | T002 | |
| T006 | Setup | Frontend | React + Vite + TypeScript + MUI scaffold | P1 | P0 | Not Started | Solo Dev | 4 | | | | T002 | |
| T007 | Foundation | Database | EF Core DbContext + entity configs + global query filters | P1 | P1 | Not Started | Solo Dev | 10 | | | | T005 | |
| T008 | Foundation | Database | Full initial migration + seed (roles, permissions, RolePermissions) | P1 | P1 | Not Started | Solo Dev | 6 | | | | T007 | |
| T009 | Foundation | Backend | MediatR pipeline (5 behaviors) | P1 | P1 | Not Started | Solo Dev | 6 | | | | T005 | |
| T010 | Foundation | Auth | JWT + Refresh Token service | P1 | P1 | Not Started | Solo Dev | 6 | | | | T009 | |
| T011 | Foundation | Auth | Login / Logout / Refresh endpoints | P1 | P1 | Not Started | Solo Dev | 6 | | | | T010 | |
| T012 | Foundation | Auth | MFA TOTP setup + endpoints | P1 | P1 | Not Started | Solo Dev | 5 | | | | T011 | |
| T013 | Foundation | Auth | Password reset flow | P1 | P1 | Not Started | Solo Dev | 4 | | | | T011 | |
| T014 | Foundation | Auth | GET /auth/me with permissions list | P1 | P1 | Not Started | Solo Dev | 3 | | | | T011 | |
| T015 | Foundation | Audit | AuditLoggingHandler + ICurrentUserService | P1 | P1 | Not Started | Solo Dev | 5 | | | | T009 | |
| T016 | Foundation | Middleware | TenantResolutionMiddleware + subdomain cache | P1 | P1 | Not Started | Solo Dev | 5 | | | | T009 | |
| T017 | Foundation | Testing | Architecture tests (3 rules) + CI integration | P1 | P1 | Not Started | Solo Dev | 4 | | | | T004 | |
| T018 | Foundation | Testing | Cross-tenant isolation test harness scaffolding | P1 | P1 | Not Started | Solo Dev | 3 | | | | T016 | |
| T019 | Foundation | Frontend | Axios instance + token refresh queue | P1 | P1 | Not Started | Solo Dev | 5 | | | | T006 | |
| T020 | Foundation | Frontend | Redux store + authSlice + tenantSlice | P1 | P1 | Not Started | Solo Dev | 5 | | | | T019 | |
| T021 | Foundation | Frontend | AuthGuard + PermissionGuard + portal resolution | P1 | P1 | Not Started | Solo Dev | 4 | | | | T020 | |
| T022 | Foundation | Frontend | Login page (both portals) | P1 | P1 | Not Started | Solo Dev | 4 | | | | T021 | |
| T023 | Platform | School Mgmt | School onboarding command + handler | P1 | P2 | Not Started | Solo Dev | 5 | | | | T009 | |
| T024 | Platform | School Mgmt | School CRUD endpoints | P1 | P2 | Not Started | Solo Dev | 5 | | | | T023 | |
| T025 | Platform | School Mgmt | School activate/deactivate | P1 | P2 | Not Started | Solo Dev | 3 | | | | T024 | |
| T026 | Platform | Subscription | Subscription domain model + state machine | P1 | P2 | Not Started | Solo Dev | 6 | | | | T024 | |
| T027 | Platform | Subscription | Subscription management endpoints | P1 | P2 | Not Started | Solo Dev | 5 | | | | T026 | |
| T028 | Platform | Subscription | SubscriptionExpiryJob hosted service | P1 | P2 | Not Started | Solo Dev | 5 | | | | T026 | |
| T029 | Platform | User Mgmt | Platform user CRUD (Super Admin count enforcement) | P1 | P2 | Not Started | Solo Dev | 6 | | | | T011 | |
| T030 | Platform | Analytics | Platform analytics query | P2 | P2 | Not Started | Solo Dev | 4 | | | | T024 | |
| T031 | Platform | Audit | Platform audit log queries | P1 | P2 | Not Started | Solo Dev | 4 | | | | T015 | |
| T032 | Platform | Frontend | Platform shell + navigation | P1 | P2 | Not Started | Solo Dev | 5 | | | | T022 | |
| T033 | Platform | Frontend | School list + onboarding wizard | P1 | P2 | Not Started | Solo Dev | 6 | | | | T032 | |
| T034 | Platform | Frontend | Subscription management panel | P1 | P2 | Not Started | Solo Dev | 5 | | | | T033 | |
| T035 | Platform | Frontend | Platform analytics dashboard | P2 | P2 | Not Started | Solo Dev | 4 | | | | T032 | |
| T036 | Platform | Frontend | Platform audit log page | P1 | P2 | Not Started | Solo Dev | 5 | | | | T031 | |
| T037 | School Fdn | Structure | School profile/branding endpoints | P1 | P3 | Not Started | Solo Dev | 5 | | | | T024 | |
| T038 | School Fdn | Structure | Academic year CRUD + SetActive | P1 | P3 | Not Started | Solo Dev | 6 | | | | T037 | |
| T039 | School Fdn | Structure | Classroom + Section CRUD | P1 | P3 | Not Started | Solo Dev | 6 | | | | T038 | |
| T040 | School Fdn | Structure | Subject CRUD + class-subject assignment | P1 | P3 | Not Started | Solo Dev | 5 | | | | T039 | |
| T041 | School Fdn | Frontend | School portal shell + permission-driven nav | P1 | P3 | Not Started | Solo Dev | 7 | | | | T022 | |
| T042 | School Fdn | Frontend | School branding settings page | P2 | P3 | Not Started | Solo Dev | 4 | | | | T041 | |
| T043 | School Fdn | Frontend | Academic year management page | P1 | P3 | Not Started | Solo Dev | 5 | | | | T041 | |
| T044 | School Fdn | Frontend | Classroom + section management pages | P1 | P3 | Not Started | Solo Dev | 6 | | | | T041 | |
| T045 | School Fdn | Frontend | Subject management page | P1 | P3 | Not Started | Solo Dev | 4 | | | | T041 | |
| T046 | User Mgmt | Student | Student CRUD commands + handlers | P1 | P4 | Not Started | Solo Dev | 8 | | | | T039 | |
| T047 | User Mgmt | Student | Student document upload (Blob Storage) | P2 | P4 | Not Started | Solo Dev | 4 | | | | T046 | |
| T048 | User Mgmt | Student | Bulk promote command | P1 | P4 | Not Started | Solo Dev | 4 | | | | T046 | |
| T049 | User Mgmt | Parent | Parent create + invite + activation token | P1 | P4 | Not Started | Solo Dev | 6 | | | | T046 | |
| T050 | User Mgmt | Parent | Parent-student link + scoping enforcement | P1 | P4 | Not Started | Solo Dev | 4 | | | | T049 | |
| T051 | User Mgmt | Teacher | Teacher CRUD + subject assignment | P1 | P4 | Not Started | Solo Dev | 6 | | | | T040 | |
| T052 | User Mgmt | User | Generic school user CRUD + role assignment | P1 | P4 | Not Started | Solo Dev | 5 | | | | T011 | |
| T053 | User Mgmt | Frontend | Student list + DataTable + search + pagination | P1 | P4 | Not Started | Solo Dev | 6 | | | | T041 | |
| T054 | User Mgmt | Frontend | Student registration form + detail/edit | P1 | P4 | Not Started | Solo Dev | 5 | | | | T053 | |
| T055 | User Mgmt | Frontend | Parent management + invite UI | P1 | P4 | Not Started | Solo Dev | 5 | | | | T053 | |
| T056 | User Mgmt | Frontend | Teacher management + subject assignment UI | P1 | P4 | Not Started | Solo Dev | 4 | | | | T053 | |
| T057 | User Mgmt | Frontend | Bulk promote wizard | P1 | P4 | Not Started | Solo Dev | 4 | | | | T053 | |
| T058 | Academics | Attendance | Attendance bulk mark command | P1 | P5 | Not Started | Solo Dev | 6 | | | | T046 | |
| T059 | Academics | Attendance | Attendance correction (RowVersion) | P1 | P5 | Not Started | Solo Dev | 4 | | | | T058 | |
| T060 | Academics | Attendance | Attendance summary + own/linked views | P1 | P5 | Not Started | Solo Dev | 5 | | | | T058 | |
| T061 | Academics | Exams | Exam + ExamSubject CRUD | P1 | P5 | Not Started | Solo Dev | 6 | | | | T040 | |
| T062 | Academics | Exams | Bulk marks entry command | P1 | P5 | Not Started | Solo Dev | 6 | | | | T061 | |
| T063 | Academics | Exams | Marks revision command | P1 | P5 | Not Started | Solo Dev | 4 | | | | T062 | |
| T064 | Academics | Exams | Results queries + all role views | P1 | P5 | Not Started | Solo Dev | 6 | | | | T062 | |
| T065 | Academics | Reports | GradingService domain service | P1 | P5 | Not Started | Solo Dev | 4 | | | | T062 | |
| T066 | Academics | Reports | Report card generation + PDF (QuestPDF) | P1 | P5 | Not Started | Solo Dev | 8 | | | | T065 | |
| T067 | Academics | Reports | Report card background job (bulk class) | P2 | P5 | Not Started | Solo Dev | 5 | | | | T066 | |
| T068 | Academics | Assignments | Assignment CRUD + submission tracking | P2 | P5 | Not Started | Solo Dev | 6 | | | | T046 | |
| T069 | Academics | Leave | Leave request + approve/reject | P2 | P5 | Not Started | Solo Dev | 5 | | | | T052 | |
| T070 | Academics | Frontend | Attendance class register grid | P1 | P5 | Not Started | Solo Dev | 8 | | | | T058 | |
| T071 | Academics | Frontend | Mark entry grid | P1 | P5 | Not Started | Solo Dev | 8 | | | | T062 | |
| T072 | Academics | Frontend | Results pages (all roles) | P1 | P5 | Not Started | Solo Dev | 6 | | | | T064 | |
| T073 | Academics | Frontend | Report card page + PDF download | P1 | P5 | Not Started | Solo Dev | 5 | | | | T066 | |
| T074 | Academics | Frontend | Assignments + leave pages | P2 | P5 | Not Started | Solo Dev | 5 | | | | T068 | |
| T075 | Fees | Structure | Fee structure CRUD + items | P1 | P6 | Not Started | Solo Dev | 5 | | | | T046 | |
| T076 | Fees | Collection | Installment generation command | P1 | P6 | Not Started | Solo Dev | 6 | | | | T075 | |
| T077 | Fees | Collection | Payment recording + ApplyPayment | P1 | P6 | Not Started | Solo Dev | 6 | | | | T076 | |
| T078 | Fees | Collection | Receipt PDF + receipt number sequence | P1 | P6 | Not Started | Solo Dev | 7 | | | | T077 | |
| T079 | Fees | Reports | Collections + defaulter queries | P1 | P6 | Not Started | Solo Dev | 5 | | | | T076 | |
| T080 | Fees | Frontend | Fee structure + installment pages | P1 | P6 | Not Started | Solo Dev | 6 | | | | T075 | |
| T081 | Fees | Frontend | Record payment modal + receipt download | P1 | P6 | Not Started | Solo Dev | 5 | | | | T077 | |
| T082 | Fees | Frontend | Collections + defaulter report pages | P1 | P6 | Not Started | Solo Dev | 6 | | | | T079 | |
| T083 | Comms | Notifications | NotificationDispatchHandler + email templates | P1 | P7 | Not Started | Solo Dev | 9 | | | | T015 | |
| T084 | Comms | Notifications | InAppNotificationProvider + endpoints | P1 | P7 | Not Started | Solo Dev | 7 | | | | T083 | |
| T085 | Comms | Frontend | Notification badge + dropdown + page | P1 | P7 | Not Started | Solo Dev | 8 | | | | T084 | |
| T086 | Reporting | Exports | Student + attendance + exam exports | P1 | P8 | Not Started | Solo Dev | 15 | | | | T060,T064 | |
| T087 | Reporting | Exports | Financial exports | P1 | P8 | Not Started | Solo Dev | 6 | | | | T079 | |
| T088 | Reporting | Exports | Async export job infrastructure | P2 | P8 | Not Started | Solo Dev | 8 | | | | T086 | |
| T089 | Reporting | Frontend | Export buttons + format picker | P1 | P8 | Not Started | Solo Dev | 4 | | | | T086 | |
| T090 | Reporting | Frontend | Async job progress indicator | P2 | P8 | Not Started | Solo Dev | 4 | | | | T088 | |
| T091 | Hardening | Security | Complete cross-tenant isolation test suite | P1 | P9 | Not Started | Solo Dev | 10 | | | | All prev | |
| T092 | Hardening | Security | OWASP Top 10 review + fixes | P1 | P9 | Not Started | Solo Dev | 6 | | | | T091 | |
| T093 | Hardening | Infra | Azure Blob Storage migration | P1 | P9 | Not Started | Solo Dev | 4 | | | | T003 | |
| T094 | Hardening | Infra | SQL login least-privilege provisioning | P1 | P9 | Not Started | Solo Dev | 2 | | | | T003 | |
| T095 | Hardening | Monitoring | Application Insights alerts + dashboards | P1 | P9 | Not Started | Solo Dev | 5 | | | | T003 | |
| T096 | Hardening | Testing | Full E2E manual test run | P1 | P9 | Not Started | Solo Dev | 8 | | | | T091 | |
| T097 | Hardening | Release | Production deployment + post-deploy monitoring | P1 | P9 | Not Started | Solo Dev | 5 | | | | T096 | |
| T098 | Hardening | Docs | Pilot school onboarding guide | P2 | P9 | Not Started | Solo Dev | 5 | | | | T097 | |

---

## 6. Risk Register

| ID | Risk | Category | Impact | Probability | Score | Mitigation Strategy | Owner | Status |
|---|---|---|---|---|---|---|---|---|
| R01 | Cross-tenant data leak ships to production | Security | Critical | Low | High | Six-layer defense-in-depth (HLD Section 6.3); mandatory isolation test suite blocks deploy | Architect | Open |
| R02 | Audit log write failure causes undetected gap in immutable trail | Compliance | High | Low | Medium | Catch block logs Error-severity metric; alert fires within 1 hour; separate write connection | Architect | Open |
| R03 | Free-tier Azure SQL 32 GB limit reached before AWS migration | Infrastructure | High | Medium | High | Monitor DB size alert at 25 GB; upgrade to S0 tier (~₹450/month) | Solo Dev | Open |
| R04 | App Service ephemeral disk causes file loss (student docs, PDFs) | Data Loss | Critical | High | Critical | **Resolve in Phase 9 before first paying school** — migrate to Azure Blob Storage | Solo Dev | Open — P9 |
| R05 | QuestPDF report card rendering requires rework (layout quality) | Schedule | Medium | Medium | Medium | Spike QuestPDF in Sprint 19 with a realistic template; if blocked, defer styling to Phase 9 | Solo Dev | Open |
| R06 | Attendance mark-entry grid UX is too slow for a class of 60 students | UX | High | Medium | High | Research virtual-scroll data grid options in Sprint 15 before committing to implementation | Solo Dev | Open |
| R07 | Parent invitation email lands in spam (India ISP filtering) | Operational | High | Medium | High | Use SendGrid dedicated IP + DKIM/SPF/DMARC from day one; test with real Indian email providers | Solo Dev | Open |
| R08 | Solo developer burnout or extended unavailability | Schedule | Critical | Medium | High | Scope MVP conservatively; defer P2 features aggressively; document every decision so handoff is possible | Solo Dev | Open |
| R09 | Permission matrix drift — frontend and backend authorization diverge | Security | High | Low | Medium | `Permissions` const object in `shared/lib/permissions.ts` is imported by frontend; same strings used in backend attributes; architecture test validates | Architect | Open |
| R10 | EF Core migration applied in wrong order causes schema corruption | Data | High | Low | Medium | Migrations run in CI before every deploy; staging is always applied before production | Solo Dev | Open |
| R11 | SendGrid 100 email/day free limit blocks pilot operations | Operational | Medium | High | High | Upgrade to SendGrid Essentials before first pilot school (budget ₹1,000/month) | Solo Dev | Open |
| R12 | Bulk promote command partial failure corrupts academic year data | Data | High | Low | Medium | Entire promotion is wrapped in a single EF Core transaction; all-or-nothing commit | Architect | Open |
| R13 | AWS migration delayed, free-tier cannot handle >50 schools | Scale | High | Medium | High | Plan AWS migration at 30 schools; do not wait for capacity limit | Solo Dev | Open |
| R14 | Marks revision dispute — school contests audit record accuracy | Compliance | Medium | Low | Low | OldValue/NewValue captured at domain level before DB write; RoleNameSnapshot + IP address in audit | Architect | Open |
| R15 | Receipt number sequence has gaps (failed transactions leave gaps) | Financial | Medium | Low | Low | Receipt number is only assigned after payment is committed; no pre-allocation | Architect | Open |

---

## 7. Definition of Done

### Feature-Level DoD
A feature is **Done** when all of the following are true:
- [ ] Command/Query handler(s) implemented and unit-tested (coverage > 80% for the handler)
- [ ] All related `IDomainEvent`(s) raise and `AuditLoggingHandler` writes correct `AuditLog` rows (verified by integration test)
- [ ] All new API endpoints are covered by cross-tenant isolation tests (School A token on School B subdomain → 403)
- [ ] FluentValidation rules cover all business constraints (not just nullability)
- [ ] Frontend: relevant permission checks (`hasPermission()`) gate UI elements
- [ ] Frontend: Zod schema matches backend validation rules
- [ ] Frontend: React Query cache is invalidated correctly on mutation success
- [ ] 07-API-Design updated with new endpoint documentation (if not already present)
- [ ] No console.error or unhandled promise rejections in browser dev tools
- [ ] Architecture tests still green (no regressions)

### Sprint-Level DoD
A sprint is **Done** when:
- [ ] All committed user stories meet Feature-Level DoD
- [ ] CI pipeline is green on `develop` branch
- [ ] No P0 (system down) or P1 (data loss risk) bugs open
- [ ] Sprint retrospective note captured (what slowed down, what to change next sprint)

### Release-Level DoD
A release is **Done** when:
- [ ] All sprint DoDs are met for all sprints in scope
- [ ] Cross-tenant isolation suite: 0 failures on `staging` branch post-deploy
- [ ] Performance test: P95 response time < 2s for student list, attendance, fees pages under 20-school × 25-user load
- [ ] No OWASP Critical or High findings open
- [ ] CHANGELOG.md updated with all changes
- [ ] All 10 architecture documents reflect any implementation decisions that deviated from the original design

### Production Deployment DoD
A production deployment is **Done** when:
- [ ] Staging slot verified (Release-Level DoD complete)
- [ ] Manual approval recorded (self-approval for solo developer, documented in CHANGELOG)
- [ ] Slot swap executed (zero-downtime)
- [ ] `GET /health` returns 200 within 60s post-swap
- [ ] Application Insights shows no 5xx spike in first 15 minutes post-deploy
- [ ] Rollback procedure verified and ready (re-swap slots within 5 min)

---

## 8. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial Project Roadmap & Tracker — all 10 phases, 32 sprints, 98 tracked tasks, 15 risks |

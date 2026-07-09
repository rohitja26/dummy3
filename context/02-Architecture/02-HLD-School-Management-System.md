# High Level Design (HLD)
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD
**Referenced By:** 03-LLD, 04-Database-Design, 05-RBAC-Permissions, 06-Frontend-Architecture, 07-API-Design, 08-Audit-Logging, 09-Deployment-DevOps

---

## 1. Purpose

This document translates the BRD's functional and non-functional requirements into a system architecture: what the major building blocks are, how they communicate, how multi-tenancy is enforced, and how the system is deployed today versus in the future. It does **not** define database schemas, class structures, or endpoint contracts — those live in 03-LLD, 04-Database-Design, and 07-API-Design respectively. Every architectural decision here is justified against a specific BRD requirement; decisions are not made for their own sake.

---

## 2. Architecture Principles

These principles govern every decision in this document and should be used to evaluate any future architectural change.

| Principle | Driven By |
|---|---|
| **Tenant isolation is non-negotiable and defense-in-depth** | NFR-01 (BRD) |
| **Favor a modular monolith over microservices until scale demands otherwise** | Constraint: solo developer, BRD Section 11 |
| **Authorization is permission-driven, never role-hardcoded, at both frontend and backend** | FR-RBAC-01, FR-RBAC-02 |
| **Every state-changing action is audit-logged at the architecture level, not by developer discipline** | NFR-07 |
| **APIs are stateless, versioned, and mobile-ready from day one** | NFR-10, BG-06 |
| **Infrastructure must run on free-tier-friendly services for MVP, with a documented path to AWS** | NFR-12, Tech Stack spec |
| **Deferred features (Section 9 of BRD) must have a reserved extension point, never a closed door** | BRD Section 9 |

---

## 3. System Context Diagram (C4 Level 1)

```mermaid
flowchart TB
    VendorUser["Vendor User<br/>(Super Admin / Admin / Support)"]
    SchoolUser["School User<br/>(School Admin / Teacher / Accountant / Receptionist)"]
    ParentStudent["Parent / Student"]

    subgraph SMS["SMS SaaS Platform"]
        System["Multi-Tenant School Management System"]
    end

    EmailProvider["Email Provider<br/>(SMTP / SendGrid)"]
    FutureMobile["Future: Native Mobile App<br/>(Android / iOS)"]
    FutureSMS["Future: SMS / WhatsApp Provider"]
    FuturePayment["Future: Payment Gateway"]
    FutureAI["Future: AI / RAG Service"]

    VendorUser -->|"manages schools, subscriptions, support via admin.smsplatform.com"| System
    SchoolUser -->|"runs school operations via schoolname.smsplatform.com"| System
    ParentStudent -->|"views performance, attendance, fees via schoolname.smsplatform.com"| System

    System -->|"sends notification emails"| EmailProvider
    FutureMobile -.->|"future: same REST API"| System
    System -.->|"future"| FutureSMS
    System -.->|"future"| FuturePayment
    System -.->|"future, read-only export"| FutureAI
```

**Reading this diagram:** Three human actor groups interact with one system through two subdomains. All four "future" integrations are external and optional — the system context boundary does not change shape when they're added later, which is the architectural goal behind BRD Section 9.

---

## 4. Container Diagram (C4 Level 2)

```mermaid
flowchart TB
    subgraph Browser["Web Browser"]
        SPA["React SPA<br/>(TypeScript, Redux Toolkit, MUI, React Query)<br/>Single deployable bundle,<br/>portal resolved at runtime by hostname"]
    end

    subgraph Backend["Backend — ASP.NET Core Web API (Clean Architecture, Modular Monolith)"]
        API["Web API Layer<br/>Controllers + Middleware Pipeline"]
        APP["Application Layer<br/>MediatR Commands/Queries, Validators"]
        DOM["Domain Layer<br/>Entities, Value Objects, Domain Events"]
        INFRA["Infrastructure Layer<br/>EF Core, Repositories, External Adapters"]
        JOBS["Background Jobs<br/>(Hosted Services / Hangfire)<br/>Subscription expiry checks,<br/>report generation, audit retention"]
    end

    DB[("SQL Server<br/>Shared DB, Shared Schema<br/>SchoolId on every tenant-scoped table")]
    FILES[("File Storage<br/>(Local Disk MVP → Azure Blob/S3 later)<br/>Documents, attachments, report card PDFs")]
    EMAIL["Email Service Adapter<br/>(SMTP/SendGrid abstraction)"]

    SPA -->|"HTTPS / REST / JWT"| API
    API --> APP --> DOM
    APP --> INFRA
    INFRA --> DB
    INFRA --> FILES
    INFRA --> EMAIL
    JOBS --> INFRA
    JOBS --> DB
```

### Decision Block: Single SPA vs. Two Separate Frontend Applications

- **Assumption:** Platform Portal and School Portal share enough common infrastructure (auth flow shape, API client, design system) that duplicating a whole app is wasteful for a solo developer.
- **Design Decision:** One React codebase, one deployable static bundle. At runtime, the app inspects `window.location.hostname`: `admin.smsplatform.com` loads the Platform Portal route tree and shell; any other subdomain loads the School Portal route tree and shell. Each portal's route tree is lazy-loaded (code-split) so a School Portal user never downloads Platform Portal code and vice versa.
- **Tradeoffs:** Saves duplicated build/deploy/CI setup and shared component maintenance; costs a small amount of runtime routing complexity and requires discipline to keep the two route trees from leaking shared state.
- **Alternatives Considered:** (1) Two fully separate React apps/repos — rejected, doubles maintenance burden for a solo developer with no proportional benefit at this scale; (2) One app with no code-splitting — rejected, would force School Portal users (the much larger user base) to download unused Platform Portal code.
- **Risks:** Incorrect hostname detection in local development or misconfigured DNS could route a user to the wrong portal shell.
- **Mitigation:** Environment-based override for local development (`.env` flag) and explicit integration test verifying hostname-to-portal resolution before each deployment.

### Decision Block: Modular Monolith vs. Microservices

- **Assumption:** At <100 schools and solo-developer bandwidth, the operational overhead of microservices (service discovery, distributed tracing, independent deployments, network-call latency between services) outweighs any benefit.
- **Design Decision:** A single deployable ASP.NET Core Web API, internally organized into bounded-context modules (Identity, PlatformManagement, SchoolManagement, Academics, Fees, Communication, Audit) following Clean Architecture layering. Module boundaries are enforced by project/folder structure and dependency rules, not network calls.
- **Tradeoffs:** Much simpler to build, test, deploy, and reason about for one developer; gives up independent scaling/deployment of individual modules.
- **Alternatives Considered:** (1) Microservices from day one — rejected as premature given BRD constraint of <100 schools and solo development; (2) Serverless functions per module — rejected, adds cold-start latency and fragmented local-dev experience without clear benefit at this scale.
- **Risks:** If one module (e.g., Audit Logging, which is write-heavy) becomes a bottleneck, the whole monolith is affected.
- **Mitigation:** Module boundaries are kept clean enough (no cross-module direct DB access, only through defined application-layer interfaces) that the highest-risk module (Audit) can be extracted into its own service later without a full rewrite — see Section 9.

---

## 5. Component Diagram (C4 Level 3) — Backend API Internals

```mermaid
flowchart TB
    subgraph APILayer["API Layer"]
        MW1["Tenant Resolution Middleware"]
        MW2["JWT Authentication Middleware"]
        MW3["Permission Authorization Middleware"]
        MW4["Audit Logging Interceptor"]
        MW5["Global Exception Handler"]
        CTRL["Controllers<br/>(thin — delegate to MediatR)"]
    end

    subgraph AppLayer["Application Layer"]
        CMD["Command Handlers<br/>(writes: CreateStudent, MarkAttendance, RecordPayment...)"]
        QRY["Query Handlers<br/>(reads: GetStudentList, GetReportCard...)"]
        VAL["FluentValidation Validators"]
        DTO["DTOs / ViewModels"]
    end

    subgraph DomainLayer["Domain Layer"]
        ENT["Entities<br/>(Student, Teacher, Fee, Exam, Subscription...)"]
        VO["Value Objects"]
        DE["Domain Events<br/>(StudentCreated, FeePaid, AttendanceMarked...)"]
    end

    subgraph InfraLayer["Infrastructure Layer"]
        REPO["Repositories"]
        EFC["EF Core DbContext<br/>Global Query Filter: WHERE SchoolId = @CurrentTenant"]
        STORE["File Storage Adapter"]
        MAIL["Email Adapter"]
        NOTIF["Notification Provider Interface<br/>(Email impl now; SMS/WhatsApp later)"]
    end

    CTRL --> MW1 --> MW2 --> MW3 --> MW4 --> CMD
    CTRL --> MW1
    CTRL --> QRY
    CMD --> VAL
    CMD --> ENT
    ENT --> DE
    DE -->|"published after commit"| MW4
    CMD --> REPO
    QRY --> REPO
    REPO --> EFC
    REPO --> STORE
    REPO --> MAIL
    MAIL --> NOTIF
```

**Key architectural rule:** Controllers contain no business logic. Every request is translated into a MediatR Command or Query and dispatched; this keeps the API layer thin and ensures business rules live in exactly one place (Application + Domain layers), which is what makes the Clean Architecture choice valuable for an AI-assisted solo developer — Claude/Copilot-generated code has one obvious place to go.

---

## 6. Multi-Tenant Strategy

### 6.1 Decision Block: Shared Database, Shared Schema

- **Assumption:** At <100 schools (BRD scope), per-tenant infrastructure (separate databases or schemas) adds operational overhead disproportionate to the isolation benefit, provided application-level isolation is rigorously enforced and tested.
- **Design Decision:** One SQL Server database. Every tenant-scoped table carries a `SchoolId` foreign key. Isolation is enforced through a defense-in-depth chain (Section 6.3), not a single mechanism.
- **Tradeoffs:** Simplest operational model (one DB to back up, migrate, monitor); simplest cross-school platform analytics (FR-PLAT-07); but a single bug in the isolation chain has a larger blast radius than in a DB-per-tenant model.
- **Alternatives Considered:**
  - **Database-per-tenant:** Strongest isolation guarantee, but with <100 schools and a solo developer, this means <100 databases to migrate on every schema change — operationally infeasible at this stage. Reconsider if/when a school explicitly requires dedicated infrastructure (e.g., for contractual data-residency reasons).
  - **Schema-per-tenant:** A middle ground, but EF Core multi-schema migrations are notably more complex to automate well, and the isolation benefit over a well-tested shared-schema model is marginal at this scale.
- **Risks:** A missing `SchoolId` filter on any single query is a cross-tenant data leak (the BRD's highest-severity risk, NFR-01).
- **Mitigation:** See Section 6.3 — four independent enforcement layers, plus a mandatory automated integration test suite (see 03-LLD and 07-API-Design) that asserts cross-tenant access returns 403/empty for every tenant-scoped endpoint before any release.

### 6.2 Tenant Resolution

```mermaid
sequenceDiagram
    participant Browser
    participant MW as Tenant Resolution Middleware
    participant Cache as Subdomain→SchoolId Cache
    participant DB as Database

    Browser->>MW: HTTPS request, Host: greenvalley.smsplatform.com
    MW->>MW: Extract subdomain "greenvalley"
    alt subdomain == "admin"
        MW->>MW: Set TenantContext = Platform (SchoolId = null)
    else
        MW->>Cache: Lookup SchoolId for "greenvalley"
        alt cache hit
            Cache-->>MW: SchoolId
        else cache miss
            MW->>DB: SELECT SchoolId FROM Schools WHERE Subdomain = 'greenvalley' AND IsActive = 1
            DB-->>MW: SchoolId (or not found)
            MW->>Cache: Store with short TTL
        end
        alt school not found or inactive
            MW-->>Browser: 404 / "School not found or deactivated"
        else
            MW->>MW: Set TenantContext = School (SchoolId)
        end
    end
    MW->>MW: Pass to Authentication Middleware
```

### 6.3 Defense-in-Depth Isolation Chain

Every layer below independently blocks cross-tenant access. Isolation does not rely on any single layer being bug-free.

| Layer | Mechanism |
|---|---|
| **1. Subdomain resolution** | Request's `Host` header resolves to exactly one `SchoolId` (or Platform context); unresolvable/inactive subdomains are rejected before authentication even runs |
| **2. JWT tenant claim** | Every access token carries a `SchoolId` claim (null for Platform users) set at login time |
| **3. Claim-vs-subdomain match guard** | Authorization middleware rejects (403) any request where the JWT's `SchoolId` claim does not match the resolved subdomain's `SchoolId` — prevents a stolen/replayed token from one school being used against another school's subdomain |
| **4. EF Core Global Query Filter** | `DbContext` applies `HasQueryFilter(e => e.SchoolId == _currentTenant.SchoolId)` to every tenant-scoped entity at the ORM level — even a developer who forgets a `WHERE` clause cannot accidentally return cross-tenant rows |
| **5. Elevated platform access is explicit, not a bypass** | Platform Portal queries (Admin/Super Admin viewing any school's data) use a distinct, deliberately-named `IPlatformQueryService` that disables the filter — this is the *only* code path permitted to do so, and every use of it is separately audit-logged (FR-PLAT-08/09) |
| **6. Automated isolation test suite** | CI pipeline runs cross-tenant-access tests against every tenant-scoped endpoint before deploy (detailed in 09-Deployment-DevOps) |

### 6.4 Subdomain DNS & Routing

- Wildcard DNS (`*.smsplatform.com`) points to the single frontend/backend deployment.
- TLS handled via a wildcard certificate (or automated per-subdomain cert issuance, depending on hosting provider — finalized in 09-Deployment-DevOps).
- The frontend SPA and backend API both resolve tenant purely from hostname; there is no tenant ID in the URL path, keeping URLs clean (`greenvalley.smsplatform.com/students`, not `smsplatform.com/greenvalley/students`).

---

## 7. Authentication & Authorization Architecture

### 7.1 Token Strategy

```mermaid
sequenceDiagram
    participant User
    participant SPA
    participant API
    participant DB

    User->>SPA: Enter email + password
    SPA->>API: POST /api/v1/auth/login (tenant resolved from hostname)
    API->>DB: Validate credentials, load role + permissions
    alt MFA enabled
        API-->>SPA: 200, MFA challenge required
        User->>SPA: Enter TOTP code
        SPA->>API: POST /api/v1/auth/mfa/verify
    end
    API->>API: Issue JWT (access, ~15 min) + Refresh Token (~7-30 days, stored hashed)
    API-->>SPA: Access token + Refresh token
    SPA->>SPA: Store access token in memory, refresh token in httpOnly cookie
    loop Every API call
        SPA->>API: Request + Bearer access token
        API->>API: Validate signature + expiry + SchoolId claim match (Section 6.3)
    end
    SPA->>API: POST /api/v1/auth/refresh (on access token expiry)
    API->>DB: Validate refresh token, check not revoked
    API-->>SPA: New access token (rotation: new refresh token issued, old one invalidated)
```

### 7.2 Decision Block: Permissions Resolved Per-Request vs. Embedded in JWT

- **Assumption:** Role/permission changes (e.g., a School Admin revoking a Teacher's access) must take effect quickly; FR-AUD requirements imply permission changes are themselves sensitive, audited events.
- **Design Decision:** The JWT carries only `UserId`, `Role`, `SchoolId`, and `TenantType`. The actual permission set is resolved server-side on each request from a short-TTL in-memory cache (keyed by `RoleId`, ~60 second TTL), falling back to the database on cache miss.
- **Tradeoffs:** A permission change takes effect within ~60 seconds rather than requiring the user to log out/in (as a fully-embedded-in-JWT approach would require, since JWTs can't be edited after issuance); costs a small DB/cache lookup per request instead of zero.
- **Alternatives Considered:** (1) Embed full permission list in the JWT — rejected, because revoking a compromised or demoted user's access would require token blacklisting infrastructure anyway, undermining JWT's main statelessness benefit; (2) No caching, DB hit every request — rejected as unnecessary load given the in-memory cache is simple to implement and free-tier-friendly (no Redis dependency required for MVP).
- **Risks:** Up to 60 seconds of stale permissions after a change.
- **Mitigation:** Acceptable per BRD risk tolerance (not a safety-critical delay); documented explicitly so it's a known tradeoff, not a silent gap. Security-critical actions (e.g., deactivation) can optionally force cache invalidation immediately rather than waiting for TTL expiry.

### 7.3 Permission Model Shape

Full detail lives in **05-RBAC-Permissions.md**; the architectural commitment made here is:

- Permissions are strings of the form `Resource.Action` (e.g., `Student.View`, `Fee.RecordPayment`).
- Roles are a named bundle of permissions, stored in the database, not hardcoded in application code.
- Both frontend (hiding/disabling UI) and backend (rejecting unauthorized calls) consume the same permission strings — there is exactly one source of truth, eliminating the class of bugs where frontend and backend authorization logic drift apart.
- This shape is what makes future custom roles (BRD Section 9, deferred) additive rather than a redesign — a "custom role" is just a new row with a developer-defined (later, customer-defined) permission bundle.

---

## 8. Cross-Cutting Concerns

### 8.1 Audit Logging Architecture (summary — full detail in 08-Audit-Logging-Design.md)

- Implemented as a **domain event interceptor**, not scattered manual logging calls. Every Command Handler that mutates state raises a domain event (e.g., `StudentCreatedEvent`); a single `AuditLoggingHandler` subscribes to all such events post-commit and writes the immutable audit record.
- **Why this matters architecturally:** it makes "every state-changing action is logged" (NFR-07) a structural guarantee rather than something a developer must remember per-feature — a new Command Handler gets audit coverage automatically as long as it follows the established domain event pattern, which matters significantly for AI-assisted development where new endpoints are scaffolded quickly.

### 8.2 File Storage Abstraction

- `IFileStorageService` interface in the Application layer; MVP implementation writes to local disk (free-tier-friendly); production implementation (post-AWS-migration) swaps to S3 with zero changes to calling code.

### 8.3 Notification Abstraction

- `INotificationProvider` interface; MVP ships only `EmailNotificationProvider`. Adding `SmsNotificationProvider` or `WhatsAppNotificationProvider` later (BRD Section 9) is a new implementation registered in DI — no calling-code changes.

### 8.4 Background Jobs

- Subscription expiry/grace-period flag computation (Section 6.2 of BRD) runs as a scheduled hosted service, not on-demand per request — keeps the Platform Portal dashboard accurate without coupling subscription-state computation to user traffic.
- Report generation (PDF report cards, financial reports) for large batches runs asynchronously to avoid blocking request threads on free-tier compute limits.

---

## 9. Service Architecture — Module Boundaries

```mermaid
flowchart LR
    subgraph Monolith["Single Deployable — ASP.NET Core Web API"]
        Identity["Identity Module<br/>(Auth, Users, MFA, Tokens)"]
        Platform["PlatformManagement Module<br/>(Schools, Subscriptions, Vendor roles)"]
        SchoolMgmt["SchoolManagement Module<br/>(School profile, Branding)"]
        Academics["Academics Module<br/>(Student, Teacher, Parent, Class,<br/>Subject, Attendance, Exam, Assignment, Leave)"]
        Fees["Fees Module"]
        Comms["Communication Module"]
        Reporting["Reporting Module"]
        Audit["Audit Module<br/>(highest write volume —<br/>extraction candidate if scale demands)"]
    end

    Identity -.->|"interface only, no direct DB access"| Platform
    Identity -.-> SchoolMgmt
    Identity -.-> Academics
    Academics -.-> Fees
    Academics -.-> Reporting
    Academics -.-> Comms
    Platform -.-> Audit
    Academics -.-> Audit
    Fees -.-> Audit
```

**Module boundary rule:** No module accesses another module's database tables directly through EF Core. Cross-module data needs go through the Application-layer interfaces of the owning module. This is what preserves the option to extract a module (most likely candidate: Audit, given its write-heavy, append-only nature) into a separate service later without redesigning the rest of the system.

---

## 10. Deployment Overview

### 10.1 Current — Free-Tier-Friendly (MVP Validation Phase)

```mermaid
flowchart TB
    DNS["Cloudflare DNS<br/>Wildcard *.smsplatform.com"]
    CDN["Static Hosting<br/>(Azure Static Web Apps Free Tier)<br/>React SPA bundle"]
    API["Azure App Service<br/>(Free/Basic Tier)<br/>ASP.NET Core Web API"]
    SQLDB[("Azure SQL Database<br/>Free Tier")]
    BLOB["Local/App Service File System<br/>(MVP file storage)"]
    SENDGRID["SendGrid Free Tier<br/>(100 emails/day)"]
    JOBS["Hosted Service<br/>within App Service process"]

    DNS --> CDN
    DNS --> API
    CDN -->|"REST/JWT"| API
    API --> SQLDB
    API --> BLOB
    API --> SENDGRID
    JOBS --> SQLDB
```

**Rationale:** Azure is chosen for the current phase specifically because Azure SQL Database's free tier directly satisfies the mandated SQL Server stack without forcing a database technology compromise, and Azure App Service + Static Web Apps cover backend/frontend hosting within free-tier limits. This avoids the common free-tier trap of picking infra that doesn't match the required tech stack.

**Known limitations accepted for MVP (traced to NFR-04):** Free/Basic tier compute has cold-start latency and lower throughput ceilings than production tiers — acceptable given the <100 schools, 99%-uptime target explicitly scoped in the BRD.

### 10.2 Future — AWS Production Deployment

```mermaid
flowchart TB
    R53["Route 53<br/>Wildcard *.smsplatform.com"]
    CF["CloudFront + S3<br/>React SPA, global CDN"]
    ALB["Application Load Balancer"]
    ECS["ECS Fargate<br/>ASP.NET Core Web API<br/>(auto-scaled, multi-AZ)"]
    RDS[("RDS for SQL Server<br/>Multi-AZ, automated backups")]
    S3["S3<br/>File Storage"]
    SES["Amazon SES<br/>Email"]
    SNS["Future: SNS/Pinpoint<br/>SMS/WhatsApp"]
    EVB["EventBridge / SQS<br/>Background Jobs"]
    CW["CloudWatch<br/>Monitoring + Logging"]
    WAF["AWS WAF"]

    R53 --> CF
    R53 --> WAF --> ALB --> ECS
    CF -->|"REST/JWT"| ALB
    ECS --> RDS
    ECS --> S3
    ECS --> SES
    ECS -.-> SNS
    ECS --> EVB
    ECS --> CW
    RDS --> CW
```

**Migration path note:** Because the application layer never references hosting-specific APIs directly (file storage and email are both behind interfaces per Section 8.2/8.3), the migration from Azure free-tier to AWS production is primarily an infrastructure/deployment change, not an application rewrite. This is detailed further in 09-Deployment-DevOps.

---

## 11. Non-Functional Requirements → Architecture Mapping

| NFR (from BRD) | Architectural Mechanism |
|---|---|
| NFR-01 Tenant Isolation | Section 6.3 — six-layer defense-in-depth chain |
| NFR-02/03 Security | JWT + short expiry, hashed passwords, MFA, TLS everywhere |
| NFR-04 Availability | Documented free-tier limitation now; multi-AZ ECS/RDS in future AWS design |
| NFR-05 Performance | Thin controllers, async I/O, query filters indexed on `SchoolId` (see 04-Database-Design) |
| NFR-06 Scalability | Shared-schema design validated for 1,000+ schools via indexing strategy; modular monolith can be split if needed |
| NFR-07 Auditability | Domain-event-driven audit interceptor (Section 8.1) — structural, not opt-in |
| NFR-08 Data Retention | Soft-delete flags enforced at Domain entity base class level (detailed in 04-Database-Design) |
| NFR-10 Portability | Stateless JWT auth + versioned REST API (`/api/v1/`) |
| NFR-11 Maintainability | Clean Architecture layering + modular monolith boundaries |
| NFR-12 Cost | Section 10.1 — free-tier-matched Azure topology |

---

## 12. Architecture-Level Risks

| Risk | Mitigation |
|---|---|
| Shared-schema isolation bug ships to production | Mandatory automated cross-tenant test suite gates every deploy (Section 6.3, detailed in 09-Deployment-DevOps) |
| Free-tier compute throttling under unexpected load spike | Documented as an accepted MVP tradeoff (NFR-04); AWS migration path (10.2) is the scale-out answer, not over-engineering MVP infra |
| Audit module becomes a write bottleneck as schools scale | Module boundary already isolates Audit (Section 9) so it can be extracted to its own service/datastore without touching other modules |
| In-memory permission cache inconsistent across multiple App Service instances (if scaled out) | Flagged as a known limitation of the free-tier single-instance assumption; revisit with a distributed cache (Redis) when scaling beyond one instance |

---

## 13. Open Questions for LLD/DB Design

1. Exact indexing strategy for `SchoolId`-prefixed composite indexes (deferred to 04-Database-Design).
2. Whether `Subdomain → SchoolId` cache uses `IMemoryCache` (single instance, MVP) or needs a distributed cache sooner than expected if free-tier auto-scaling kicks in unexpectedly.
3. Exact retry/backoff policy for the Email Adapter when SendGrid free-tier daily limit is hit.

---

## 14. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial HLD drafted from BRD v1.0 |

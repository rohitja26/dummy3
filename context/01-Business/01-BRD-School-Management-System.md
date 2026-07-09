# Business Requirements Document (BRD)
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** None
**Referenced By:** 02-HLD, 03-LLD, 04-Database-Design, 05-RBAC-Permissions, 06-Frontend-Architecture, 07-API-Design, 08-Audit-Logging, 09-Deployment-DevOps, 10-Roadmap-Tracker

---

## 1. Purpose of This Document

This BRD defines **what** the SMS platform must do and **why**, independent of how it will be built. It is the authoritative source of truth for scope, stakeholders, functional behavior, and non-functional guarantees. Every subsequent document (HLD, LLD, DB Design, RBAC, API Design, Roadmap) must trace back to a requirement defined here. Any requirement not listed here is **out of scope** for MVP unless explicitly added through a change log entry at the end of this document.

---

## 2. Executive Summary

The SMS platform is a multi-tenant SaaS product that allows independent schools to run their day-to-day academic and administrative operations (students, teachers, parents, classes, attendance, exams, fees, assignments, leave, communication, reporting) from a single shared codebase and shared database, while the SMS company (the vendor) manages onboarding, subscriptions, and support for all schools from a separate platform portal.

The product is built for a **solo developer using AI-assisted development tools**, which directly shapes scope decisions throughout this document: MVP intentionally excludes payment gateway integration, biometric/RFID attendance, SMS/WhatsApp messaging, and AI features — not because they lack business value, but because the architecture must be proven and stable with a lean feature set before complexity is added. Every deferred feature is still **designed for** at the architecture level (see Section 9, "Deferred but Architected") so that adding it later does not require rework.

---

## 3. Business Goals

| ID | Goal | Rationale |
|---|---|---|
| BG-01 | Validate a multi-tenant SaaS model with a small number of paying schools (<100) before scaling | Avoids premature infrastructure investment; proves unit economics first |
| BG-02 | Achieve full tenant data isolation with zero cross-school data leakage | Single most damaging failure mode for a multi-tenant education product — a leak destroys trust and triggers compliance/legal exposure |
| BG-03 | Keep operating cost near-zero during validation phase | Solo developer, no funding round assumed; free-tier-friendly deployment is a hard constraint, not a preference |
| BG-04 | Build a permission-driven (not role-hardcoded) authorization model from day one | Schools will eventually want custom roles; retrofitting RBAC → PBAC later is expensive and risky against live tenant data |
| BG-05 | Make every business-critical action auditable and immutable | Schools are accountable to parents and (in India) to education boards; disputes over marks, fees, and attendance require a verifiable trail |
| BG-06 | Design APIs and data models so a future mobile app (Android/iOS) requires no backend rework | Parent and student personas are the most likely first mobile consumers |
| BG-07 | Support a predictable, manually-verifiable subscription model before automating billing | Manual verification at <100 schools is operationally cheaper and less risky than premature payment gateway integration (PCI scope, reconciliation, refunds) |

---

## 4. Scope

### 4.1 In Scope (MVP)

- Two portals: **Platform Management Portal** (vendor-facing) and **School Portal** (tenant-facing), subdomain-routed
- Shared-database, shared-schema multi-tenancy with `SchoolId`-based isolation
- Manual subscription lifecycle: Free Trial → Monthly/Yearly → manual renewal/expiry tracking
- Core academic modules: Student, Parent, Teacher, Class/Section/Academic Year, Subject, Attendance (manual), Examination/Marks/Results, Fee Management (cash/UPI/partial/installments — manually recorded), Assignments, Leave Management
- Email + in-app notifications only
- PDF/Excel/CSV reporting exports
- Full immutable audit logging across all state-changing actions
- Permission-based RBAC (predefined roles only; custom role creation UI deferred)
- Web application only (React/TypeScript), API designed mobile-ready
- Free-tier-friendly deployment for MVP validation

### 4.2 Explicitly Out of Scope (MVP)

| Item | Why excluded | Where it's accounted for |
|---|---|---|
| Online payment gateway | Avoids PCI/compliance scope and reconciliation complexity before product-market fit | Fee Management data model supports a `PaymentGatewayReference` field left null in MVP (see 04-Database-Design) |
| SMS / WhatsApp notifications | Third-party cost + India DLT registration overhead not justified pre-validation | Communication module designed with a provider-agnostic notification abstraction (see 06/07) |
| Biometric / RFID / QR attendance | Hardware dependency unsuitable for a software-only MVP | Attendance entity includes a `Source` field (`Manual`/`QR`/`RFID`/`Biometric`) reserved for future use |
| AI Chat Assistant, RAG knowledge base, predictive analytics | Requires stable transactional data first; premature optimization | Addressed only as an extensibility section, not implemented |
| Custom role builder UI | Adds significant UI/UX and permission-conflict-resolution complexity | Permission engine is itself custom-role-ready; only the self-service UI is deferred |
| Native mobile apps | Web-only MVP per product directive | All APIs designed REST/stateless and versioned for future native consumption |
| Multi-language / i18n | Not requested; assumed English-only MVP for first cohort of schools | Flagged as an assumption below; revisit if early customers require Hindi/regional language UI |

### 4.3 Scope Boundary Diagram

```mermaid
flowchart TB
    subgraph InScope["IN SCOPE — MVP"]
        A1[Platform Portal: Super Admin, Admin, Support]
        A2[School Portal: 6 predefined roles]
        A3[Manual Subscription Lifecycle]
        A4[Core Academic Modules]
        A5[Manual Fee Collection]
        A6[Email + In-App Notifications]
        A7[Immutable Audit Logging]
        A8[Permission-Based RBAC - fixed roles]
    end

    subgraph Deferred["DEFERRED — Architected, not built"]
        B1[Payment Gateway]
        B2[SMS / WhatsApp]
        B3[Biometric / RFID / QR Attendance]
        B4[AI Assistant / RAG / Predictions]
        B5[Custom Role Builder UI]
        B6[Native Mobile Apps]
    end

    InScope -. "data model + API hooks reserved" .-> Deferred
```

---

## 5. Stakeholders

| Stakeholder | Description | Primary Interest |
|---|---|---|
| **SMS Company (Vendor)** | The business operating the SaaS platform | Revenue, school retention, support cost control, data integrity across all tenants |
| **Super Admin** | 1–2 individuals (founder-level) at the vendor | Full platform control, subscription oversight, platform-wide analytics |
| **Vendor Admin** | Vendor staff handling onboarding/support | Efficient school onboarding, subscription tracking, support resolution |
| **Vendor Support Executive** | Frontline support | Fast issue diagnosis without billing/config risk |
| **School (Tenant)** | The paying customer organization | Reliable, isolated, affordable system to run school operations |
| **School Admin** | School-side administrator | Full operational control of their school's data and users |
| **Teacher** | School staff | Fast attendance/marks/assignment entry |
| **Accountant** | School finance staff | Accurate fee tracking, receipts, installment handling |
| **Receptionist** | Front-desk school staff | Smooth admissions and student record entry |
| **Parent** | Guardian of one or more students | Visibility into child's attendance, performance, fees |
| **Student** | End learner | Visibility into assignments, results, attendance |
| **Regulatory/Compliance (implicit)** | Indian education boards, data protection norms | Defensible audit trail, data retention, data isolation |

---

## 6. Business Model

### 6.1 Subscription Tiers

| Plan | Price | Storage | Included Services |
|---|---|---|---|
| Free Trial | ₹0 | 5 GB | 30 days, full feature access (for evaluation) |
| Monthly | ₹10,000 / month | 30 GB | 7 services |
| Yearly | ₹1,10,000 / year | 50 GB | 10 services |
| Additional Service | ₹2,000 / service | — | Add-on beyond plan's included services |

> **"Service"** here refers to a billable module bundle (e.g., Examination Management, Fee Management, Communication) — the exact service catalog is defined in 04-Database-Design as a `Service` lookup table, not hardcoded, so the vendor can add/reprice services without a code change.

### 6.2 Subscription Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Trial: School onboarded by Vendor Admin
    Trial --> Active_Monthly: Manual payment confirmed (monthly)
    Trial --> Active_Yearly: Manual payment confirmed (yearly)
    Trial --> Expired: 30 days elapsed, no conversion
    Active_Monthly --> Active_Monthly: Manual renewal each month
    Active_Yearly --> Active_Yearly: Manual renewal each year
    Active_Monthly --> Grace_Period: Renewal missed
    Active_Yearly --> Grace_Period: Renewal missed
    Grace_Period --> Active_Monthly: Late payment confirmed
    Grace_Period --> Active_Yearly: Late payment confirmed
    Grace_Period --> Suspended: Grace period elapsed
    Suspended --> Active_Monthly: Reactivated by Vendor Admin
    Suspended --> Active_Yearly: Reactivated by Vendor Admin
    Suspended --> Deactivated: Manual deactivation by Super Admin
    Expired --> Deactivated: No action taken
    Deactivated --> [*]
```

#### Decision Block: Manual Subscription Verification

- **Assumption:** At <100 schools, manual verification (vendor staff confirms bank transfer/UPI receipt and toggles subscription status) is operationally feasible and low-risk.
- **Design Decision:** Subscription status is a first-class entity (`Subscription`) with state transitions logged to the audit trail, manually triggered by Admin/Super Admin roles — no payment gateway webhook dependency in MVP.
- **Tradeoffs:** Saves significant integration/compliance effort now; costs manual labor per renewal and introduces human delay/error risk in activation.
- **Alternatives Considered:** (1) Integrate Razorpay/Stripe immediately — rejected, premature for <100 schools and adds PCI-adjacent scope; (2) Spreadsheet-based tracking outside the system — rejected, breaks single-source-of-truth and audit requirements.
- **Risks:** Vendor Admin forgets to deactivate a non-paying school (revenue leakage); delayed activation harms new-customer experience.
- **Mitigation:** `Subscription.ExpiryDate` drives an automated **status flag** (not deactivation) shown prominently on the Platform Portal dashboard; grace period and suspension are system-computed even though payment confirmation itself is manual.

---

## 7. Functional Requirements

Each requirement has a unique ID, a priority (**M**=Must Have, **S**=Should Have, **C**=Could Have — MoSCoW), and is traceable to the module it belongs to. All "M" items are mandatory for MVP sign-off.

### 7.1 Authentication & Session Management

| ID | Requirement | Priority |
|---|---|---|
| FR-AUTH-01 | Users authenticate via email + password against their resolved tenant (or platform, for vendor users) | M |
| FR-AUTH-02 | System issues short-lived JWT access tokens and longer-lived refresh tokens | M |
| FR-AUTH-03 | Users may enable Multi-Factor Authentication (TOTP-based) | M |
| FR-AUTH-04 | Users can request a password reset via emailed time-limited link | M |
| FR-AUTH-05 | Refresh tokens are revocable; logout invalidates the active refresh token | M |
| FR-AUTH-06 | Failed login attempts beyond a threshold trigger temporary account lockout | M |
| FR-AUTH-07 | A user's session must resolve exactly one tenant context (School) or the platform context — never both | M |
| FR-AUTH-08 | All authentication events (login success, login failure, logout, password reset, MFA challenge) are audit-logged | M |

### 7.2 Platform Portal — Tenant & Subscription Management

| ID | Requirement | Priority |
|---|---|---|
| FR-PLAT-01 | Super Admin can create, update, deactivate Admin and Support Executive accounts | M |
| FR-PLAT-02 | System enforces a maximum of 2 active Super Admin accounts | M |
| FR-PLAT-03 | Admin can onboard a new school: name, subdomain, branding, initial School Admin account | M |
| FR-PLAT-04 | System validates subdomain uniqueness and format at school creation | M |
| FR-PLAT-05 | Admin can configure a school's subscription plan, services, and storage quota | M |
| FR-PLAT-06 | Admin/Super Admin can manually transition a subscription's state (Trial → Active → Suspended → Deactivated) per Section 6.2 | M |
| FR-PLAT-07 | Super Admin can view platform-wide analytics (active schools, plan distribution, storage usage, churned schools) | S |
| FR-PLAT-08 | Super Admin can view the entire platform audit history across all schools | M |
| FR-PLAT-09 | Admin can view audit logs scoped to any individual school | M |
| FR-PLAT-10 | Support Executive can view tickets, view school data (read-only), and view logs, with no billing or config access | M |
| FR-PLAT-11 | Super Admin can activate or deactivate any school, immediately revoking School Portal access for that tenant when deactivated | M |
| FR-PLAT-12 | System tracks storage consumption per school against plan quota and flags schools approaching/exceeding their limit | S |

### 7.3 School Management

| ID | Requirement | Priority |
|---|---|---|
| FR-SCH-01 | School Admin can update school profile information (name, address, contact, logo, theme color) | M |
| FR-SCH-02 | School branding (logo, color) reflects across the School Portal UI for that tenant only | S |
| FR-SCH-03 | School Admin cannot self-activate/deactivate their own school (vendor-controlled only) | M |
| FR-SCH-04 | All school configuration changes are audit-logged with old/new values | M |

### 7.4 Student Management

| ID | Requirement | Priority |
|---|---|---|
| FR-STU-01 | School Admin or Receptionist can register a new student (manual admission model — no public application form in MVP) | M |
| FR-STU-02 | Student profile includes personal details, guardian linkage, documents (Academic placement handled by StudentEnrollment ledger) | M |
| FR-STU-03 | School Admin can promote students in bulk to the next academic year/class | M |
| FR-STU-04 | School Admin/Receptionist can upload and manage student documents (birth certificate, previous transfer certificate, etc.) | S |
| FR-STU-05 | School Admin can deactivate (soft-delete) a student record; record is retained for audit/history, not hard-deleted | M |

| FR-STU-07 | School Admin can manage student medical profiles including conditions, allergies, and emergency contacts | M |

### 7.5 Parent Management

| ID | Requirement | Priority |
|---|---|---|
| FR-PAR-01 | School Admin can create a parent account directly and link it to one or more students | M |
| FR-PAR-02 | School Admin can trigger a parent invitation email containing an account-activation link | M |
| FR-PAR-03 | A single parent account can be linked to multiple students (siblings) within the same school | M |
| FR-PAR-04 | A parent can view performance, attendance, fees, and notifications only for their linked students | M |
| FR-PAR-05 | A parent cannot view any data for students they are not linked to, even within the same school | M |

### 7.6 Teacher Management

| ID | Requirement | Priority |
|---|---|---|
| FR-TCH-01 | School Admin can create, update, and deactivate teacher accounts | M |
| FR-TCH-02 | School Admin can assign one or more subjects and classes to a teacher | M |
| FR-TCH-03 | A teacher can only mark attendance, manage assignments, and enter marks for classes/subjects assigned to them | M |

### 7.7 Class, Section & Academic Year Management

| ID | Requirement | Priority |
|---|---|---|
| FR-CLS-01 | School Admin can define classes (e.g., Grade 1–12) and sections (e.g., A, B, C) per academic year | M |
| FR-CLS-02 | School Admin can define and switch the active academic year | M |
| FR-CLS-03 | Historical academic years and their associated student/class/marks data remain queryable (read-only) after the year closes | S |

### 7.8 Subject Management

| ID | Requirement | Priority |
|---|---|---|
| FR-SUB-01 | School Admin can create, update, deactivate subjects | M |
| FR-SUB-02 | School Admin can assign subjects to classes and to teachers | M |

### 7.9 Attendance Management

| ID | Requirement | Priority |
|---|---|---|
| FR-ATT-01 | Teacher can mark daily attendance (Present/Absent/Late/Excused) per class/section, manually, per session | M |
| FR-ATT-02 | Attendance once submitted for a date can be edited only with a logged reason (audit trail captures original + corrected value) | M |
| FR-ATT-03 | Parent/Student can view attendance history and summary percentage | M |
| FR-ATT-04 | Attendance data model includes a `Source` field defaulting to `Manual`, extensible to `QR`/`RFID`/`Biometric` without schema change | S |

### 7.10 Examination Management

| ID | Requirement | Priority |
|---|---|---|
| FR-EXM-01 | School Admin/Teacher can create exams (name, type, term, class, subject, max marks, weightage) | M |
| FR-EXM-02 | Teacher can enter/update marks for students in exams assigned to their subject | M |
| FR-EXM-03 | System computes results and generates a report card per student per term | M |
| FR-EXM-04 | Parent/Student can view exam results and report cards for their own/linked student only | M |
| FR-EXM-05 | Marks entry changes after initial submission require a logged reason | M |

### 7.11 Fee Management

| ID | Requirement | Priority |
|---|---|---|
| FR-FEE-01 | Accountant can define fee structures per class/academic year (tuition, transport, etc.) | M |
| FR-FEE-02 | Accountant can record fee payments via Cash or UPI (manually recorded, no live gateway) | M |
| FR-FEE-03 | System supports partial payments and installment schedules per student | M |
| FR-FEE-04 | System generates a receipt (PDF) for every recorded payment | M |
| FR-FEE-05 | Parent can view fee due, fee paid, and payment history for their linked student(s) | M |
| FR-FEE-06 | Accountant can generate financial reports (collections by date range, outstanding dues, defaulter list) | S |

### 7.12 Assignment Management

| ID | Requirement | Priority |
|---|---|---|
| FR-ASG-01 | Teacher can create assignments with due date, instructions, and optional attachment, scoped to a class/subject | M |
| FR-ASG-02 | Student can view assignments for their class and mark/track submission status | M |
| FR-ASG-03 | Teacher can view submission status across their class | S |

### 7.13 Leave Management

| ID | Requirement | Priority |
|---|---|---|
| FR-LVE-01 | Teacher/Staff can submit a leave request with date range and reason | M |
| FR-LVE-02 | School Admin can approve or reject leave requests | M |
| FR-LVE-03 | Parent can submit a leave request on behalf of a student; School Admin/Teacher approves | S |

### 7.14 Communication

| ID | Requirement | Priority |
|---|---|---|
| FR-COM-01 | System sends email notifications for key events (fee due, exam result published, leave approved, parent invitation) | M |
| FR-COM-02 | System surfaces in-app notifications within both portals | M |
| FR-COM-03 | Notification dispatch is abstracted behind a provider interface so SMS/WhatsApp providers can be added without changing calling code | S |

### 7.15 Reporting

| ID | Requirement | Priority |
|---|---|---|
| FR-RPT-01 | Users with appropriate permission can export student lists, attendance, marks, and fee reports as PDF, Excel, or CSV | M |
| FR-RPT-02 | All exports respect the same permission and tenant-isolation rules as the underlying data | M |

### 7.16 Audit Logging

| ID | Requirement | Priority |
|---|---|---|
| FR-AUD-01 | Every create/update/delete/login/logout/permission-change action generates an immutable audit log entry | M |
| FR-AUD-02 | Audit logs capture user, role, school, timestamp, action, entity, entity ID, old value, new value, IP address, user agent | M |
| FR-AUD-03 | Audit logs cannot be edited or deleted by any role, including Super Admin, through the application | M |
| FR-AUD-04 | Audit log visibility is scoped per Section 8 (Audit Visibility) of the master specification | M |

### 7.17 Authorization (RBAC/PBAC)

| ID | Requirement | Priority |
|---|---|---|
| FR-RBAC-01 | All UI navigation, menus, pages, widgets, buttons, and actions are driven by permissions, not hardcoded role checks | M |
| FR-RBAC-02 | All API endpoints enforce permission checks server-side, independent of frontend enforcement | M |
| FR-RBAC-03 | Predefined roles (Super Admin, Admin, Support Executive, School Admin, Teacher, Parent, Student, Accountant, Receptionist) ship with a default permission set | M |
| FR-RBAC-04 | Permission model is structured as `Resource.Action` (e.g., `Student.View`, `Student.Create`) to support future custom roles without schema redesign | M |

---

## 8. Non-Functional Requirements

| ID | Category | Requirement |
|---|---|---|
| NFR-01 | **Tenant Isolation** | No query, API response, export, or report may return data belonging to a school other than the requesting user's resolved tenant. This is the single highest-priority NFR in the system. |
| NFR-02 | **Security** | All traffic over HTTPS/TLS. Passwords hashed with a modern adaptive algorithm (e.g., bcrypt/Argon2). JWTs signed and short-lived. Refresh tokens stored securely and revocable. |
| NFR-03 | **Security** | MFA available for all roles; mandatory for Super Admin and Admin roles. |
| NFR-04 | **Availability** | Target 99% uptime during MVP phase (free-tier-friendly hosting accepted tradeoff); document explicitly that this is below typical SaaS SLA and will improve post-AWS migration. |
| NFR-05 | **Performance** | Core list/search pages (students, attendance, fees) return within 2 seconds under expected MVP load (<100 schools, <500 concurrent users). |
| NFR-06 | **Scalability** | Shared-schema multi-tenant design must scale to at least 1,000 schools without a re-architecture; schema and indexing strategy must account for this from day one (see 04-Database-Design). |
| NFR-07 | **Auditability** | 100% of state-changing actions are logged; audit log write must not be skippable by any code path that mutates business data (enforced architecturally, not by convention — see 08-Audit-Logging-Design). |
| NFR-08 | **Data Retention** | Soft-delete strategy applied to all business entities; no hard deletes of academic, financial, or audit records in MVP. |
| NFR-09 | **Usability** | School Portal must be usable by non-technical staff (receptionists, accountants) with minimal training; permission-driven navigation reduces UI clutter per role. |
| NFR-10 | **Portability** | All backend APIs are stateless, versioned, and consumable by a future mobile client without modification to core business logic. |
| NFR-11 | **Maintainability** | Backend follows Clean Architecture to isolate business rules from frameworks/infrastructure, enabling a solo developer (with AI assistance) to safely extend the system. |
| NFR-12 | **Cost** | MVP infrastructure must run within free-tier or near-free-tier hosting limits; any paid dependency must be justified against direct business value. |
| NFR-13 | **Compliance Readiness** | Data model and audit design must be adaptable to applicable Indian data protection requirements as they evolve, even though full legal compliance review is out of scope for MVP. |
| NFR-14 | **Browser Support** | Latest two versions of Chrome, Edge, Firefox, Safari on desktop; responsive layout for tablet use by teachers. |

---

## 9. Deferred but Architected

These items are **not built** in MVP but **must not be architecturally precluded**:

| Feature | Architectural Hook Reserved |
|---|---|
| Payment Gateway | `Subscription.PaymentReference`, `FeePayment.GatewayTransactionId` fields nullable in schema |
| SMS / WhatsApp | Notification dispatch behind a provider interface (Strategy pattern) |
| Biometric/RFID/QR Attendance | `Attendance.Source` enum field |
| AI Assistant / RAG / Predictions | Read-only reporting/audit data designed to be exportable to a future analytics store without redesign |
| Custom Role Builder | Permission model is `Resource.Action` granular from day one; only the self-service role-creation UI is missing |
| Native Mobile Apps | REST API versioning (`/api/v1/...`) and stateless JWT auth from day one |

---

## 10. Assumptions (Global)

1. English-only UI is acceptable for the first cohort of schools.
2. Schools operate on a single academic year structure (no mid-year multi-curriculum tracks) for MVP.
3. One school = one subdomain = one tenant; no school spans multiple subdomains.
4. Vendor staff (Admin/Support) are trusted internal actors; the threat model focuses on tenant-to-tenant isolation, not internal vendor misuse (though audit logging covers this regardless).
5. "Solo developer, AI-assisted" implies iterative delivery; this BRD will be revisited and versioned as real customer feedback arrives during/after Phase 2–3 of the roadmap.
6. Storage quota enforcement (soft warning vs. hard block) will default to soft warning + manual vendor follow-up in MVP, not automatic upload blocking, to avoid disrupting school operations over a billing technicality.

---

## 11. Constraints

| Constraint | Source |
|---|---|
| Solo developer, 20–25 hrs/week | Drives roadmap pacing and MVP scope cuts (Section 4.2) |
| Free-tier-friendly deployment | Drives hosting/infra choices in 09-Deployment-DevOps |
| No payment gateway in MVP | Business decision, Section 6.2 |
| Web-only MVP | Product directive |
| Manual subscription verification | Business decision, Section 6.2 |

---

## 12. Success Metrics

### 12.1 Business Metrics

| Metric | Target (first 6 months post-launch) |
|---|---|
| Schools onboarded | 10–20 paying schools |
| Trial-to-paid conversion rate | ≥ 25% |
| Monthly churn rate | < 5% |
| Average additional services purchased per school | ≥ 1 |

### 12.2 Product / Technical Metrics

| Metric | Target |
|---|---|
| Cross-tenant data leakage incidents | 0 (hard requirement, not a target — any incident is a P0) |
| Audit log coverage of state-changing actions | 100% |
| Core page load time (P95) | < 2s under MVP load |
| Uptime (MVP phase) | ≥ 99% |
| Critical bug escape rate to production | < 2 per release cycle |

---

## 13. Risks (Business-Level Summary)

> A fully detailed Risk Register with Impact/Probability/Mitigation/Owner per risk is maintained in **10-Roadmap-Tracker.md**. This section lists only the top business-level risks that shaped scope decisions in this BRD.

| Risk | Why it matters at the BRD level |
|---|---|
| Tenant data isolation failure | Existential risk for a multi-tenant education product; drove NFR-01's priority and the shared-schema-with-mandatory-SchoolId design decision |
| Manual subscription tracking causes revenue leakage or customer churn | Drove the system-computed grace-period/suspension flagging in Section 6.2, even though activation itself stays manual |
| Solo-developer bandwidth vs. 10-document scope | Drove the decision to defer Payment Gateway, SMS/WhatsApp, AI, and Custom Roles explicitly rather than build them shallow |
| School staff (non-technical) unable to use the system | Drove NFR-09 and the permission-driven navigation requirement (FR-RBAC-01) to reduce per-role UI complexity |

---

## 14. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial BRD drafted from master specification |
| 1.1 | 2026-07-07 | Pulled Student Medical Management from v1.2 into MVP |

---

## 15. Sign-Off Checklist (for solo founder self-review before proceeding to HLD)

- [ ] All modules from the master spec have corresponding FR-xxx entries
- [ ] Every deferred feature has an explicit architectural hook noted (Section 9)
- [ ] All NFRs are testable/measurable, not vague
- [ ] Subscription lifecycle matches the business model pricing table exactly
- [ ] Scope boundary (4.1/4.2) is unambiguous enough to prevent scope creep during HLD/LLD


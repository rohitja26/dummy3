# API Design Document
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 03-LLD, 05-RBAC-Permissions, 06-Frontend
**Referenced By:** None

---

## 1. REST API Standards

### 1.1 Base URL & Versioning

```
https://{subdomain}.smsplatform.com/api/v1/...
```

- All endpoints are prefixed with `/api/v1/`.
- Version is in the URL path. When a breaking change requires `v2`, `v1` endpoints remain operational for a documented deprecation window (minimum 3 months post-v2 GA).
- The subdomain in the base URL is what drives tenant resolution (HLD Section 6.2) — the API server never needs an explicit `?schoolId=` parameter for School Portal calls; the tenant is already resolved from the `Host` header.
- Platform Portal calls originate from `admin.smsplatform.com` and hit the same API binary; the resolved tenant is `Platform` context for those requests.

### 1.2 HTTP Method Convention

| Method | Semantics |
|---|---|
| `GET` | Read — never mutates state, safe to cache |
| `POST` | Create a resource or trigger an action (promote, invite, generate) |
| `PUT` | Full update of an existing resource |
| `PATCH` | Partial update (e.g., attendance correction, marks revision) |
| `DELETE` | Soft-deactivate a resource (never a hard delete, per DB Design Section 6) |

### 1.3 URL Structure Conventions

```
/api/v1/{resource}                  # collection
/api/v1/{resource}/{id}             # single resource
/api/v1/{resource}/{id}/{sub}       # sub-resource
/api/v1/{resource}/{id}/actions/{action}  # actions that don't map to CRUD
```

Examples:
```
GET    /api/v1/students                         list
POST   /api/v1/students                         create
GET    /api/v1/students/{id}                    get one
PUT    /api/v1/students/{id}                    update
DELETE /api/v1/students/{id}                    deactivate
POST   /api/v1/students/promote                 bulk promote (action)
GET    /api/v1/students/{id}/report-cards       sub-resource
POST   /api/v1/fee-installments/{id}/payments   create payment on installment
```

### 1.4 Standard Response Envelope

**Success (single resource):**
```json
{
  "data": { ... },
  "meta": null
}
```

**Success (collection):**
```json
{
  "data": [ ... ],
  "meta": {
    "page": 1,
    "pageSize": 20,
    "totalCount": 143,
    "totalPages": 8
  }
}
```

**Error:**
```json
{
  "error": {
    "type": "Validation",
    "message": "One or more validation errors occurred.",
    "errors": {
      "admissionNumber": ["Admission number already exists for this school."],
      "sectionId": ["Section not found."]
    }
  }
}
```

### 1.5 HTTP Status Code Standards

| Status | When used |
|---|---|
| `200 OK` | Successful GET, PUT, PATCH |
| `201 Created` | Successful POST creating a resource; `Location` header points to the new resource |
| `204 No Content` | Successful DELETE (soft-deactivate) |
| `400 Bad Request` | Request body failed schema validation (missing required fields, wrong types) |
| `401 Unauthorized` | No valid JWT, or JWT expired and refresh failed |
| `403 Forbidden` | Valid JWT, but caller lacks the required permission |
| `404 Not Found` | Resource not found **within the caller's tenant scope** |
| `409 Conflict` | RowVersion concurrency conflict (LLD Section 7.1), or duplicate unique value |
| `422 Unprocessable Entity` | Business rule violation (e.g., student has unpaid fees, cannot graduate) |
| `429 Too Many Requests` | Rate limit exceeded (login endpoint) |
| `500 Internal Server Error` | Unexpected server fault (never exposes stack traces in production) |

### 1.6 Pagination (all list endpoints)

Query parameters: `?page=1&pageSize=20`

Defaults: `page=1`, `pageSize=20`. Maximum `pageSize=100`. Requests exceeding maximum are clamped, not rejected.

### 1.7 Filtering & Sorting

```
?search=john                 # fuzzy name/email/admission search
?status=1                    # filter by status code
?sectionId={uuid}            # filter by section
?fromDate=2026-06-01         # date range
?toDate=2026-06-30
?sortBy=lastName&sortDir=asc # default sort: createdAt DESC
```

### 1.8 Date & Time

All timestamps are ISO 8601 in UTC: `2026-06-21T10:30:00Z`. Date-only fields (attendance date, due date) use `YYYY-MM-DD`. The frontend converts to the school's local timezone for display only; the API always speaks UTC.

---

## 2. Authentication Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `POST` | `/api/v1/auth/login` | — (public) | Email + password login, returns tokens or MFA challenge |
| `POST` | `/api/v1/auth/mfa/verify` | — (public) | Submit TOTP code to complete MFA |
| `POST` | `/api/v1/auth/refresh` | — (cookie) | Silently refresh access token using httpOnly refresh cookie |
| `POST` | `/api/v1/auth/logout` | Authenticated | Revoke refresh token |
| `GET` | `/api/v1/auth/me` | Authenticated | Current user profile + permissions list |
| `POST` | `/api/v1/auth/forgot-password` | — (public) | Trigger password reset email |
| `POST` | `/api/v1/auth/reset-password` | — (public) | Complete password reset using emailed token |
| `POST` | `/api/v1/auth/mfa/setup` | Authenticated | Begin TOTP MFA setup (returns QR code seed) |
| `POST` | `/api/v1/auth/mfa/enable` | Authenticated | Confirm and enable MFA with verified TOTP code |
| `POST` | `/api/v1/auth/mfa/disable` | Authenticated | Disable MFA (requires current TOTP) |
| `POST` | `/api/v1/auth/activate` | — (public) | Activate parent/student account via invitation token |

### 2.1 POST /api/v1/auth/login

**Request:**
```json
{ "email": "admin@greenvalley.com", "password": "..." }
```

**Response (no MFA):** `200`
```json
{
  "data": {
    "accessToken": "eyJ...",
    "mfaRequired": false,
    "user": { "id": "...", "email": "...", "role": "SchoolAdmin", "tenantType": "school", "schoolId": "..." }
  }
}
```

**Response (MFA required):** `200`
```json
{
  "data": {
    "accessToken": null,
    "mfaRequired": true,
    "mfaSessionToken": "short-lived-opaque-token"
  }
}
```

**Response (invalid credentials):** `401`
```json
{ "error": { "type": "Unauthorized", "message": "Invalid email or password." } }
```

The `refreshToken` is never returned in the body — it is set as an `httpOnly; Secure; SameSite=Strict` cookie by the backend on this response.

### 2.2 GET /api/v1/auth/me

**Response:** `200`
```json
{
  "data": {
    "id": "...", "email": "...", "role": "Teacher", "tenantType": "school",
    "schoolId": "...", "schoolName": "Green Valley School",
    "logoUrl": "...", "themeColor": "#2e7d32",
    "permissions": ["Attendance.Mark", "Attendance.Correct", "Exam.EnterMarks", "..."]
  }
}
```

This is the endpoint the frontend calls immediately after login to populate the Redux `authSlice` and `tenantSlice`.

---

## 3. Platform Portal Endpoints

### 3.1 Schools

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/platform/schools` | `Platform.OnboardSchool` | List all schools with subscription status |
| `POST` | `/api/v1/platform/schools` | `Platform.OnboardSchool` | Onboard new school + initial School Admin |
| `GET` | `/api/v1/platform/schools/{id}` | `Platform.UpdateSchool` | Get school detail |
| `PUT` | `/api/v1/platform/schools/{id}` | `Platform.UpdateSchool` | Update school profile |
| `POST` | `/api/v1/platform/schools/{id}/actions/activate` | `Platform.ActivateSchool` | Activate school |
| `POST` | `/api/v1/platform/schools/{id}/actions/deactivate` | `Platform.DeactivateSchool` | Deactivate school |

**POST /api/v1/platform/schools — Request:**
```json
{
  "name": "Green Valley School",
  "subdomain": "greenvalley",
  "address": "...", "phone": "...", "email": "...",
  "planType": 1,
  "serviceIds": ["uuid1", "uuid2"],
  "schoolAdminEmail": "admin@greenvalley.com",
  "schoolAdminName": "Rajesh Kumar"
}
```

### 3.2 Subscriptions

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/platform/schools/{id}/subscription` | `Platform.ManageSubscriptions` | Get subscription detail |
| `PUT` | `/api/v1/platform/schools/{id}/subscription` | `Platform.ManageSubscriptions` | Update plan/expiry/quota |
| `POST` | `/api/v1/platform/schools/{id}/subscription/actions/transition` | `Platform.ManageSubscriptions` | State transition with reason |
| `GET` | `/api/v1/platform/schools/{id}/subscription/services` | `Platform.ManageServices` | Get subscribed services |
| `POST` | `/api/v1/platform/schools/{id}/subscription/services` | `Platform.ManageServices` | Add service |
| `DELETE` | `/api/v1/platform/schools/{id}/subscription/services/{serviceId}` | `Platform.ManageServices` | Remove service |

### 3.3 Platform Users

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/platform/users` | `Platform.ManageAdmins` | List platform users |
| `POST` | `/api/v1/platform/users` | `Platform.ManageAdmins` | Create Admin or Support Executive |
| `PUT` | `/api/v1/platform/users/{id}` | `Platform.ManageAdmins` | Update platform user |
| `DELETE` | `/api/v1/platform/users/{id}` | `Platform.ManageAdmins` | Deactivate platform user |

### 3.4 Platform Analytics

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/platform/analytics/overview` | `Platform.ViewAnalytics` | Active schools, plan distribution, churned, storage |

---

## 4. School Management Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/school/profile` | `School.ViewProfile` | Get current school profile + branding |
| `PUT` | `/api/v1/school/profile` | `School.UpdateProfile` | Update profile |
| `PUT` | `/api/v1/school/branding` | `School.UpdateBranding` | Update logo + theme color |

---

## 5. Academic Structure Endpoints

### 5.1 Academic Years

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/academic-years` | `AcademicYear.View` | List academic years |
| `POST` | `/api/v1/academic-years` | `AcademicYear.Manage` | Create academic year |
| `PUT` | `/api/v1/academic-years/{id}` | `AcademicYear.Manage` | Update |
| `POST` | `/api/v1/academic-years/{id}/actions/set-active` | `AcademicYear.Manage` | Set as active year |

### 5.2 Classes & Sections

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/classrooms` | `ClassRoom.View` | List classes (optionally filtered by ?academicYearId) |
| `POST` | `/api/v1/classrooms` | `ClassRoom.Manage` | Create class |
| `PUT` | `/api/v1/classrooms/{id}` | `ClassRoom.Manage` | Update class |
| `DELETE` | `/api/v1/classrooms/{id}` | `ClassRoom.Manage` | Archive class |
| `GET` | `/api/v1/classrooms/{id}/sections` | `ClassRoom.View` | List sections in a class |
| `POST` | `/api/v1/classrooms/{id}/sections` | `ClassRoom.Manage` | Add section |
| `PUT` | `/api/v1/classrooms/{id}/sections/{sectionId}` | `ClassRoom.Manage` | Update section |

### 5.3 Subjects

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/subjects` | `Subject.View` | List subjects |
| `POST` | `/api/v1/subjects` | `Subject.Manage` | Create subject |
| `PUT` | `/api/v1/subjects/{id}` | `Subject.Manage` | Update |
| `DELETE` | `/api/v1/subjects/{id}` | `Subject.Manage` | Deactivate |
| `POST` | `/api/v1/classrooms/{id}/subjects` | `Subject.Manage` | Assign subject to class |
| `DELETE` | `/api/v1/classrooms/{id}/subjects/{subjectId}` | `Subject.Manage` | Remove subject from class |

---

## 6. People Endpoints

### 6.1 Students

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/students` | `Student.View` | List students (paginated, filterable) |
| `POST` | `/api/v1/students` | `Student.Create` | Register student |
| `GET` | `/api/v1/students/{id}` | `Student.View` | Get student profile |
| `PUT` | `/api/v1/students/{id}` | `Student.Update` | Update profile |
| `DELETE` | `/api/v1/students/{id}` | `Student.Deactivate` | Soft-deactivate |
| `POST` | `/api/v1/students/promote` | `Student.Promote` | Bulk promotion |
| `GET` | `/api/v1/students/me` | `Student.ViewOwn` | Student's own profile |
| `GET` | `/api/v1/students/{id}/documents` | `Student.ManageDocuments` | List documents |
| `POST` | `/api/v1/students/{id}/documents` | `Student.ManageDocuments` | Upload document |
| `DELETE` | `/api/v1/students/{id}/documents/{docId}` | `Student.ManageDocuments` | Remove document |

**POST /api/v1/students — Request:**
```json
{
  "firstName": "Arjun", "lastName": "Sharma",
  "dateOfBirth": "2010-08-15", "gender": 1,
  "admissionNumber": "GV-2026-0042",
  "admissionDate": "2026-06-01",
  "sectionId": "...", "academicYearId": "..."
}
```

**POST /api/v1/students/promote — Request:**
```json
{
  "studentIds": ["uuid1", "uuid2"],
  "newSectionId": "...",
  "newAcademicYearId": "..."
}
```

### 6.2 Parents

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/parents` | `Parent.View` | List parents |
| `POST` | `/api/v1/parents` | `Parent.Create` | Create parent + link to students |
| `PUT` | `/api/v1/parents/{id}` | `Parent.Update` | Update parent |
| `POST` | `/api/v1/parents/invite` | `Parent.Invite` | Send invitation email |
| `GET` | `/api/v1/parents/me/students` | `Parent.ViewLinkedStudents` | Parent's own linked students |

### 6.3 Teachers

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/teachers` | `Teacher.View` | List teachers |
| `POST` | `/api/v1/teachers` | `Teacher.Create` | Create teacher |
| `PUT` | `/api/v1/teachers/{id}` | `Teacher.Update` | Update |
| `DELETE` | `/api/v1/teachers/{id}` | `Teacher.Deactivate` | Deactivate |
| `GET` | `/api/v1/teachers/{id}/assignments` | `Teacher.View` | Subject assignments for a teacher |
| `POST` | `/api/v1/teachers/{id}/assignments` | `Teacher.AssignSubject` | Add subject/class assignment |
| `DELETE` | `/api/v1/teachers/{id}/assignments/{assignmentId}` | `Teacher.AssignSubject` | Remove assignment |

### 6.4 School Users (generic user management within school)

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/users` | `User.View` | List all school users |
| `POST` | `/api/v1/users` | `User.Create` | Create Accountant/Receptionist accounts |
| `PUT` | `/api/v1/users/{id}` | `User.Update` | Update |
| `DELETE` | `/api/v1/users/{id}` | `User.Deactivate` | Deactivate |
| `PUT` | `/api/v1/users/{id}/role` | `User.AssignRole` | Change user role |

---

## 7. Attendance Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `POST` | `/api/v1/attendance/bulk` | `Attendance.Mark` | Mark attendance for a section on a date |
| `GET` | `/api/v1/attendance` | `Attendance.ViewClass` | List attendance (filter by sectionId, date range) |
| `GET` | `/api/v1/attendance/me` | `Attendance.ViewOwn` | Student's own attendance |
| `GET` | `/api/v1/attendance/linked` | `Attendance.ViewLinked` | Parent's linked students' attendance |
| `GET` | `/api/v1/attendance/summary` | `Attendance.ViewClass` | Summary % per student (for report) |
| `PATCH` | `/api/v1/attendance/{id}` | `Attendance.Correct` | Correct attendance with reason |

**POST /api/v1/attendance/bulk — Request:**
```json
{
  "sectionId": "...",
  "date": "2026-06-21",
  "records": [
    { "studentId": "...", "status": 1 },
    { "studentId": "...", "status": 2 },
    { "studentId": "...", "status": 3 }
  ]
}
```

**PATCH /api/v1/attendance/{id} — Request:**
```json
{ "status": 4, "reason": "Student had documented medical appointment" }
```

---

## 8. Examination Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/exams` | `Exam.View` | List exams (filter by classRoomId, type) |
| `POST` | `/api/v1/exams` | `Exam.Create` | Create exam with subjects |
| `PUT` | `/api/v1/exams/{id}` | `Exam.Update` | Update exam |
| `GET` | `/api/v1/exams/{id}/subjects` | `Exam.View` | List exam subjects with maxMarks |
| `POST` | `/api/v1/exams/{id}/marks` | `Exam.EnterMarks` | Enter/update marks for a subject |
| `PATCH` | `/api/v1/marks/{id}` | `Exam.ReviseMarks` | Revise marks with reason |
| `GET` | `/api/v1/exams/{id}/results` | `Exam.ViewResults` | Get results for an exam (class view) |
| `GET` | `/api/v1/students/{id}/results` | `Exam.ViewResults` | All results for a student |
| `GET` | `/api/v1/students/me/results` | `Exam.ViewOwnResults` | Student's own results |
| `GET` | `/api/v1/parents/me/students/{studentId}/results` | `Exam.ViewLinkedResults` | Parent view |
| `POST` | `/api/v1/students/{id}/report-cards/generate` | `Exam.GenerateReportCard` | Generate report card |
| `POST` | `/api/v1/classrooms/{id}/report-cards/generate-bulk` | `Exam.GenerateReportCard` | Bulk generation (async job) |
| `GET` | `/api/v1/students/{id}/report-cards` | `Exam.ViewReportCard` | List report cards |
| `GET` | `/api/v1/students/me/report-cards` | `Exam.ViewOwnReportCard` | Student's own |

**POST /api/v1/exams/{id}/marks — Request:**
```json
{
  "examSubjectId": "...",
  "marks": [
    { "studentId": "...", "obtainedMarks": 87.5 },
    { "studentId": "...", "obtainedMarks": 72.0 }
  ]
}
```

**PATCH /api/v1/marks/{id} — Request:**
```json
{ "obtainedMarks": 88.5, "reason": "Transcription error on original entry — checked against physical answer sheet" }
```

---

## 9. Fee Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/fee-structures` | `Fee.ViewStructure` | List fee structures |
| `POST` | `/api/v1/fee-structures` | `Fee.ManageStructure` | Define fee structure |
| `PUT` | `/api/v1/fee-structures/{id}` | `Fee.ManageStructure` | Update |
| `POST` | `/api/v1/fee-structures/{id}/actions/generate-installments` | `Fee.ManageStructure` | Generate installments for all students in class |
| `GET` | `/api/v1/students/{id}/fee-installments` | `Fee.ViewInstallments` | Installments for a student |
| `GET` | `/api/v1/parents/me/students/{studentId}/fee-installments` | `Fee.ViewLinkedFees` | Parent view |
| `POST` | `/api/v1/fee-installments/{id}/payments` | `Fee.RecordPayment` | Record payment |
| `GET` | `/api/v1/fee-installments/{id}/payments` | `Fee.ViewPaymentHistory` | Payment history for installment |
| `GET` | `/api/v1/fee-payments/{id}/receipt` | `Fee.ViewPaymentHistory` | Download receipt PDF |
| `GET` | `/api/v1/reports/fees/collections` | `Fee.ViewReports` | Collections report (date range) |
| `GET` | `/api/v1/reports/fees/defaulters` | `Fee.ViewReports` | Defaulter list |
| `GET` | `/api/v1/reports/fees/collections/export` | `Fee.ExportReports` | Export as PDF/Excel/CSV |

**POST /api/v1/fee-installments/{id}/payments — Request:**
```json
{ "amount": 5000.00, "mode": 2, "paidAt": "2026-06-21T11:30:00Z" }
```

**Response `201`:**
```json
{
  "data": {
    "paymentId": "...", "receiptId": "...", "receiptNumber": "GV-2026-0089",
    "receiptUrl": "/api/v1/fee-payments/{paymentId}/receipt"
  }
}
```

---

## 10. Assignment & Leave Endpoints

### 10.1 Assignments

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/assignments` | `Assignment.ViewClass` | List assignments (filter by classRoomId, subjectId) |
| `POST` | `/api/v1/assignments` | `Assignment.Create` | Create assignment |
| `PUT` | `/api/v1/assignments/{id}` | `Assignment.Update` | Update |
| `GET` | `/api/v1/assignments/me` | `Assignment.ViewOwn` | Student's own assignments |
| `GET` | `/api/v1/assignments/{id}/submissions` | `Assignment.TrackSubmissions` | View submission status |
| `POST` | `/api/v1/assignments/{id}/submissions/me` | `Assignment.ViewOwn` | Student marks own as submitted |

### 10.2 Leave Requests

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/leave-requests` | `Leave.View` | All leave requests in school |
| `POST` | `/api/v1/leave-requests` | `Leave.Request` | Submit leave request |
| `GET` | `/api/v1/leave-requests/me` | `Leave.ViewOwn` | Own requests |
| `POST` | `/api/v1/leave-requests/{id}/actions/approve` | `Leave.Approve` | Approve |
| `POST` | `/api/v1/leave-requests/{id}/actions/reject` | `Leave.Approve` | Reject with reason |

---

## 11. Communication & Notification Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/notifications` | `Notification.View` | Get own notifications (paginated) |
| `GET` | `/api/v1/notifications/unread-count` | `Notification.View` | Count of unread notifications |
| `POST` | `/api/v1/notifications/{id}/actions/mark-read` | `Notification.View` | Mark as read |
| `POST` | `/api/v1/notifications/actions/mark-all-read` | `Notification.View` | Mark all as read |

---

## 12. Reporting Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/reports/students` | `Report.ViewStudentList` | Student list report |
| `GET` | `/api/v1/reports/students/export` | `Report.ViewStudentList` | Export as PDF/Excel/CSV |
| `GET` | `/api/v1/reports/attendance` | `Report.ViewAttendance` | Attendance summary report |
| `GET` | `/api/v1/reports/attendance/export` | `Report.ViewAttendance` | Export |
| `GET` | `/api/v1/reports/exams` | `Report.ViewExam` | Exam performance report |
| `GET` | `/api/v1/reports/exams/export` | `Report.ViewExam` | Export |

**Export query parameters:** `?format=pdf` | `?format=excel` | `?format=csv`

All export endpoints return:
- `Content-Type: application/pdf` / `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet` / `text/csv`
- `Content-Disposition: attachment; filename="students-2026-06-21.pdf"`

---

## 13. Audit Endpoints

| Method | Path | Permission | Description |
|---|---|---|---|
| `GET` | `/api/v1/audit-logs` | `Audit.ViewSchool` | School's own audit logs (school portal) |
| `GET` | `/api/v1/platform/audit-logs` | `Audit.ViewAll` | All platform audit logs |
| `GET` | `/api/v1/platform/schools/{id}/audit-logs` | `Audit.ViewAnySchool` | A specific school's audit logs (platform portal) |

**GET /api/v1/audit-logs — Query Parameters:**
```
?page=1&pageSize=20
&fromDate=2026-06-01&toDate=2026-06-30
&userId={uuid}          # filter by actor
&entityName=Student     # filter by entity type
&entityId={uuid}        # filter by specific record
&action=Student.Create  # filter by action
```

---

## 14. Error Standards

### 14.1 Error Type Catalogue

| Type | HTTP Status | Meaning |
|---|---|---|
| `Validation` | 400 | Input failed structural/business validation; `errors` map contains per-field messages |
| `Unauthorized` | 401 | Missing or invalid authentication |
| `Forbidden` | 403 | Authenticated but permission denied |
| `NotFound` | 404 | Resource not found within caller's tenant scope |
| `Conflict` | 409 | RowVersion concurrency mismatch, or unique constraint violation |
| `BusinessRule` | 422 | Request is structurally valid but violates a business rule (e.g., cannot promote student with unpaid fees) |
| `Server` | 500 | Unexpected server error — client should show generic message; body contains correlation ID for log lookup |

### 14.2 Validation Error Shape

```json
{
  "error": {
    "type": "Validation",
    "message": "One or more validation errors occurred.",
    "errors": {
      "admissionNumber": ["Admission number 'GV-2026-0042' already exists for this school."],
      "dateOfBirth": ["Student must be at least 3 years old."]
    }
  }
}
```

### 14.3 Server Error Shape (production — no stack trace)

```json
{
  "error": {
    "type": "Server",
    "message": "An unexpected error occurred.",
    "correlationId": "8f3a2c1e-..."
  }
}
```

---

## 15. Request/Response Models (Key Examples)

### CreateStudentRequest
```typescript
interface CreateStudentRequest {
  firstName: string;         // required, max 100
  lastName: string;          // required, max 100
  dateOfBirth: string;       // required, 'YYYY-MM-DD'
  gender?: 1 | 2 | 3;
  admissionNumber: string;   // required, max 50; unique per school
  admissionDate: string;     // required, 'YYYY-MM-DD'
  sectionId: string;         // required, UUID
  academicYearId: string;    // required, UUID
}
```

### StudentResponse
```typescript
interface StudentResponse {
  id: string;
  schoolId: string;
  firstName: string;
  lastName: string;
  fullName: string;           // computed: firstName + ' ' + lastName
  dateOfBirth: string;
  gender: number | null;
  admissionNumber: string;
  admissionDate: string;
  section: { id: string; name: string; classRoomName: string };
  academicYear: { id: string; label: string };
  status: number;
  statusLabel: string;        // "Active" | "Promoted" | "Graduated" | "Withdrawn" | "Inactive"
  parentCount: number;
  createdAt: string;
}
```

### RecordPaymentRequest
```typescript
interface RecordPaymentRequest {
  amount: number;             // required, > 0, <= (amountDue - amountPaid)
  mode: 1 | 2;               // 1=Cash, 2=UPI
  paidAt: string;             // ISO 8601 datetime
}
```

### MarksBulkRequest
```typescript
interface MarksBulkRequest {
  examSubjectId: string;
  marks: Array<{
    studentId: string;
    obtainedMarks: number;    // 0 to maxMarks (validated against ExamSubject.MaxMarks)
  }>;
}
```

---

## 16. Security Standards

- All endpoints require `Authorization: Bearer {token}` except the four public auth endpoints.
- Permission is enforced in the MediatR pipeline (LLD Section 2.2), not in controller attributes.
- Rate limiting on `POST /api/v1/auth/login`: 10 attempts per IP per minute; 5 attempts per email per 15 minutes (whichever triggers first).
- All request bodies are validated through FluentValidation before hitting a handler — the 400 response is generated by the `ValidationBehavior` pipeline step.
- No endpoint ever returns data belonging to a different `SchoolId` than the caller's resolved tenant (enforced by EF Core Global Query Filter, HLD Section 6.3).
- `GET` requests that return an empty set (e.g., no students in a school) return `200 { data: [], meta: { totalCount: 0 } }` — not `404`. `404` is reserved for a specific resource that doesn't exist, not an empty collection.

---

## 17. API Design Risks

| Risk | Mitigation |
|---|---|
| Endpoint added without a permission attribute on its Command causes unauthorized public access | Architecture test (09-Deployment-DevOps CI) asserts every `ICommand`/`IQuery` carries `[RequiresPermission]` before deployment |
| Bulk mark-entry endpoint (up to a class of 60 students) times out on free-tier | Handler processes marks in a single `AddRange()` EF Core call inside one transaction, not a per-student loop; free-tier acceptable given < 100 concurrent such calls |
| Export endpoints (PDF/Excel/CSV) block request threads on CPU-intensive rendering | Large exports (> 100 students) are dispatched to background job and polled via `GET /api/v1/jobs/{jobId}/status` (job polling pattern), detail defined in 09-Deployment-DevOps |

---

## 18. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial API Design Document |

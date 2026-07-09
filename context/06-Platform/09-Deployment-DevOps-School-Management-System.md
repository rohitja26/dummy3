# Deployment & DevOps Design
## Multi-Tenant School Management System (SMS) SaaS Platform

**Status:** Draft for Review
**Version:** 1.0
**Owner:** Solo Founder / Architect
**Last Updated:** 2026-06-28
**Depends On:** 01-BRD, 02-HLD, 05-RBAC-Permissions, 07-API-Design, 08-Audit-Logging-Design
**Referenced By:** None

---

## 1. Environment Strategy

### 1.1 Environments

| Environment | Purpose | Hosting | Data |
|---|---|---|---|
| **Local** | Developer machine, full stack | Docker Compose (API + SQL Server) | Seed data only |
| **Development** | Integration testing, AI-assisted code review | Azure Free Tier (auto-deploy from `develop` branch) | Anonymized seed data |
| **Staging** | Pre-release validation, cross-tenant isolation tests | Azure Free/Basic Tier (manual deploy gate) | Anonymized production-like data |
| **Production** | Live tenant traffic | Azure Free/Basic Tier (MVP) → AWS (scale) | Real tenant data |

### 1.2 Branch Strategy

```
main          →  production  (manual promotion gate)
staging       →  staging     (auto on merge)
develop       →  development (auto on PR merge)
feature/*     →  local only  (PR targets develop)
hotfix/*      →  main via fast-path (emergency only)
```

---

## 2. Current Infrastructure — Azure Free-Tier MVP

```mermaid
flowchart TB
    subgraph DNS["Cloudflare (Free)"]
        CF_DNS["Wildcard DNS: *.smsplatform.com → Azure"]
        CF_TLS["TLS Termination + WAF (Free tier)"]
    end

    subgraph AzureFE["Azure Static Web Apps (Free Tier)"]
        SPA["React SPA Bundle<br/>(Vite build artifact)"]
    end

    subgraph AzureBE["Azure App Service (Free/B1 Tier)"]
        API["ASP.NET Core Web API<br/>(+ Hosted Service background jobs)"]
    end

    subgraph AzureDB["Azure SQL Database (Free 32 GB offer)"]
        DB[("SMS_PROD<br/>Shared Schema")]
    end

    subgraph AzureStorage["App Service File System (MVP)"]
        FILES["Student docs, PDFs<br/>(max 1 GB App Service ephemeral)"]
    end

    SENDGRID["SendGrid (Free: 100 emails/day)"]
    GITHUB["GitHub Actions (Free tier CI/CD)"]

    DNS --> AzureFE
    DNS --> AzureBE
    AzureBE --> AzureDB
    AzureBE --> AzureStorage
    AzureBE --> SENDGRID
    GITHUB -->|"deploy artifact"| AzureFE
    GITHUB -->|"deploy artifact"| AzureBE
```

### 2.1 Known Limitations (accepted per BRD NFR-04/12)

| Limitation | Impact | Accepted Until |
|---|---|---|
| App Service Free tier: 60 min/day CPU cap | API may throttle under unexpected load spike | AWS migration |
| App Service ephemeral file system | Uploaded files (student docs, PDFs) lost on instance restart | Add Azure Blob Storage at Basic tier (cost ~₹400/month) before first paying school onboards |
| Azure SQL Free 32 GB | Sufficient for <50 schools; nears limit ~80 schools | Upgrade to S0 tier (~₹450/month) when approaching 25 GB |
| SendGrid 100 emails/day free | Blocks parent invitation campaigns for >100 invitations/day | Upgrade to Essentials plan (~₹1,000/month) when >2 schools active |
| No horizontal scaling | Single API instance; no Redis for distributed cache | AWS ECS + ElastiCache at scale |

### 2.2 File Storage Action Item

**Before the first paying school is onboarded:** replace the App Service ephemeral disk with Azure Blob Storage:

```csharp
// Infrastructure/FileStorage/AzureBlobFileStorageService.cs
// Implements IFileStorageService (Section 8.2 of HLD — already behind interface)
// Zero application-layer code changes required
```

Cost at MVP scale: ~₹400–600/month for Azure Blob Storage (first 50 GB). This is the only infrastructure cost that must be incurred before production, regardless of the free-tier preference.

---

## 3. CI/CD Pipeline

```mermaid
flowchart LR
    subgraph Push["Git Push / PR"]
        GH["GitHub Repository"]
    end

    subgraph CI["GitHub Actions — CI (runs on every PR and push to develop/staging/main)"]
        B1["1. Checkout + Restore"]
        B2["2. Architecture Tests<br/>(ArchUnitNET:<br/>• Controllers have no business logic<br/>• Every ICommand has RequiresPermission<br/>• No cross-module DB access)"]
        B3["3. Unit Tests (Vitest + xUnit)"]
        B4["4. Integration Tests<br/>(cross-tenant isolation suite)"]
        B5["5. Build API + SPA"]
        B6["6. Security Scan<br/>(Dependabot + OWASP dependency check)"]
    end

    subgraph CD_Dev["CD — Development (auto on develop merge)"]
        D1["Deploy SPA → Azure Static Web Apps (dev slot)"]
        D2["Deploy API → Azure App Service (dev slot)"]
        D3["Run EF Core migrations (dev DB)"]
    end

    subgraph CD_Staging["CD — Staging (auto on staging merge)"]
        S1["Deploy to staging slot"]
        S2["Run smoke tests"]
        S3["Manual approval gate"]
        S4["Swap staging → production"]
    end

    GH --> CI
    CI --> CD_Dev
    CI --> CD_Staging
```

### 3.1 Architecture Tests (critical for solo AI-assisted developer)

These run in CI and fail the build if violated — they are the structural enforcement of the design decisions in 02-HLD, 03-LLD, and 05-RBAC-Permissions:

```csharp
// Tests/Architecture/ArchitectureTests.cs

[Fact]
public void Controllers_Should_Not_Contain_Business_Logic()
{
    // No method body in a Controller class should directly reference IRepository or DbContext
    // Only IMediator.Send() is permitted
    ArchRuleDefinition
        .Classes().That().ResideInNamespace("..Controllers")
        .Should().NotDependOnAny(typeof(IRepository<>), typeof(AppDbContext))
        .Check(Architecture);
}

[Fact]
public void Every_Command_Must_Have_RequiresPermission_Attribute()
{
    var commandTypes = typeof(Application.AssemblyMarker).Assembly
        .GetTypes()
        .Where(t => t.IsAssignableTo(typeof(ICommand<>)) || t.IsAssignableTo(typeof(IQuery<>)));

    foreach (var type in commandTypes)
    {
        Assert.True(
            type.GetCustomAttribute<RequiresPermissionAttribute>() != null,
            $"{type.Name} is missing [RequiresPermission] attribute."
        );
    }
}

[Fact]
public void Domain_Layer_Should_Have_No_Dependencies_On_Infrastructure()
{
    ArchRuleDefinition
        .Classes().That().ResideInNamespace("..Domain")
        .Should().NotDependOnAny(typeof(AppDbContext), typeof(IRepository<>))
        .Check(Architecture);
}
```

### 3.2 Cross-Tenant Isolation Test Suite

This is the most critical test suite in the system. It runs on every CI run and as a post-deploy smoke test on staging. A failure here blocks all deployments.

```csharp
// Tests/Integration/TenantIsolationTests.cs

[Theory]
[InlineData("GET", "/api/v1/students")]
[InlineData("GET", "/api/v1/fee-installments")]
[InlineData("GET", "/api/v1/attendance")]
[InlineData("GET", "/api/v1/exams")]
[InlineData("GET", "/api/v1/audit-logs")]
public async Task SchoolA_Token_On_SchoolB_Subdomain_Returns_403(string method, string path)
{
    // Arrange: mint a valid JWT for School A
    var schoolAToken = await MintTokenForSchool(_schoolAId);
    // Act: send request to School B's subdomain with School A's token
    var response = await _client
        .WithRequestHeader("Host", "schoolb.smsplatform.test")
        .WithBearerToken(schoolAToken)
        .SendAsync(new HttpRequestMessage(new HttpMethod(method), path));
    // Assert
    Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
}

[Fact]
public async Task StudentQuery_Never_Returns_Students_From_Different_School()
{
    // Arrange: create students in both School A and School B
    // Act: query /api/v1/students as a School A user
    // Assert: response contains ONLY School A students
    var schoolAStudents = await GetStudentsAs(_schoolAUser);
    Assert.DoesNotContain(schoolAStudents, s => s.SchoolId == _schoolBId);
}
```

### 3.3 EF Core Migration Strategy

```bash
# Developer workflow for schema changes:
dotnet ef migrations add <MigrationName> \
  --project src/Infrastructure \
  --startup-project src/API

# Applied automatically in CD pipeline via:
dotnet ef database update \
  --connection "$DB_CONNECTION_STRING"
```

Migration naming convention: `<YYYYMMDD>_<DescriptiveName>` (e.g., `20260621_AddSchoolStorageUsage`).

**Rule:** No migration that drops a column, drops a table, or removes a unique index may be applied to production without a manual review sign-off, regardless of CI passing. This is enforced by a migration-diff check in the staging CD step.

---

## 4. Infrastructure as Code

MVP uses Azure CLI scripts (not Terraform) to keep setup simple for a solo developer. Terraform or Bicep templates are the target when the AWS migration happens.

```bash
# scripts/azure-setup.sh — idempotent setup script

# Resource group
az group create --name sms-mvp-rg --location eastus

# App Service Plan (free tier)
az appservice plan create \
  --name sms-asp --resource-group sms-mvp-rg \
  --sku F1 --is-linux

# API App Service
az webapp create \
  --name sms-api --plan sms-asp \
  --resource-group sms-mvp-rg \
  --runtime "DOTNETCORE:8.0"

# Static Web App (SPA)
az staticwebapp create \
  --name sms-spa --resource-group sms-mvp-rg \
  --location eastus2

# Azure SQL (free offer, 32 GB)
az sql server create \
  --name sms-sqlserver --resource-group sms-mvp-rg \
  --admin-user smsadmin --admin-password "$SQL_ADMIN_PASSWORD"

az sql db create \
  --server sms-sqlserver --resource-group sms-mvp-rg \
  --name SMS_PROD --edition GeneralPurpose \
  --family Gen5 --capacity 2 --compute-model Serverless \
  --auto-pause-delay 60   # free-tier-friendly: pauses after 60min inactivity

# Application-level SQL login (least-privilege, NOT the admin login):
# See Section 4.1 below
```

### 4.1 SQL Login Provisioning (Least-Privilege)

As specified in DB Design Section 7 and RBAC Section 11:

```sql
-- Create app login (run as SQL admin, once)
CREATE LOGIN sms_app_user WITH PASSWORD = '<strong-password-from-keyvault>';
CREATE USER sms_app_user FOR LOGIN sms_app_user;

-- Grant business tables: full CRUD
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO sms_app_user;

-- REVOKE UPDATE and DELETE on AuditLogs specifically (immutability enforcement)
DENY UPDATE ON AuditLogs TO sms_app_user;
DENY DELETE ON AuditLogs TO sms_app_user;
-- AuditLogs INSERT already covered by the SCHEMA-level grant above
```

---

## 5. Secrets Management

### 5.1 MVP — GitHub Secrets + Azure App Configuration

| Secret | Where stored | Where consumed |
|---|---|---|
| `DB_CONNECTION_STRING` | GitHub Secret (CI/CD), Azure App Service Config | API startup |
| `JWT_SECRET_KEY` | Azure App Service Config (not in repo, ever) | JWT signing |
| `SENDGRID_API_KEY` | Azure App Service Config | Email adapter |
| `SQL_ADMIN_PASSWORD` | GitHub Secret (setup script only) | azure-setup.sh |
| `AZURE_CREDENTIALS` | GitHub Secret | GitHub Actions Azure login |

**Rule:** No secret ever appears in source code or committed config files. `.env` files are `.gitignored`. Local dev uses a `secrets.json` (ASP.NET Core User Secrets) that is never committed.

### 5.2 Future — Azure Key Vault / AWS Secrets Manager

When moving to production AWS, all secrets migrate to AWS Secrets Manager with IAM role-based access (the ECS task role reads the secret, no secret is passed as an environment variable). No application code changes required — only the ASP.NET Core configuration provider changes.

---

## 6. Monitoring & Logging

### 6.1 Structured Application Logging

```csharp
// Serilog configured to write:
// - Local dev: Console (human-readable)
// - Azure: Azure Monitor / Application Insights
// - AWS (future): CloudWatch Logs

Log.Logger = new LoggerConfiguration()
    .MinimumLevel.Information()
    .MinimumLevel.Override("Microsoft.EntityFrameworkCore.Database.Command", LogEventLevel.Warning)
    .Enrich.FromLogContext()
    .Enrich.WithProperty("Application", "SMS-API")
    .Enrich.WithProperty("Environment", env.EnvironmentName)
    .WriteTo.Console(outputTemplate: "[{Timestamp:HH:mm:ss} {Level:u3}] {CorrelationId} {Message:lj}{NewLine}{Exception}")
    .WriteTo.ApplicationInsights(telemetryClient, TelemetryConverter.Traces)
    .CreateLogger();
```

Every request includes a `CorrelationId` (generated in middleware, returned in `X-Correlation-Id` response header, referenced in every log line and in the `Server` error response body per API Design Section 14.3).

### 6.2 Key Metrics & Alerts

| Metric | Alert Threshold | Channel |
|---|---|---|
| `AuditLog write failure count` | > 0 in any 1-hour window | Email to founder |
| `API 5xx rate` | > 1% of requests over 5 min | Email |
| `Login failure rate` | > 20/min per school (brute force signal) | Email |
| `SQL Database size` | > 25 GB (approaching 32 GB free limit) | Email |
| `Cross-tenant isolation test failure` (post-deploy) | Any failure | Build blocked + Email |
| `App Service CPU quota` | > 50% of daily allowance | Email (warning) |

MVP monitoring is implemented via Azure Application Insights (free tier: 5 GB/month). Alerts are email-based. No PagerDuty or on-call rotation for MVP — solo developer checks daily.

### 6.3 Health Check Endpoint

```csharp
app.MapHealthChecks("/health", new HealthCheckOptions
{
    ResponseWriter = UIResponseWriter.WriteHealthCheckUIResponse
});

// Checks registered:
builder.Services.AddHealthChecks()
    .AddSqlServer(connectionString, name: "database")
    .AddCheck<AuditLogWriteHealthCheck>("audit-log-write")
    .AddCheck<EmailServiceHealthCheck>("email-service");
```

`GET /health` is called by Azure App Service's built-in health monitoring and by the post-deploy smoke test in the CD pipeline.

---

## 7. Backup Strategy

### 7.1 Database Backups

| Backup Type | Frequency | Retention | MVP Provider |
|---|---|---|---|
| Full backup | Daily | 7 days | Azure SQL automated backup (included free) |
| Differential | Every 12 hours | 7 days | Azure SQL automated backup |
| Transaction log | Every 5–12 minutes | 7 days | Azure SQL automated backup |
| Point-in-time restore | Any point in last 7 days | 7 days | Azure SQL (included in all tiers) |

**Restore test:** Once per month, restore the previous day's backup to a temporary database and run the cross-tenant isolation test suite against it. Confirms both backup integrity and that schema migrations are recoverable.

### 7.2 File Storage Backups

As noted in Section 2.2, ephemeral App Service disk is not backed up — this is the primary reason Azure Blob Storage must be added before the first paying school onboards. Blob Storage versioning provides file-level recovery.

### 7.3 Recovery Time Objective (RTO) / Recovery Point Objective (RPO)

| Tier | RTO | RPO | Notes |
|---|---|---|---|
| MVP (Azure) | 2 hours | 12 hours | Manual restore process; acceptable given <100 schools and 99% uptime SLA |
| Production (AWS) | 15 min | 5 min | Multi-AZ RDS automated failover + ECS task restart |

---

## 8. Future — AWS Production Deployment

### 8.1 Target Architecture

```mermaid
flowchart TB
    R53["Route 53<br/>Wildcard A record: *.smsplatform.com → ALB"]
    WAF["AWS WAF<br/>(OWASP ruleset, rate limiting)"]
    CF["CloudFront + S3<br/>React SPA CDN"]
    ALB["Application Load Balancer<br/>(HTTPS listener, SSL termination)"]
    ECS["ECS Fargate<br/>ASP.NET Core API<br/>(min 2 tasks, auto-scale to 10)"]
    RDS["RDS SQL Server<br/>(Multi-AZ, db.m5.large)<br/>Automated backups, 35-day retention"]
    S3["S3 Bucket<br/>Student docs, PDFs, report cards<br/>(versioning enabled)"]
    SES["Amazon SES<br/>(Email — DLT-registered sender for India)"]
    SQS["SQS Queue<br/>(Async jobs: report generation, bulk emails)"]
    SM["AWS Secrets Manager<br/>(DB password, JWT key, SendGrid key)"]
    CW["CloudWatch<br/>(Logs, metrics, alarms)"]
    EB["EventBridge Scheduler<br/>(Subscription expiry job, storage compute job)"]

    R53 --> WAF --> ALB
    R53 --> CF
    CF -->|"API calls via CloudFront"| ALB
    ALB --> ECS
    ECS --> RDS
    ECS --> S3
    ECS --> SES
    ECS --> SQS
    ECS --> SM
    ECS --> CW
    EB --> ECS
```

### 8.2 Migration Path from Azure

| Component | Azure (MVP) | AWS (Production) | Migration effort |
|---|---|---|---|
| Frontend | Azure Static Web Apps | CloudFront + S3 | Redeploy build artifact, update DNS |
| Backend API | Azure App Service | ECS Fargate | Containerize (Dockerfile already in repo), update env vars |
| Database | Azure SQL | RDS SQL Server | Schema export + data migration; EF Core migrations re-run on new instance |
| File Storage | App Service disk / Azure Blob | S3 | Swap `IFileStorageService` implementation (HLD Section 8.2) |
| Email | SendGrid | Amazon SES | Swap `INotificationProvider` implementation |
| Secrets | Azure App Config | AWS Secrets Manager | Update ASP.NET Core config provider |
| CI/CD | GitHub Actions → Azure | GitHub Actions → AWS | Update deploy steps; no code changes |

**Application code changes required: zero.** The migration is entirely infrastructure and configuration — a direct payoff of the interface abstractions in HLD Section 8.

### 8.3 Containerization

```dockerfile
# Dockerfile (in repo root, maintained from day one even if not used on Azure MVP)
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["src/API/SMS.API.csproj", "src/API/"]
COPY ["src/Application/SMS.Application.csproj", "src/Application/"]
COPY ["src/Domain/SMS.Domain.csproj", "src/Domain/"]
COPY ["src/Infrastructure/SMS.Infrastructure.csproj", "src/Infrastructure/"]
RUN dotnet restore "src/API/SMS.API.csproj"
COPY . .
RUN dotnet build "src/API/SMS.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "src/API/SMS.API.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "SMS.API.dll"]
```

Maintaining the Dockerfile from day one means the AWS containerization step is purely operational (push to ECR, create ECS task definition), not a development task.

---

## 9. Background Jobs

| Job | Schedule | Mechanism | What it does |
|---|---|---|---|
| `SubscriptionExpiryJob` | Every 6 hours | ASP.NET Core `IHostedService` | Checks `Subscriptions WHERE ExpiryDate <= NOW() AND Status != Expired/Deactivated`; flags as `GracePeriod` or `Suspended` per lifecycle rules; generates `SubscriptionStatusChangedEvent` → audit log |
| `StorageComputeJob` | Daily at 02:00 UTC | `IHostedService` (Cron expression via NCronJob) | Queries file sizes per school, updates `SchoolStorageUsage` table (DB Design Section 4.11) |
| `ExportJob` | On-demand (queued) | `IHostedService` polling a simple DB queue (MVP) → SQS (AWS) | Processes large report/export requests queued by API when student count > 100 (API Design Section 17) |

---

## 10. Security Configuration

```csharp
// Program.cs security middleware order (order matters):
app.UseHttpsRedirection();
app.UseSecurityHeaders();          // HSTS, X-Content-Type-Options, X-Frame-Options, CSP
app.UseRateLimiter();              // Login endpoint: 10/min per IP
app.UseAuthentication();
app.UseMiddleware<TenantResolutionMiddleware>();
app.UseAuthorization();
app.UseMiddleware<AuditContextMiddleware>();  // populates ICurrentUserService from HttpContext
app.MapControllers();
app.MapHealthChecks("/health");
```

**Content Security Policy (CSP):**
```
default-src 'self';
script-src 'self';
style-src 'self' 'unsafe-inline' https://fonts.googleapis.com;
font-src https://fonts.gstatic.com;
img-src 'self' data: https://*.blob.core.windows.net;
connect-src 'self';
```

---

## 11. Definition of Done — DevOps Gates

### Per Feature
- [ ] Unit tests pass (coverage > 80% on the new handler)
- [ ] Architecture tests pass (no controller business logic, all commands have permission attribute)
- [ ] Cross-tenant isolation test extended to cover new endpoint

### Per Sprint
- [ ] CI pipeline green on `develop` branch
- [ ] No P0/P1 bugs open
- [ ] All new API endpoints documented in 07-API-Design

### Per Release
- [ ] All CI tests pass on `staging` branch
- [ ] Cross-tenant isolation smoke test passes post-staging-deploy
- [ ] Manual review of any migration that drops columns/indexes
- [ ] Changelog updated
- [ ] Manual approval gate triggered before production swap

### Per Production Deployment
- [ ] Deploy to staging first, smoke test passes
- [ ] Manual approval
- [ ] Slot swap (zero-downtime)
- [ ] Health check `/health` returns 200 within 60s post-swap
- [ ] Monitor Application Insights for 15 min post-deploy
- [ ] Rollback procedure: re-swap slots within 5 min if any health alert fires

---

## 12. Document Change Log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-06-21 | Initial Deployment & DevOps Design Document |

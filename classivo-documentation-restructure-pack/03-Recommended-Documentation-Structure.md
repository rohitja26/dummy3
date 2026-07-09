# Recommended Documentation Structure

This structure keeps documents easy to find without forcing every feature to carry a large private bureaucracy.

Suggested layout:

    docs/
      README.md
      architecture/
        overview.md
        adr/
          ADR-000-template.md
          ADR-001-example.md
      product/
        business-requirements.md
        roadmap.md
      engineering/
        coding-standards.md
        testing-standards.md
        release-process.md
        module-implementation-guide.md
      api/
        api-design.md
        authentication.md
        authorization.md
      data/
        database-design.md
        tenancy-and-isolation.md
      features/
        _template/
          feature-specification.md
          feature-tracker.md
          implementation-plan.md
          verification-checklist.md
        academic-year/
          feature-specification.md
        class-room/
          feature-specification.md
        section/
          feature-specification.md
        student/
          feature-specification.md
        student-documents/
          feature-specification.md
        student-medical/
          feature-specification.md
        navigation/
          feature-specification.md
      archive/
        releases/
        signoffs/
        execution-history/
        old-reports/

## Rules

- Each feature gets one durable feature-specification.md.
- Trackers and phase logs move to archive/ after signoff.
- ADRs stay permanent and should not be replaced by release notes.
- Index files should be generated or kept very short.
- Governance documents should be consolidated unless they are actively enforced.

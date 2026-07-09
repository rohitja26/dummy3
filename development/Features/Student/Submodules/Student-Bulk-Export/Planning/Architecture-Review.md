# Architecture Review: Student Bulk Export

## 1. Feature Description
Export a list of students to a CSV file.

## 2. Dependencies
- CsvHelper (already present in API and should be added to Application layer if we build CSV in Application, or we return DTOs and API layer formats it. Better return `FileResult` from API by returning `byte[]` from Application). Wait, DevOS rules prefer Application returning a Result containing the File data or DTO. We will return `byte[]` containing the CSV payload.
- MediatR (GetStudentsExportQuery)

# Context Foundation

> [!IMPORTANT]
> First-time AI assistants should begin with `AI-ENTRYPOINT.md`.

This directory contains the permanent architectural and business context for the Classivo School Management System ERP. It serves as the definitive reference for the system's design, domain, and overarching decisions. 

## Source of Truth Hierarchy

When resolving architectural questions or determining implementation details, the AI and all developers must strictly follow this authority hierarchy:

1. **ERP-Master-Blueprint.md** (Workspace Root)
2. **Context Folder** (This directory)
3. **Architecture ADRs** (`docs/Architecture/ADRs/`)
4. **Foundation Documentation** (`docs/Foundation/`)
5. **Feature Documentation** (`docs/Features/`)
6. **Trackers**
7. **Release Notes**

> [!IMPORTANT]
> Always verify information in this exact order rather than making assumptions. Lower-level documents cannot override higher-level documents.

## Context Governance Rules

To maintain a pristine and scalable knowledge base, the following rules apply:
1. **Single Category:** Every Context document belongs to exactly one category folder.
2. **No Duplicates:** No duplicate architectural documents or duplicate filenames are permitted.
3. **Approved Categories Only:** New Context documents may only be created within approved categories.
4. **No Temporary Planning:** Temporary planning documents (like phase reviews or sprint implementation plans) are **never** stored permanently inside the Context folder.
5. **Obsolescence:** Obsolete documents must be formally documented before removal.

## Folder Hierarchy & Naming Conventions

The Context folder is organized into long-term knowledge domains. Documents must follow a sequential numbering prefix to maintain consistent ordering.

* `00-Governance/` — Governance rulebooks, guidelines, and matrices.
* `01-Business/` — Business requirement documents (`01-*`).
* `02-Architecture/` — High and Low-Level Design documents (`02-*`, `03-*`).
* `03-Data/` — Database design, schema, and persistence logic (`04-*`).
* `04-Security/` — RBAC, Auth, Audit logging, and security boundaries (`05-*`, `08-*`).
* `05-Frontend/` — UI/UX architecture and frontend domain logic (`06-*`).
* `06-Platform/` — Backend APIs, DevOps, and cloud deployment (`07-*`, `09-*`).
* `07-Roadmap/` — Project roadmaps and trackers (`10-*`).
* `08-Change-Requests/` — Architecture Change Sets (`CHG-*`).

## Metadata Standard

Every Context document must start with the following standard metadata block:

```text
**Status:** 
**Version:** 
**Owner:** 
**Last Updated:** 
**Depends On:** 
**Referenced By:** 
```

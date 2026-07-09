# Dependency Registry

This registry tracks global and cross-cutting dependencies across the architecture.

| Dependency Type | Depends On | Required Before | Blocks | Consumers | Notes |
|---|---|---|---|---|---|
| Infrastructure | PostgreSQL | Application Layer | Feature Deployment | All Modules | Central database |
| Architecture | MediatR | Handler Execution | CQRS Pattern | All Modules | Message dispatcher |

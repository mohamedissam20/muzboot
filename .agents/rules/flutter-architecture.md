---
trigger: always_on
description: "Very Very Clean Architecture and feature organization."
---

# Flutter Architecture Rules

Use Very Very Clean Architecture.

Preferred feature structure:

Feature
├── Data
│   ├── data_source
│   │   ├── remote (abstractions and implementations)
│   │   └── local (abstractions and implementations)
│   ├── Models
│   └── Repository Implementations
├── Domain
│   ├── Entities
│   ├── Repository Contracts
│   └── UseCases
└── Presentation
    ├── Cubits/BLoCs
    ├── States
    ├── Pages
    └── Widgets

Core/Shared contains reusable infrastructure:
- networking
- error handling
- dependency injection
- constants
- theme
- shared services
- utilities

Rules:
1. Do not put business logic directly inside UI widgets.
2. Do not make Data depend on Presentation.
3. Keep Domain independent from implementation details where practical.
4. Reuse existing Core/Shared infrastructure.
5. Do not duplicate infrastructure already present.
6. Do not introduce abstractions prematurely.
7. Prefer feature-based organization.
8. Keep Data, Domain, Presentation responsibilities explicit.
9. Before writing code, inspect the existing architecture and follow its conventions.

Place remote data-source abstractions and implementations together under `data/data_source/remote/`, and local ones under `data/data_source/local/`. Name the feature-level types `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep related operations together as methods on the corresponding feature-level source; add internal organization only when the feature benefits from it.

---
trigger: always_on
description: "Very Very Clean Architecture and feature organization."
---

# Flutter Architecture Rules

`FailureMapper.fromObject` must return an input `Failure` unchanged as its first check. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.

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

When one business operation requires several dependent I/O steps to produce one result, expose one use-case/repository operation and coordinate the ordered workflow, conditional recovery, and compensation inside the feature's single repository implementation. The presentation handler calls that operation and coordinates input validation, loading, cancellation, and UI outcomes; data sources expose individual provider calls. Do not create one use case per internal step or make the handler stitch the workflow together.

Use a narrow `try/catch` around each external I/O, storage, platform, parsing, or injected-callback boundary that can throw, even when its declared result is `Either`. Preserve returned failures; pass through thrown typed `Failure` values and otherwise map them through the existing `FailureMapper` with the original stack trace. Convert malformed responses to the established invalid-response failure. Do not swallow errors or let an awaited boundary escape unreported.

Place remote data-source abstractions and implementations together under `data/data_source/remote/`, and local ones under `data/data_source/local/`. Name the feature-level types `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep related operations together as methods on the corresponding feature-level source; add internal organization only when the feature benefits from it.

---
trigger: always_on
description: "Very Very Clean Architecture and feature organization."
---

# Flutter Architecture Rules

`FailureMapper.fromObject` must return an input `Failure` unchanged as its first check. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.

Use Very Very Clean Architecture.

Example feature structure when the feature owns all three layers:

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
9. Create only layers that own responsibilities for the selected feature. If it has no provider I/O or independent domain behavior because a relied capability owns that work, omit its Data and Domain layers instead of adding empty pass-through layers.
10. Before writing code, inspect the existing architecture and follow its conventions.

When a use case depends on multiple repository abstractions, name its primary, feature-owned dependency with the feature name (for example, `registerRepositoryAbstraction` typed as `RegisterRepositoryAbstraction`) and name secondary dependencies after their canonical owners. This rule applies to member and constructor-parameter names; do not rename contract types or create a facade only for naming. If the feature owns no repository abstraction and the use case only coordinates shared capabilities, keep the canonical names of the shared dependencies.

When one business operation requires several dependent I/O steps to produce one result, expose one use-case/repository operation and coordinate the ordered workflow, conditional recovery, and compensation inside the feature's single repository implementation. The presentation handler calls that operation and coordinates input validation, loading, cancellation, and UI outcomes; data sources expose individual provider calls. Do not create one use case per internal step or make the handler stitch the workflow together.

Place a narrow `try/catch` at the actual operation that can throw, such as a raw network, storage, platform, or parsing call, and map that thrown error through the existing `FailureMapper` with its original stack trace. If an invoked method already returns `Either<Failure, T>` (or another explicit result type), trust its contract: handle or propagate its returned result directly, without a second `try/catch` around the call to convert a hypothetical throw into the same result. The method that owns the throwing operation is responsible for mapping it at that boundary. Convert malformed responses to the established invalid-response failure. Catch injected callbacks only when their contract does not represent failure in a result value and they may genuinely throw. Do not swallow errors or use a broad catch that hides the actual failing operation.

Place remote data-source abstractions and implementations together under `data/data_source/remote/`, and local ones under `data/data_source/local/`. Name the feature-level types `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep related operations together as methods on the corresponding feature-level source; add internal organization only when the feature benefits from it.

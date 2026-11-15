---
trigger: always_on
description: "User's staged workflow and coding conventions for reusable feature packages."
---

# Feature Package Workflow

`FailureMapper.fromObject` must return an input `Failure` unchanged as its first check. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.

For every feature the user explicitly selects, follow [the project workflow](../../docs/FEATURE_PACKAGE_WORKFLOW.md).

The user's explicit package preference overrides generic minimal-layer preferences for a selected reusable feature: provide the expected Data/Domain/Presentation seams, exports/integration points, and use-case files, keeping forwarding layers intentionally small. Put remote data-source abstractions and implementations under `data/data_source/remote/`, and local ones under `data/data_source/local/`; use feature-level names `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep each abstraction beside its implementation and group related operations as methods on the corresponding feature-level source; leave further internal organization flexible. Group handlers and views by meaningful functional cluster; do not create one handler per control or button. Use one state file per feature or Cubit by default, keeping base and navigation states together. State files follow the feature/Cubit boundary, not the handler or view boundary. Split only when independent state families make the shared file hard to navigate, or when the user explicitly asks for it.

When one business operation needs several dependent I/O steps to produce one result, expose one use-case/repository operation and coordinate its ordering, conditional recovery, and compensation inside the feature's single repository implementation. The presentation handler calls that use case and coordinates input validation, loading, cancellation, and UI outcomes; data sources expose the provider calls. Do not create one use case per internal step or make the handler stitch the workflow together.

Place a narrow `try/catch` at the actual operation that can throw, such as a raw network, storage, platform, or parsing call, and map that thrown error through the existing `FailureMapper` with its original stack trace. If an invoked method already returns `Either<Failure, T>` (or another explicit result type), trust its contract: handle or propagate its returned result directly, without a second `try/catch` around the call to convert a hypothetical throw into the same result. The method that owns the throwing operation is responsible for mapping it at that boundary. Map malformed responses to the established invalid-response failure. Catch injected callbacks only when their contract does not represent failure in a result value and they may genuinely throw. Do not swallow errors or use a broad catch that hides the actual failing operation.

When a use case depends on multiple repository abstractions, give its primary, feature-owned repository dependency an explicit feature-qualified member/constructor-parameter name (for example, `sessionManagementRepositoryAbstraction` typed as `SessionManagementRepositoryAbstraction`). Keep secondary dependencies named after their canonical owning features. Do not rename repository contract types or create an extra facade solely to satisfy this naming rule. If the feature owns no repository abstraction and the use case only coordinates shared capabilities, retain each shared repository's canonical name.

Work in the user's three stages and checkpoint after each: (1) structure and production implementation, (2) exhaustive deterministic automated tests, and (3) authorized real-device validation. Preserve the existing project coding style and shared infrastructure. Do not modify reserved endpoints/keys or perform external side effects without authorization. Report evidence and limits; never promise literal 100% correctness.

Only work on the feature currently selected by the user. Do not begin another feature until they ask.

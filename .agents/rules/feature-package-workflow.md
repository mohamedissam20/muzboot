---
trigger: always_on
description: "User's staged workflow and coding conventions for reusable feature packages."
---

# Feature Package Workflow

`FailureMapper.fromObject` must return an input `Failure` unchanged as its first check. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.

For every feature the user explicitly selects, follow [the project workflow](../../docs/FEATURE_PACKAGE_WORKFLOW.md).

The user's explicit package preference overrides generic minimal-layer preferences for a selected reusable feature: provide the expected Data/Domain/Presentation seams, exports/integration points, and use-case files, keeping forwarding layers intentionally small. Put remote data-source abstractions and implementations under `data/data_source/remote/`, and local ones under `data/data_source/local/`; use feature-level names `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep each abstraction beside its implementation and group related operations as methods on the corresponding feature-level source; leave further internal organization flexible. Group handlers and views by meaningful functional cluster; do not create one handler per control or button. Use one state file per feature or Cubit by default, keeping base and navigation states together. State files follow the feature/Cubit boundary, not the handler or view boundary. Split only when independent state families make the shared file hard to navigate, or when the user explicitly asks for it.

When one business operation needs several dependent I/O steps to produce one result, expose one use-case/repository operation and coordinate its ordering, conditional recovery, and compensation inside the feature's single repository implementation. The presentation handler calls that use case and coordinates input validation, loading, cancellation, and UI outcomes; data sources expose the provider calls. Do not create one use case per internal step or make the handler stitch the workflow together.

At every external I/O, storage, platform, parsing, or injected-callback boundary that can throw, use a narrow `try/catch` even when the declared result is `Either`. Preserve returned `Left` values; pass through a thrown typed `Failure`, otherwise map the thrown value with the existing `FailureMapper` and original stack trace. Map malformed responses to the established invalid-response failure. Do not let an awaited boundary escape unreported, swallow an error, or use a broad catch that hides which operation failed.

Work in the user's three stages and checkpoint after each: (1) structure and production implementation, (2) exhaustive deterministic automated tests, and (3) authorized real-device validation. Preserve the existing project coding style and shared infrastructure. Do not modify reserved endpoints/keys or perform external side effects without authorization. Report evidence and limits; never promise literal 100% correctness.

Only work on the feature currently selected by the user. Do not begin another feature until they ask.

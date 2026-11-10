---
trigger: always_on
description: "User's staged workflow and coding conventions for reusable feature packages."
---

# Feature Package Workflow

For every feature the user explicitly selects, follow [the project workflow](../../docs/FEATURE_PACKAGE_WORKFLOW.md).

The user's explicit package preference overrides generic minimal-layer preferences for a selected reusable feature: provide the expected Data/Domain/Presentation seams, exports/integration points, and use-case files, keeping forwarding layers intentionally small. Put remote data-source abstractions and implementations under `data/data_source/remote/`, and local ones under `data/data_source/local/`; use feature-level names `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep each abstraction beside its implementation and group related operations as methods on the corresponding feature-level source; leave further internal organization flexible. Group handlers and views by meaningful functional cluster; do not create one handler per control or button. Use one state file per feature or Cubit by default, keeping base and navigation states together. State files follow the feature/Cubit boundary, not the handler or view boundary. Split only when independent state families make the shared file hard to navigate, or when the user explicitly asks for it.

Work in the user's three stages and checkpoint after each: (1) structure and production implementation, (2) exhaustive deterministic automated tests, and (3) authorized real-device validation. Preserve the existing project coding style and shared infrastructure. Do not modify reserved endpoints/keys or perform external side effects without authorization. Report evidence and limits; never promise literal 100% correctness.

Only work on the feature currently selected by the user. Do not begin another feature until they ask.

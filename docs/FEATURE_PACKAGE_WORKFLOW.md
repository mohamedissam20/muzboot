# Feature Package Workflow

`FailureMapper.fromObject` must return an input `Failure` unchanged as its first check. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.

This is the default workflow for every feature the user explicitly selects. Work only on the selected feature; leave other features untouched until the user asks to move to them.

## Goal

Treat the selected feature as a reusable, self-contained package that can be lifted into another application with its domain behavior and infrastructure intact. UI styling and project-specific endpoints may be adapted by the consuming app. Follow the project's existing Dart style and conventions; do not introduce a different coding style without the user's agreement.

## Stage 1: Structure the feature

Before editing, inspect the feature, its dependencies, project rules, and nearby implementations. Preserve existing behavior unless a concrete defect is found.

Use only the Clean Architecture layers that own responsibilities for this feature. If the feature has no provider I/O or independent domain behavior because a relied capability owns that work, omit its Data and Domain layers instead of creating empty pass-through layers. Organize the remaining feature responsibilities using the project's Clean Architecture conventions:

- **Data:** data sources and contracts, DTOs/models, repository implementations. Place remote data-source abstractions and implementations in `data/data_source/remote/`, and local data-source abstractions and implementations in `data/data_source/local/`. Use feature-level names `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep related remote operations together on the remote source and related local operations together on the local source. Keep each contract beside its implementation; internal organization inside those folders can follow the feature's needs.
- **Domain:** entities, repository contracts, and use cases when the feature owns domain behavior. Keep expected seams for owned behavior even when a use case forwards a simple operation; keep the implementation small and explicit. Do not create this layer when the feature owns no domain operation.
- **Presentation:** coordinator Cubit, immutable states, screens/views, and focused handlers.
- **Shared/package API:** dependency registration, exports/barrel files, and a clear integration entry point where the project architecture supports them.

When one business operation needs several dependent I/O steps to produce one result, expose one use-case/repository operation and coordinate ordering, conditional recovery, and compensation inside the feature's single repository implementation. The presentation handler calls that use case and coordinates input validation, loading, cancellation, and UI outcomes; data sources expose individual provider calls. Do not create one use case per internal step or make the handler stitch the workflow together.

When a use case depends on multiple repository abstractions, give its primary, feature-owned repository dependency an explicit feature-qualified name (for example, `sessionManagementRepositoryAbstraction` typed as `SessionManagementRepositoryAbstraction`). Keep secondary dependencies named after their canonical owning features. This is a member/constructor-parameter naming rule: do not rename repository contract types or create an extra facade solely to meet it. If the feature owns no repository abstraction and the use case only coordinates shared capabilities, keep each shared repository's canonical name.

Place a narrow `try/catch` at the actual operation that can throw, such as a raw network, storage, platform, or parsing call, and map that thrown error through the existing `FailureMapper` with its original stack trace. If the invoked method already returns `Either<Failure, T>` (or another explicit result type), trust its contract: handle or propagate its returned result directly, without a second `try/catch` around the call to convert a hypothetical throw into the same result. The method that owns the throwing operation is responsible for mapping it at that boundary. Map malformed response conversion to the established invalid-response failure. Catch injected callbacks only when their contract does not represent failure in a result value and they may genuinely throw. Do not swallow errors or use a broad catch that hides the actual failing operation.

Keep code grouped by meaningful user-facing or business workflow clusters. Use one handler for a coherent cluster (for example, sign-in or account creation); do not split tiny controls or individual buttons into handlers. Prefer one view file per coherent cluster when that makes the workflow easier to understand and reuse. Use one state file per feature or Cubit by default, keeping its base and navigation states together. State files follow the feature/Cubit boundary, not the handler or view boundary. Split only when independent state families make the shared file hard to navigate, or when the user explicitly asks for it. Keep Cubits as coordinators, delegate cluster behavior to handlers, and keep navigation effects in the view/listener layer.

Follow established project patterns: Cubit + handler, child Cubits for fields that own validation, Equatable/copyWith states, BlocSelector for narrow rebuilds, centralized Dio/error handling, dependency injection, go_router, ColorManager/TextStyles, and ScreenUtil. Clean up owned controllers, streams, timers, subscriptions, and CancelTokens. Do not change an endpoint or embedded key that the user has reserved; record the integration seam and its constraints.

At the end of this stage, report the structure and files changed, behavior preserved or intentionally corrected, unresolved decisions, and any integration steps. Give the user a chance to correct the structure before continuing when the correction would affect the next stage.

## Stage 2: Test the feature

Build a feature-specific test matrix and exercise every relevant layer. Use deterministic fakes/mocks for external services and cover realistic success, invalid input, boundary, error, cancellation, concurrency, lifecycle, retry, and stale-result cases.

Include applicable tests for:

- domain rules and use-case outcomes;
- repository mapping, malformed payloads, and error conversion;
- data-source request shape, cancellation, timeout, and server failures;
- Cubit/handler state transitions, duplicate calls, retries, and disposal;
- widgets, navigation effects, accessibility, small screens, and light/dark themes;
- offline/reconnect behavior and permission failures for platform capabilities.

Do not send real messages, use real credentials, charge accounts, or mutate production data unless the user has explicitly authorized that exact live action. Do not call endpoints or expose keys the user has reserved. Clearly distinguish mocked coverage from live-service coverage. Never claim literal 100% correctness; report the evidence, coverage, known gaps, causes, and practical alternatives.

At the end of this stage, report the test matrix and exact results, failures fixed, untested cases, and any remaining access or service constraints before moving to device validation.

## Stage 3: Validate on a real device

Use the user's connected device when available and authorized. Exercise the ordinary user journey and relevant device states, including permissions, network loss/recovery, app backgrounding/resume, retries, and failure recovery when applicable. Avoid entering personal data or triggering external side effects beyond what the user authorized.

Report what was physically exercised, what was simulated, what required a live external service, and the final device state. Do not create accounts or send messages unless specifically authorized.

## Phase reports and handoff

After each stage, give a detailed checkpoint:

1. what changed or was exercised;
2. what passed and the evidence;
3. what could not be completed and why;
4. remaining work and proposed alternatives.

Keep the feature's package boundary explicit. Do not silently carry unrelated cleanup into the selected feature.

## Implementation and collaboration preferences

- Use `docs/DEVELOPMENT_STANDARDS.md`, the applicable `.agents/rules/`, and nearby feature code as the source of truth for the user's Dart style. Inspect representative files before editing and match their naming, file placement, Cubit/handler/state patterns, imports, formatting, and comment language. Do not substitute a personal style or add a new pattern just because it is familiar.
- Favor code that is straightforward to follow and refactor. Keep related behavior together at the functional-cluster level; avoid both a monolithic handler and handlers for individual buttons or fields.
- Keep the selected scope narrow. Do not change neighboring features or shared infrastructure unless the selected feature requires it; if shared code must change, identify its consumers and explain the effect.
- Be precise about verification: distinguish what was inspected, statically checked, automated with fakes, and exercised against a real service or device. Give exact outcomes and known gaps; do not invent percentages or call a feature flawless without evidence.
- When the user asks for an explanation or an understanding check before implementation, explain the interpretation first and wait for their correction/confirmation. If the user explicitly asks to stop or undo a specific change, stop that work immediately and inspect the diff before reverting only that change.
- Keep stage checkpoints in plain language and include file links, concrete evidence, blockers, alternatives, and the next stage. A project-level record cannot guarantee memory in a different repository or account; copy these standards and workflow files into another project when they should apply there too.

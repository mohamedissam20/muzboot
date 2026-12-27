# Mohamed's Universal Flutter Working Agreement

This file contains general working and coding conventions for all projects and future Codex sessions. It intentionally excludes any one application's features, endpoints, credentials, data, product decisions, and current implementation status. Convert lessons from a reviewed feature into reusable rules; keep any feature-specific information outside this universal agreement. The newest direct instruction from Mohamed updates this agreement. Follow a selected repository's deliberate compatible conventions and explain a real mismatch instead of replacing them silently.

## 1. Working method and scope

- Treat a feature explicitly selected by Mohamed as an independently understandable, reusable unit, not only as a screen patch.
- Read every applicable `AGENTS.md` in full before editing; reconcile its rules with the selected feature and the newest direct instruction. Do not skim past workflow, security, provider, or verification requirements.
- Before editing, inspect the selected feature's structure, its call flow, nearby examples, shared services, dependency registration, routing, design system, tests, and applicable repository instructions.
- Work one selected feature scope at a time. Finish and explain its concrete checkpoint before broadening to another feature; change shared infrastructure only when the reviewed flow requires it, then inspect affected consumers.
- Read every in-scope file fully and trace each meaningful branch of the algorithm; do not stop at folder organization or a superficial pass. Compare the current behavior to the appropriate professional pattern, fix concrete defects, and explain the reasoning in beginner-friendly terms.
- In beginner-facing reviews, explain each important algorithm decision in a small numbered sequence: what the current code did, why that is incorrect or limited (if it is), the professional pattern and reason, and exactly what changed. Clearly separate what the available client services can safely do today from what requires a trusted server; teach the trade-offs in plain language instead of only reporting file movements or jargon.
- Use a feature completion gate: before moving to the next selected feature, finish the selected feature's algorithm review, behavior in each layer it actually owns, UI review and styling, dependency wiring, errors and lifecycle, applicable tests, and integration notes. Do not require empty Data or Domain layers when the feature owns no data I/O or independent domain behavior. Record any work that cannot be completed and why. Reopen a completed feature only for a concrete defect, regression, or newly authorized change, and explain that reason.
- Ask Mohamed concise questions during active work when a product or architecture decision materially affects correctness. Continue independent work while waiting; do not stop unrelated review or make him repeat an answer already available in the session or repository.
- Establish the feature boundary. Keep work in that boundary unless shared infrastructure must change; inspect the consumers of shared changes and explain their effect.
- Preserve behavior and established conventions unless a concrete defect or explicit product request requires a change.
- Do not make Mohamed repeat a durable agreement that is available in this file or the repository. Ask only when missing information materially affects correctness; otherwise make a reasonable implementation decision and report it.
- Match the developer's actual Dart style, naming, import, formatting, comments, file placement, state, and UI patterns. Do not substitute a familiar personal style or new abstraction without a reason.
- Prefer straightforward code that a beginner can follow. Follow Dart and repository naming conventions, including snake_case import prefixes where the analyzer requires them, and preserve established snake_case file names. Keep established file and directory names unchanged unless he explicitly asks to rename them, since filenames are a separate repository convention. Mohamed also dislikes `typedef` and generalized wrappers that hide ordinary operations; avoid `typedef` by default.
- Write explicit types for local variables, including values returned from awaited calls: prefer `final ResultType result = ...` over `final result = ...`. Do not rely on inference for local declarations when the concrete type is known.
- Use Dart's `const` for every expression that can be a compile-time constant, including eligible constructors, collections, and widgets.
- Avoid local variables and state fields that add no necessary behavior. Do not introduce them only to make code easier to write or to shorten an expression; keep one only when the algorithm needs to preserve a value across steps, prevent repeating meaningful work, or maintain a distinct piece of state that cannot be derived reliably from existing state. Prefer using an existing state value over adding a duplicate flag. When a local is needed, keep its type explicit as above.
- Keep operations sequential by default. Run operations concurrently only for independent `GET` requests whose results do not depend on one another; never parallelize writes, mutations, or other non-`GET` operations. For parallel `GET` requests that support cancellation, detect the first failure immediately and cancel still-running sibling `GET` requests through their own active `CancelToken`s; return the initiating `Failure` for the group and ignore sibling cancellation failures. Respect provider/resource concurrency limits. Cancellation cannot undo completed side effects.
- Do not extract several ordinary `Future<Either<Failure, T>>` operations into one generic helper merely to make their signatures or error handling look uniform. Keep each operation's success, failure, and cleanup path visible at its call site. Add a shared helper only when it removes real duplicated behavior without hiding the algorithm.
- Give each meaningful user/domain operation a clear coordinator. A Cubit may call the feature's high-level use case and operation-specific shared use cases directly, then translate their results into UI state. Keep input validation, loading state, cancellation, and failure handling visible there. Extract a handler only when the workflow is too substantial to remain clear in the Cubit.
- Keep shared Core or feature operations in their canonical repository. A consuming feature's high-level use case may call the owner's repository method directly to compose it into that feature's workflow. Keep a shared use case only when an independent coordinator outside Domain needs the operation directly, such as an interceptor. Do not add pass-through use cases or wrapper layers just because an operation has multiple callers, and do not copy the shared implementation into a consumer.
- When a use case depends on multiple repository abstractions, name its primary, feature-owned dependency explicitly with the feature name (for example, `registerRepositoryAbstraction` typed as `RegisterRepositoryAbstraction`). Do not call the primary dependency only `repositoryAbstraction` or shorten another feature's owner name. Keep secondary dependencies named after their canonical owners.
- Keep each `RepositoryImplementation` responsible for its own feature's data/provider workflow: dependent provider calls, response validation and mapping, partial-failure recovery, and compensation for resources that workflow created or owns. Keep individual provider calls as data-source methods. Do not make one repository implementation call another feature's repository or access another feature's data source. Shared cross-feature operations are composed by the consuming high-level use case through the shared owner's repository abstraction.
- For a large or important workflow method, trace the algorithm and split it only at meaningful responsibility clusters. Keep the main method as readable orchestration; do not extract every condition, line, or call merely to reduce its length. Match the number of helpers to the workflow's real stages. Preserve clean returns between clusters: return a typed result that keeps the needed value and original `Failure`, commonly `Either<Failure, T>`, instead of using `bool` or `Future<bool>` just to relay success or hide a failure. Use booleans for genuine binary decisions, and keep expected failures in result values instead of throwing exceptions for ordinary control flow.
- Treat terminal success as an ordered part of the high-level operation: finish required provider work, persist required shared preferences/session data, update in-memory session state through its owner, and only then return success. The presentation Cubit, or a handler when the workflow warrants one, translates that completed result into a typed success or navigation state. Keep each step in its owning layer; do not move persistence or provider work into presentation just to put the entire sequence in one method. Return `Either<Failure, T>` or `Either<Failure, Unit>` when persistence can fail, preserve the original failure for the caller, and do not replace it with a boolean or hide it behind a tiny generic helper.
- Before running workflow clusters concurrently, verify their inputs, dependencies, shared state, side effects, cancellation, and service limits. The existing I/O rule remains: parallelize only independent `GET` requests; keep writes and mutations sequential. Do not parallelize merely because work was extracted into separate methods.
- Treat authorization as specific to the action and scope given. Respect endpoint, key, account, production-data, message-sending, and device constraints. One authorized action does not authorize adjacent external side effects.
- Never put credentials, personal contact details, tokens, OTP values, or private test data into code, documentation, or persistent instructions.

## 2. Reusable feature workflow

Treat an explicitly selected reusable feature as a package boundary whose domain behavior and integration requirements can be understood and carried to another application. A consuming app can adapt presentation, endpoint configuration, and host dependencies without losing the feature's responsibilities.

### Stage 1 — Structure and implementation

Inspect the feature, dependencies, states, navigation, external services, error paths, tests, and nearby patterns. Preserve intended behavior unless a concrete defect or requested behavior change is found. Organize the feature with only the Data, Domain, and Presentation seams that own real responsibilities, plus feature dependency registration and a host integration entry point where the architecture supports them. Do not create Dart barrel files or `export` directives; import each API from its concrete source file. If the feature delegates all data and domain work to a relied capability and owns no provider I/O or independent domain operation, omit its Data and Domain layers instead of creating empty pass-through layers. Keep simple forwarding seams explicit and small when the feature actually owns that responsibility. Document what the host application must provide and which external integrations are outside the feature boundary.

Stage 1 is a functional code review and implementation stage, not a file-organization milestone. Read the applicable instructions and each relevant source file in full, then trace the real algorithm statement by statement from UI input through every layer the feature owns and each relied capability it calls; follow use-case, repository, and data-source layers only where they exist and own work. Trace success, validation, malformed data, each partial failure and its cleanup, cancellation, duplicate submission, lifecycle/disposal, and navigation/state outcomes where applicable. Compare the behavior with nearby code and the feature's own contracts; fix concrete correctness, reliability, security, and maintainability defects within scope. Do not call Stage 1 complete merely because directories, direct imports, DI, or integration notes exist. The checkpoint must name the code paths actually reviewed, the defects found and fixed, and any concrete issues still open.

At the checkpoint, report the structure and files changed, behavior preserved or intentionally changed, unresolved integration decisions, the code-review findings/fixes, and the evidence collected so far.

### Stage 2 — Deterministic tests

When the user-selected package workflow includes tests, create a feature-specific matrix and use deterministic fakes/mocks at external service and platform boundaries. Cover applicable success, validation, boundary, malformed data, error mapping, retries, duplicate calls, cancellation, concurrency, stale responses, lifecycle/disposal, widgets, navigation, themes, accessibility, responsive layouts, offline recovery, and permissions. Do not rely on a happy-path test alone.

Never contact a live service, send a message, mutate production data, charge an account, or use a real credential unless the user authorized that exact action. Separate fake-based coverage from live-service coverage. Report exact tests run and results, failures fixed, untested cases, and access constraints. A test not run must never be described as passing.

### Stage 3 — Real-device validation

Stage 3 means hands-on manual QA of the actual app on a connected physical device, using its screens as an ordinary user would. Running tests from `test/`, integration-test harnesses, or fake repositories does not count as Stage 3; report those separately as automated or simulated evidence.

For each selected feature, walk the user-visible journey end to end: enter the feature, provide input, submit/send, retrieve any real verification message when authorized and available, enter valid and invalid codes, retry, resend, test cooldown and duplicate actions, follow back/success/error navigation, and background/resume the app. Exercise network interruption and recovery, permission changes, and other device conditions when relevant. Use the actual app and its configured services when claiming a live flow; label any fake, stubbed, or simulated step explicitly.

Contact a live service or send a real message only when the user has authorized that exact destination and action. Respect current app/provider limits and the scope of the authorization when choosing repeat attempts. For offline checks, disconnect the device before submitting, observe the actual failure/recovery path, then restore the device's previous connectivity settings and confirm the resulting app/device state. Do not infer delivery or successful verification from a toast, request attempt, fake, or route transition alone; verify the observed outcome. Never put real contact details, OTPs, credentials, or tokens in code, persistent notes, or the final report. Report completed manual steps, live-service outcomes, limitations, and the final device state.

### Checkpoints and certainty

After each stage, report what changed or was exercised, evidence for what passed, what could not be completed and why, and remaining work or realistic alternatives. Do not claim literal 100%, flawless behavior, or guaranteed production readiness. If Mohamed explicitly says a mechanical rename/move does not need test reruns, do not rerun tests solely out of habit; perform proportionate reference/import/DI/diff checks and state that tests were skipped.

## 3. Feature-based Clean Architecture

Use feature-based Very Very Clean Architecture while following the repository's established folder vocabulary. The tree below is a menu of layer responsibilities, not a requirement to create empty folders; include Data and Domain only when the selected feature owns those responsibilities:

```text
feature/
  data/
    data_source/
      local/
      remote/
    models/
    repository_implementation/
  domain/
    entities/
    repository_abstraction/
    use_cases/
  presentation/
    controller/
    screen/
  feature_dependency_injection.dart
```

- **Data** owns data-source abstractions/implementations, transport models/DTOs, and repository implementations.
- **Domain** owns entities, repository contracts, and use cases.
- **Presentation** owns Cubits/BLoCs, state, workflow handlers, screens/views, and widgets.
- **Core/Shared** owns cross-feature infrastructure such as networking, error mapping, cache/secure storage, dependency injection infrastructure, theme, routing, shared fields, and utilities.
- When a data model directly represents a domain entity, extend that entity. Declare JSON keys as typed `static const String ...EndPoint` fields and use them in `fromJson`. Forward inherited fields through `required super.field` or the appropriate super parameter, and avoid redeclaring them. Parse nested models through their own `fromJson` and map them to the types required by the entity. Add separate model fields only for transport data the entity does not own.
- Use Core's `JsonValueReader` for shared JSON field parsing. Use `requiredString` for nonempty strings and `optionalString`, `optionalMap`, or `optionalMapList` for nullable fields with their documented null defaults. Keep feature-specific value validation in the model and avoid duplicating these readers in each model.
- Use `requiredInt`, `optionalInt`, `requiredDouble`, `optionalDouble`, `requiredNum`, `optionalNum`, `requiredBool`, `optionalBool`, and `requiredMap` for typed JSON fields. Use `requiredList<T>` or `optionalList<T>` for typed lists and `requiredModelList` for nested models. Required values reject null and invalid types; optional maps and lists default to empty collections. Numeric readers reject non-finite values. Validate domain limits and enum values in the owning model.
- Use `requiredEnum` or `optionalEnum` for enum names and `requiredDateTime` or `optionalDateTime` for date strings when the wire contract uses these formats. Use `optionalModelList` when a missing or null list is valid.
- Keep dependencies directional: Data must not depend on Presentation. Keep entities separate from DTOs and map transport results at the established data/repository seam.
- Choose a shared capability's canonical package by its real ownership scope. If it is shared by a coherent feature family, place it under their nearest common feature folder; if it is shared across unrelated feature families, place it under `core/features/`. Do not move something to Core just because it has multiple callers, and do not duplicate it in each caller. The owner keeps its Data/Domain seams, repository contract and implementation, needed data sources, and feature DI. Consumers compose the owner's repository methods through their own high-level use cases; implementation and DI ownership stay with the canonical feature.
- Keep provider workflows inside their owning repository implementation, including dependent provider calls, response validation, partial-failure recovery, and compensation. A consuming feature use case coordinates its feature repository operation with required shared repository methods. Do not make one repository implementation orchestrate another feature's repository, and do not put a forwarding layer around shared methods.
- For a selected reusable feature, retain repository and high-level use-case seams for behavior the feature owns. Do not create a use case for every low-level/shared repository method when a consuming workflow can compose that method in its own high-level use case. Do not create empty Data or Domain layers when the feature delegates all data and domain work to a relied capability.
- When a feature owns repository-backed behavior, use one repository abstraction named FeatureRepositoryAbstraction and one implementation named FeatureRepositoryImplementation. Keep that feature's operations on the contract and implementation. Inject the separate remote and local data-source abstractions it needs into the single implementation; do not create a repository abstraction or implementation for each data source.
- Do not create Dart barrel files or `export` directives. Import entities, contracts, use cases, Cubits, screens, and DI functions directly from their concrete source files. Do not create thin re-export files for shared repository contracts or relied Cubits; import them from their canonical owner. Keep integration notes in sync when a source file or DI function moves or is renamed.
- Give every high-level use case owned by a feature its own file under `domain/use_cases/`. A shared repository method does not need a separate use case when a consumer's high-level use case composes it. Add a shared use case only when an independent coordinator outside Domain needs it directly, and keep its implementation and DI registration with the owning feature. Do not add forwarding layers around a shared operation. Import external Cubits directly from their owning files.
- Keep endpoint-specific behavior and host-app dependencies replaceable at the documented integration seam.
- Design Clean Architecture around provider replacement, not just folder placement. Keep provider DTOs, SDK/REST calls, API-key configuration, and provider-specific failure details in Data implementations; keep domain contracts and presentation flows provider-neutral. A future server implementation should be registerable at a stable repository/data adapter seam without rewriting Domain or Presentation.
- Distinguish the best design available with today's services from the target server-backed design. Do not present a client-side workaround as atomic or production-equivalent to a server transaction. With direct managed services, model one Auth identity plus related profile documents and optional media as separate resources for the same user; do not create duplicate Auth accounts to imitate profile storage. Keep the current workflow safe with explicit partial-failure recovery, and document the remaining cross-service failure window. When a trusted server exists, prefer one authenticated server operation that coordinates identity, profile, and media writes transactionally or as a server-owned saga.
- Before choosing whether login returns profile data, inspect the actual provider/API contract. For token-based systems, the domain should expose the same session/profile result regardless of whether an adapter maps one combined server response or fetches profile data after authentication. Do not make the Domain depend on a provider response shape.

## 4. Data-source organization and exact names

Inside each feature package, organize first by I/O category:

```text
data/data_source/remote/
  remote_data_source_abstraction.dart
  remote_data_source_implementation.dart

data/data_source/local/
  local_data_source_abstraction.dart
  local_data_source_implementation.dart
```

Use these feature-level names and matching filenames:

- `RemoteDataSourceAbstraction` in `remote_data_source_abstraction.dart`.
- `RemoteDataSourceImplementation` in `remote_data_source_implementation.dart`.
- `LocalDataSourceAbstraction` in `local_data_source_abstraction.dart`.
- `LocalDataSourceImplementation` in `local_data_source_implementation.dart`.

These generic names are scoped to each feature. They do not create one application-wide source shared by unrelated features. Keep each abstraction beside its implementation in the matching folder. Put the feature's related remote operations together as methods on its remote source and related local operations as methods on its local source. Do not name the class after one use case or split a source into one class per button/operation by default; one source can have many methods. Add internal folders only when feature size or complexity genuinely benefits. Keep models and the single feature repository implementation in its established Data sublayer.

Data sources perform I/O through shared network/storage infrastructure. Keep business decisions, response-to-domain mapping, and workflow coordination in their established repository/domain/presentation layers.

- For Dio-backed remote data sources, perform the request and return the raw
  `Response` inside the established result contract, usually
  `Either<Failure, Response>`. Do not map a successful response to `Unit` or a
  domain entity in the data source. The repository validates the response and
  maps it to the operation's domain result.

## 5. Domain results and failure handling

- Reuse the repository's established result contract, commonly `Either<Failure, T>`, and centralized Failure/Error Handler.
- Avoid poker-face error messages. At server boundaries, extract the provider's structured error code and its user-safe message/details from all documented response fields, then map known codes to clear, actionable language. Preserve a meaningful server-provided reason when no specific mapping exists; use a concrete fallback only when the server provides no usable reason. Keep raw payloads, stack traces, credentials, tokens, URLs, and internal implementation details out of user-facing messages.
- `FailureMapper.fromObject` must return an input `Failure` unchanged before mapping other objects. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.
- Put a narrow `try/catch` at the actual operation that can throw, such as a raw network, storage, platform, or parsing call, and map that thrown error through the existing `FailureMapper` with its original stack trace. If an invoked method's contract already returns `Either<Failure, T>` (or another explicit result type), trust that contract: handle or propagate its returned result directly, and do not add a second `try/catch` around the method call just to convert a hypothetical throw into the same result. A method that owns the throwing operation is responsible for mapping its exception at that boundary. Catch malformed response conversion as the established invalid-response failure. Catch injected callbacks only when their contract does not represent failure in a result value and they may genuinely throw. Do not swallow an error or use a broad catch to hide which actual operation failed.
- Consider realistic errors for each operation: network and Dio, HTTP, authentication, malformed/parsing data, storage, file/media, permissions, location, stream, platform, cancellation, and unknown errors where applicable.
- Validate response shape, required values, types, and nested entries. Map malformed responses through the existing failure hierarchy and preserve raw errors/stack traces when supported.
- Explain which existing failure types cover the relevant cases and what new type is truly needed, if any.
- Do not invent parallel feature-specific error systems, swallow relevant failures, or return a success-shaped fallback for a failed operation.
- Return the first relevant `Failure` through `Either<Failure, T>` when an operation fails. Do not collect `List<Failure>` if callers only read the first failure. Keep independent I/O operations as separate methods and coordinate them at the repository. Parallelize only independent `GET` requests; keep writes, mutations, and every other non-`GET` operation sequential. If a parallel `GET` fails and its siblings support cancellation, cancel still-running siblings through their own active `CancelToken`s and return the initiating `Failure`. Sequence dependent `GET` requests as well. Cancellation cannot roll back completed side effects.
- Do not use `Either.fold` for feature flow. Keep both branches easy to read: check `result.isLeft()`, extract the failure with `final Failure failure = result.swap().getOrElse(() => throw Exception());`, handle it, and return; on the success path extract the value with `result.getOrElse(() => throw Exception())`. Keep the repository's result type; this is a control-flow preference, not a reason to replace `Either`.

## 6. Cubit, handler, state, and view boundaries

### Cubits and handlers

- Keep a Cubit/BLoC as coordinator: compose meaningful dependencies, own or coordinate workflow state, and handle straightforward screen actions directly.
- Every Cubit must override `emit` using its concrete state type, return immediately when `isClosed` is true, and call `super.emit(state)` otherwise. Apply this guard in every new and existing Cubit, regardless of any additional lifecycle checks at individual call sites.
- Prefer one screen-scoped Cubit when a screen's transient state should be cleared when that route is removed and recreated. Register it with a factory and create it through the route's `BlocProvider(create: ...)` so the provider owns and closes it. Use `BlocProvider.value` only to expose an already-owned instance to another subtree. Share a Cubit across screens only when those screens intentionally share one workflow state and lifecycle.
- Keep a straightforward workflow in the Cubit when it consists of input validation, feature and shared use-case calls, loading state, and success/failure handling.
- Extract a handler only when a workflow has multiple meaningful algorithm stages or complex coordination such as retries, overlapping requests, stale-result protection, or cleanup that makes the Cubit difficult to follow. Judge complexity by the algorithm, not the file's line count.
- When a handler is justified, give it one coherent workflow responsibility. Do not create a handler per button, field, checkbox, or tiny control, and do not combine unrelated workflows in one handler.
- Use a distinct typed state and the page's `BlocListener` when navigation depends on a completed workflow, such as successful sign-in with loaded user data. Keep simple user-triggered routes and pops in their UI action callbacks instead of adding navigation-only states. If a simple action must finish async work first, return success or failure from that action and let the callback navigate only after success. Do not navigate from a Cubit, handler, or during `build`.
- Keep business and network logic out of widget build methods.
- Prefer `BlocSelector` for state-driven UI updates. Do not default to `BlocBuilder` or `BlocConsumer`; use either only when the same behavior cannot stay clear with `BlocSelector` plus a separate `BlocListener`, and state the concrete reason.

### States

- Default to one state file per feature or Cubit, including its base and workflow-driven navigation states. State files follow the feature/Cubit boundary, not handler or view boundaries.
- When one feature-level Cubit coordinates multiple screens, define one shared abstract or sealed state base named for the feature, then define one screen state class per screen extending that base. Keep each screen's fields and transitions in its screen state class; keep those classes together in the feature state file by default unless an established package convention requires otherwise.
- Splitting state into files merely to match handlers/views is over-engineering by default. Split only when independent state families make one file genuinely hard to navigate, or when Mohamed asks.
- Prefer immutable `Equatable` state with constructors, `copyWith`, and an initial factory when they fit established code.
- Require every field in a state constructor instead of hiding state initialization in constructor defaults. Have the initial factory explicitly pass every field, including `false` and `null` values. A notification, phase, or navigation state that follows an existing state must require `previousState` and copy all inherited state fields from it, so the transition preserves the old state exactly by default. Make any intended field changes explicit in that transition rather than silently dropping prior values.
- For nullable state fields in `copyWith`, use the established `static const _unset = Object()` sentinel pattern. Declare the parameter as `Object? field = _unset`, preserve the current value when it equals `_unset`, and otherwise cast it to the nullable field type. This lets callers pass `null` to clear the value; do not add `clearField` booleans for that distinction.
- Keep state fields only when the UI/workflow consumes or reacts to them. Do not mirror a derived, stable, or non-listened fact owned by another coordinator just to make it visible in state.
- Keep workflow-driven navigation state types together with the base state by default and carry prior state/data using the pattern established by the feature.
- Keep workflow-driven navigation as its own state subtype even when it stays in the same state file. A listener must be able to recognize the transition without inferring it from loading or form fields.

### Lifecycle and async safety

- Consider cleanup for every owned child Cubit/BLoC, controller, subscription, listener, timer, stream, and request.
- Give each active request its own `CancelToken` stored in the owning Cubit's or handler's nullable field. Before replacing/retrying a request, cancel the previous field value, assign `CancelToken()` directly to the field, and pass the field with `!` to the use case; do not create a duplicate local token variable. After awaiting the request, cancel and clear the field in `finally`; guard clearing by identity if overlapping requests can occur. Also cancel it when its owning Cubit/page is disposed. Never cancel a token owned by another layer or caller.
- Before async state updates, consider whether the Cubit is closed, a result is stale, a newer request replaced it, or the operation was cancelled. Prevent emit-after-close and stale-result bugs using the repository's established pattern.
- Use `unawaited` only when a `Future` is intentionally started without blocking the current workflow. Do not add it when the call is synchronous, already returns `void`, or when the current workflow needs its result, ordering, errors, or cleanup; await and handle the future in those cases. `unawaited` does not handle errors by itself.
- Make resource ownership explicit. Do not close dependencies that the feature does not own.

## 7. UI, shared design systems, and motion

- Treat UI quality as part of feature completion, not optional polish after the logic. Review the real screens and all relevant states while reviewing the feature algorithm; update their behavior and presentation together, including loading, validation, empty, error, success, navigation, and permission states where applicable.
- At the start of UI work in a project with no agreed or documented design system, inspect representative app screens and establish a consistent modern direction before building feature screens. Decide shared color and theme tokens, typography, spacing, shape, elevation, components, motion, responsive behavior, and accessibility. Record that app-specific design system in project documentation, implement it through shared theme/components, and apply it consistently to later features. Do not put one app's visual choices in this universal `AGENTS.md`.
- When a project already has a documented or user-agreed visual direction, preserve it and bring the selected feature into that system. Do not invent a page-local style or ask Mohamed to define every routine visual choice.
- Reuse centralized theme colors, `ColorManager`, `ColorScheme`, shared `TextStyles`, form fields, validators, buttons, layout helpers, and animation components before adding local replacements.
- Use the repository's responsive sizing conventions, including ScreenUtil `.r`, `.w`, and `.h` when already established. Consider keyboard/insets, scrolling, small screens, touch targets, semantics/accessibility, contrast, and light/dark themes whenever UI is in scope.
- For consecutive text form fields, give each field a lifecycle-owned
  `FocusNode`. Set intermediate fields to `TextInputAction.next` and explicitly
  request focus on the next node when submitted. Use `TextInputAction.done` for
  the final field; let it dismiss the keyboard or call the form's existing
  submit action. Dispose each node with its screen or screen-scoped Cubit. Keep
  shared fields configurable so other screens preserve their current behavior.
- Prefer content-sized flexible wrappers. Do not give a container a fixed size merely to fill space when its size should follow its children. Use natural layout, intentional padding, constraints, and scrolling. Fixed dimensions need a concrete control or design reason.
- Do not render a separator or reserve layout space for an action/content block that is absent. Conditional UI should collapse naturally with its content.
- Keep screens within one coherent design system. Avoid a page-local theme or shared-field fork unless an intentional design/system change requires one.
- Preserve the established shared animation mechanism. When debugging motion, trace action → callback → Cubit/state → listener → widget/component → ordering/index/flag → completion/reset. Do not guess indices or flags; inspect sibling animations and lifecycle first.
- Do not resurrect a code change that Mohamed explicitly asked to revert/stop unless a newer request authorizes it.
- External packages are allowed when the task benefits from them. Check existing code first and explain the concrete benefit and maintenance, license, platform, and dependency impact before adding one.

## 8. Networking, storage, and dependency registration

- Use the centralized network client/helper, endpoint configuration, interceptors, token handling, and error mapping. Do not add a feature-local client when the shared one is available.
- Treat `Content-Type` as a default: use JSON only when absent; preserve an explicitly provided multipart, streaming, or API-specific content type.
- Use request cancellation where an operation is owned by a page/Cubit or may be superseded.
- Keep secrets in the established configuration/secret mechanism. Do not change endpoints, API keys, or provider behavior that the user has reserved.
- Classify client keys correctly. Firebase client API keys and provider publishable/anonymous keys may be designed for app distribution, but they identify a project and are not authorization; apply provider restrictions, Firebase Security Rules/App Check, and storage/database RLS as applicable. Never ship service-account/Admin credentials, service-role keys, signing secrets, or other privileged secrets in a client app. `--dart-define` and obfuscation do not turn a privileged secret into a safe client key. If the current tools cannot protect an operation without a server, state that limit and keep the privileged operation behind the future server seam.
- Never hash a password in the client before sending it to a managed authentication provider: the client-side hash would become the reusable password credential, while the provider expects the entered password over TLS and performs password verification/storage itself. Never log or persist the password. For a custom server, send it only over TLS and hash/store it on the server with a modern password-hashing scheme such as Argon2id, scrypt, or bcrypt; never store plaintext or use a fast general-purpose hash.
- Treat an OTP as a trusted-server verification challenge. Do not let a production client authoritatively generate, receive, compare, expire, or rate-limit its own OTP; a modified client can inspect or bypass that logic. Use a managed authentication provider or a trusted backend that owns OTP generation, expiry, attempt/resend limits, and verification. Client-side challenge code may support UI prototypes and deterministic local tests only, and must be identified as non-authoritative.
- Use shared cache and secure-storage abstractions. Do not bypass platform/security rules with direct storage calls.
- Register feature dependencies through a feature-level DI function using established lifetimes and composition order. Document host prerequisites and avoid duplicate registration of shared dependencies.

## 9. Navigation and transitions

Use the repository's router and preserve root/branch navigators, shell routes, observers, page keys, matched paths, custom page transitions, transition durations, navigation tracking, and established push/pop/replace/reset semantics. Do not change navigation flags blindly. Before fixing an animation/navigation issue, trace the full route and transition lifecycle and preserve special cases unless the task demonstrates a reason to change them.

- When a screen completes an async operation and then uses `push` while the
  screen remains underneath the new route, keep its loading state active during
  the push. Do not clear loading in the push/navigation listener. Put
  `RouteReturnListener` inside the screen and clear that screen's loading state
  from `onRouteReturn` when the pushed route is popped. Pass the host observer
  into the screen if needed; do not wrap the route in `RouteReturnListener` from
  the router. Keep existing completion behavior for `go`, `pushReplacement`,
  and reset flows that replace or remove the source screen.

## 10. Coding style, verification, and durable notes

- Use documented, supported APIs and integration points. Verify the installed version when behavior depends on the library. If no supported approach satisfies the request, explain the limitation and propose any workaround with its trade-offs; wait for Mohamed's explicit decision before implementing it. Do not bypass library or platform constraints through undocumented behavior.
- Inspect representative files in the selected feature and a nearby feature. Derive the coding fingerprint from the code actually present: type/parameter style, file names, import style, state construction, comments, and formatting. For new features, use the project's established default stack where compatible: Flutter/Dart, BLoC/Cubit, `BlocSelector`, Equatable, DI/GetIt, centralized Dio, `go_router`, and shared responsive/theme utilities.
- Keep code straightforward and easy to refactor. Avoid speculative rewrites, broad cleanup, and reformatting unrelated files.
- Run only checks requested or required by the selected workflow. Prefer targeted format/analyzer/test commands and report their exact results. Keep analyzer results, fake tests, live-service tests, and physical-device validation clearly separate.
- Before handoff, inspect the actual diff; check stale names/imports, prohibited barrel files, DI wiring, and `git diff --check` where applicable. Do not revert changes you did not make or clean unrelated warnings.
- Before editing, make a short checklist from the applicable repository rules, feature conventions, and the user's latest instructions. Before handoff, check each item against the actual diff and use targeted searches for mechanical constraints such as prohibited identifiers or naming. Do not rely on memory alone; report the checks actually performed and resolve conflicts before treating the checklist as complete.
- Report changes, rationale, verification, limitations, and material risks in clear Egyptian Arabic unless another language is requested. Keep technical identifiers and commands exact; use direct, self-contained explanations without unsupported certainty.
- Keep this universal file limited to reusable conventions. If a user later asks to retain feature-specific endpoints, statuses, or product decisions, store them in that feature/repository's own documentation rather than mixing them into these defaults.

## 11. Reusable module implementation standard

Treat a module as a removable, independently understandable boundary. Its
internal screens, route declarations, module-only components, styles, theme
resources, failures, services, and dependency registration belong inside that
module. Keep application-wide routing infrastructure, design tokens, storage,
network clients, shared form fields, and other genuinely cross-module
capabilities with the host application. Do not copy a host capability into a
module just to make its tree look self-contained; document the host contract
and keep the integration seam explicit.

Use this structure as a responsibility guide, not a requirement to create
empty folders:

```text
module/
  core/
    main/                       optional module shell or shared wrapper
    routes/                     module route declarations
    components/                 components shared by this module's features
    controller/                 only for state shared across module routes
    dependency_injection/       module composition and registration
    failures/                   errors owned by this module
    services/                   infrastructure shared inside this module
    styles/                     module-only styling resources
    themes/                     module-only theme resources
  data/                         only when the module owns shared data I/O
    data_source/local/
    data_source/remote/
    models/
    repository_implementation/
  domain/                       only when the module owns shared domain rules
    entities/
    repository_abstraction/
    use_cases/
  features/
    feature_name/
      data/                      only for feature-owned data behavior
      domain/                    only for feature-owned domain behavior
      controller/                feature workflow state and coordination
      screen/
        widgets/                 widgets used only by this feature's screens
      services/                  feature-only lifecycle or platform helpers
      feature_dependency_injection.dart
  README.md
  SERVER_SIDE.md                 only when the module has a server contract
```

- Put behavior at its narrowest real owner. Module-level Data or Domain
  contains capabilities shared by multiple features in that module. A feature
  keeps its own provider I/O and domain behavior inside its corresponding
  layers. A presentation-only feature has no empty Data or Domain folders.
  App-wide shared capabilities remain with the host Core.
- Keep module Core for module-wide responsibilities. Put route declarations,
  shell wrappers, shared route controllers, module dependency composition,
  module-only shared widgets, failures, services, styles, and themes there only when they are used across
  the module. Keep one-feature helpers inside that feature. Do not create a
  second generic Core inside every feature.
- Add a shell route only when it owns a real module-wide wrapper or state
  lifetime. Create shared controllers at that route's boundary; create
  screen-only controllers at the screen route with a factory/provider that
  closes them when that route leaves. Preserve host branch navigators,
  observers, transition rules, and tab state.
- Keep one feature directory cohesive: its controller and state, screens, and
  screen-only widgets stay together. Add a feature service or helper only for
  a distinct responsibility with its own lifecycle or algorithm; do not make
  one handler per control or split every small operation into another file.
- Register feature dependencies beside the feature and compose them through
  one module-level DI function. Register host Core dependencies first, then
  module shared services/data/domain, then each feature's dependencies, and
  finally routes or app composition that resolve them. Keep lifetimes aligned
  with ownership and do not register the same shared dependency twice.
- Do not create Dart barrel files or `export` directives. Import each needed
  class or function directly from its owning source file. DI registration and
  documented route setup form the integration entry points; do not add a
  forwarding public API unless Mohamed asks for one.
- Follow the repository's exact naming and style rules. Use explicit local
  types, keep identifiers in camelCase, preserve established snake_case file
  names, avoid `typedef` by default, and keep ordinary control flow visible.
  Match nearby modules before introducing a new abstraction.
- Model each user-visible asynchronous operation with its own loading state.
  Keep actions mutually exclusive when their side effects must not overlap,
  but derive the shared interaction lock from the individual operation states.
  A screen-wide progress indicator may reflect that derived lock; each button
  spinner, label, and success state must reflect only that button's operation.
  Keep retry, initial-load, save, remove, verify, and navigation busy states
  distinct whenever they represent different work.
- Keep controllers as coordinators. A straightforward action validates input,
  sets its operation state, calls one high-level use case, and maps the typed
  result to state. Extract a handler only when multiple meaningful algorithm
  stages, retries, stale-result checks, or cleanup make the controller hard to
  follow. Do not navigate from a controller or during build.
- Preserve expected failures as typed results. Validate response structure at
  the Data boundary, preserve the originating failure, clean up only resources
  owned by the operation, and keep cancellation and disposal behavior visible.
  Do not use a success-shaped fallback or hide expected failure behind a
  boolean.
- Keep provider SDK calls, DTOs, API keys, and provider-specific error details
  replaceable at the Data boundary. Domain contracts and feature workflows
  should not depend on a server's transport shape. A future server must be
  registerable without rewriting the feature's Domain or Presentation.
- Keep module `README.md` focused on the tree, ownership boundaries, module and
  feature registration order, route/lifecycle rules, host prerequisites, and
  the exact steps for adding a feature. Add `SERVER_SIDE.md` only when needed;
  describe trusted operations, authorization boundaries, migrations, function
  configuration, secret names (never values), deployment order, live-project
  verification, and known gaps. Clearly distinguish repository evidence from
  settings verified on a deployed service.
- Mirror module layers in deterministic test organization. Fake network,
  storage, platform, time, and navigation boundaries; cover success,
  validation, malformed results, each failure and cleanup path, duplicate
  actions, per-action loading, cancellation, disposal, and widget/navigation
  behavior. Report fake tests, live-service checks, and physical-device checks
  separately. Never imply a fake test proves a live deployment or device.
- Before considering the module ready, inspect all owned source and test files,
  trace each user journey from screen input through every owned layer and back
  to the state/navigation result, check direct imports and DI lifetimes, search
  for stale or prohibited files, run the requested test suite, and review the
  actual diff plus `git diff --check`.

## Shopping Core reference

This section records the current `lib/user/core` package map and host integration seams. It is project documentation, not a requirement to create empty folders in another application.

- `components/` contains shared presentation components. Import each component directly from its source file; do not create an export barrel. Widgets read the active `Theme.of(context)` and use ScreenUtil where established. The app root must initialize ScreenUtil. Keep host-owned routes, assets, observers, and controllers documented in `components/README.md`.
- `text_form_fields/` owns reusable fields, field Cubits, and shared field decoration. Use these fields in feature forms instead of creating page-local visual forks. Their transient Cubit state belongs to the field or route that owns its lifetime.
- `failures/` is the shared typed failure model. Map thrown errors at the operation boundary with `FailureMapper`; add a new failure only when the current hierarchy cannot express the case.
- `permissions/` contains the app permission types. `services/local/permission_handler.dart` owns runtime permission checks; permission declarations and real device behavior remain host-platform responsibilities.
- `services/local/cache/cache_helper.dart` with `shared_cache_methods.dart` and `services/local/secure_storage/secure_storage_helper.dart` with `shared_secure_storage_methods.dart` are the app's persistence seams. Keep each helper's core provider operations in its helper class; put shared higher-level behavior in a Dart extension imported by consumers that use those methods. Do not duplicate abstract contracts for methods already implemented by the helper. Keep feature-specific reads in that feature's data source. Repositories may call the shared helper operations directly when they own the workflow. Secure-storage unit tests use the package's in-memory platform fake; native keystore behavior needs device validation.
- `services/local/sqlite/` is the app-owned SQLite helper. Import `sqlite_services.dart`, define tables at the caller, and pass an explicit database name. `SQLiteDatabaseService` owns its connection and can receive a `DatabaseFactory` for tests. Supply an `onUpgrade` callback for column or data migrations; the default upgrade only creates missing tables. CRUD identifiers are validated and values belong in bound arguments. `SQLiteUpdateService` requires a non-empty `where` clause to prevent accidental full-table updates.
- `services/local/location_helper.dart` and `get_images_helper.dart` wrap plugin operations and return typed failures. Unit tests mock plugin boundaries; neither fake tests nor a successful permission request validate physical-device GPS, camera, or gallery configuration.
- `services/remote/` owns the centralized Dio helper, `dio/shared_dio_methods.dart`, and interceptors. Keep its main HTTP operations and private supporting methods in `dio_helper.dart`. Leave the current `SharedDioMethods` extension empty until shared remote behavior is identified; implement future shared remote behavior as an extension. Keep feature-specific endpoints in each feature data source. Keep request-specific authentication in Dio extras, preserve explicitly supplied content types, and keep endpoint/provider configuration in `server_end_points.dart`. Do not introduce generic concurrent-request helpers that can run writes; concurrent work must be proven to consist only of independent GETs and to preserve cancellation/error behavior.
- `services/remote/sse_service/` contains the provider-neutral SSE parser and reconnect stream plus the optional Firebase event adapter. Keep the adapter available when Firebase is not currently used; do not couple the generic parser to Firebase payloads.
- `router/` owns app route paths, observers, and transition rules. Preserve root and branch navigators, `StatefulShellRoute` behavior, transition tracking, and route-specific animation cases when changing navigation.
- `utils/` contains app theme/color/text helpers, formatting and validation utilities, dialog/back helpers, and other small cross-cutting functions. Prefer keeping deterministic formatting and validation logic pure; route UI and plugin work through their existing integration seams.
The deterministic cross-cutting suite lives under `test/core/`. Its README lists the test matrix, fake boundaries, and the platform behaviors that still need device validation.

## Shopping Authentication module reference

This project-specific section records the adopted structure for
`lib/user/modules/authentication/`. It does not change the universal package
layout for other applications.

- Keep the Authentication module organized around `core/`, `data/`, `domain/`,
  and `features/`. Shared route controllers and module components live in
  `core/controller/` and `core/components/`. Shared Authentication Data and Domain
  capabilities stay at the module level; do not create empty layers.
- `core/` owns Authentication-only wrapper code, routes, styles, themes,
  and components. Keep app-wide infrastructure and design resources in
  `lib/user/core/`; move an item into Authentication Core only when it belongs
  exclusively to this module. Preserve the existing `AuthenticationMain`
  behavior when its file is placed under module Core.
- Each Authentication feature owns its screen controller and state, its
  `screen/` files, and screen-specific widgets under `screen/widgets/`.
  Feature-only helpers and services belong inside that feature, in a focused
  folder such as `services/`. Do not create another `core/` inside every
  feature by default.
- Splash is a standalone module that owns startup resolution and its destination
  entity. Its Cubit calls the Splash startup use case. That use case coordinates
  Splash's local repository with Core's current-session and remembered-session
  repository methods. Its repository implementation uses only its local data
  source. Core owns active and remembered session refresh; a remembered session
  stays inactive until the user chooses to continue. It follows the module's
  `data/`, `domain/`, and `presentation/` layer layout, keeps its dependency
  registration in `core/dependency_injection/`, has `SplashMain` under
  `core/main/`, and does not create a one-item `features/` folder. Keep its
  single screen as a `GoRoute`; a module `ShellRoute` is for sibling routes
  that share a wrapper or controller lifecycle. The host router maps Splash
  destinations to app routes.
  The welcome OnBoarding flow is a standalone module at
  `modules/on_boarding/`. It owns its route, local completion preference,
  repository, use case, and presentation. It navigates through a host callback
  and must not import Authentication routes or services. Register it from the
  app composition root. It is one screen, so keep Data, Domain, and Presentation
  directly under the module without a one-item `features/` directory. Phone
  verification remains independently owned.
  Screens after authentication belong to the application area.
- `core/features/refresh_token/` owns current and remembered session refresh,
  token persistence, invalid-session cleanup, and the shared local/remote
  refresh-token data sources. It does not own startup resolution. Authentication
  and Splash call its repository methods through their own high-level use cases.
  `RefreshCurrentSessionUseCase` remains for `TokenManagerInterceptor`. The
  interceptor publishes terminal session-expired failures through Core's
  `SessionExpirationEventChannel`; the Application Cubit listens while its
  shell is mounted, and Application owns the dialog-confirmed logout workflow.
  Register the main Dio instance before resolving refresh and Application
  dependencies so their data sources can reuse `DioHelper` without a
  construction cycle.
- The Authentication `ShellRoute` owns the lifetime of
  `AuthenticationCubit`; leaving that route shell closes it. Preserve the app's
  `StatefulShellRoute` and its tab behavior. Keep feature DI beside each feature
  and aggregate it in
  `core/dependency_injection/authentication_dependency_injection.dart`.
  Import module DI directly from
  `core/dependency_injection/authentication_dependency_injection.dart` and
  register it after its Core prerequisites. Do not create module, layer, feature,
  controller, screen, or component export files; import each needed source file
  directly. Keep `README.md` at the module root as its documentation.
- Authentication-specific design components may use the active application
  theme, but remain in module Core when no other module consumes them. Truly
  shared components and `AppThemes` remain app-owned.

### Conversation timestamps

These rules apply to the Conversations feature's timestamp source and must not
change its sender-time ordering contract.

- Keep `createdAt` as the sender-time ordering value, but generate it from a
  trusted UTC server-time anchor plus monotonic elapsed time rather than the
  device wall clock. Keep `postedAt` server/database-generated. Generate
  `deliveredAt` and other timestamps that the client currently sends from the
  same synchronized feature clock. Store full UTC instants, including date and
  time, and display them in Greenwich/UTC.
- First use a trustworthy server UTC value already returned by the successful
  messages request if the API contract confirms its meaning. Otherwise sync
  once when Conversations first reaches a connected state. Use one lazy clock
  shared across chats, reuse its anchor, and refresh it when a later connected
  response safely supplies a trusted value. Do not create a clock per chat or
  run a periodic timer; calculate the current instant on demand from the anchor
  and a monotonic clock.
- After a successful sync, the clock can continue advancing offline while the
  app process and monotonic source remain alive. After a cold start with no
  network and no persisted trusted anchor, the client cannot guarantee the
  correct UTC instant; document this limit instead of treating the device wall
  clock as trusted.

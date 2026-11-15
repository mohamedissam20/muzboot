# Mohamed's Global Flutter Development Profile

I am a Flutter/Dart developer. These are my default engineering preferences unless I explicitly override them.

## Default stack
- Flutter / Dart
- BLoC / Cubit / flutter_bloc
- BlocSelector
- Equatable
- Dependency Injection / GetIt
- Very Very Clean Architecture
- Dio / centralized DioHelper
- go_router
- flutter_screenutil

## Architecture
Prefer feature-based Very Very Clean Architecture, creating only the layers that own responsibilities for the selected feature. If it has no provider I/O or independent domain behavior because a relied capability owns that work, omit its Data and Domain layers instead of creating empty pass-through layers:
- Data: DataSources, Models/DTOs, Repository Implementations
- Domain: Entities, Repository Contracts, UseCases
- Presentation: Cubits/BLoCs, States, Pages, Widgets
- Core/Shared: reusable infrastructure such as networking, errors, DI, constants, theme, utilities

Reuse existing project infrastructure before introducing new abstractions. Do not put business logic in UI.

When a use case depends on multiple repository abstractions, name its primary, feature-owned dependency with the feature name (for example, `registerRepositoryAbstraction` typed as `RegisterRepositoryAbstraction`). Name secondary dependencies after their canonical owning features. Do not add a facade or rename a contract just to satisfy this naming rule. If the use case only coordinates shared capabilities and its feature owns no repository abstraction, keep the canonical names of those shared dependencies.

### Data sources
Group data-source abstractions and implementations by where they read or write data: remote sources belong in `data/data_source/remote/`, and local sources belong in `data/data_source/local/`. Name the feature-level types `RemoteDataSourceAbstraction` / `RemoteDataSourceImplementation` and `LocalDataSourceAbstraction` / `LocalDataSourceImplementation`, with matching generic filenames. Keep each contract beside its implementation, and put related operations for that source category together as methods on that source. Add more folders within `remote/` or `local/` only when the feature benefits from them.

## State management
Prefer BlocSelector for selective rebuilds.
States normally use immutable variables + Equatable + constructor + copyWith + factory constructors when useful.
Navigation states normally inherit from the base state. A centralized BlocListener near the beginning of the UI handles navigation; the Cubit describes what happened and the UI performs navigation.
Use one state file per feature or Cubit by default, with its base and navigation states together. State files follow the feature/Cubit boundary, not the handler or view boundary. Split only when independent state families make the shared file hard to navigate, or when I explicitly ask for it.

## Cubit lifecycle
Every Cubit must consider cleanup/cancellation in close/onClose as appropriate:
- subscriptions
- timers
- CancelTokens
- controllers
- listeners
- owned resources
Also protect against emit after the Cubit is closed.

## Networking
Use the existing centralized DioHelper.
Content-Type is a default, not an unconditional override:
- absent Content-Type -> application/json
- existing Content-Type -> preserve it exactly

## Error handling
Use the existing centralized scalable Error Handler. For every implementation, identify realistic error categories and tell me which existing error classes cover them and which new classes may be needed. Do not invent parallel feature-specific error systems.
`FailureMapper.fromObject` must return an input `Failure` unchanged as its first check. Call it directly at error boundaries instead of repeating `error is Failure` checks; expected failures still travel as `Either` values.

## UI
Use centralized TextStyles and ColorManager/theme helpers.
Prefer flutter_screenutil `.r`, `.w`, `.h` instead of unnecessary fixed dimensions.

## Navigation
Use go_router and preserve existing routing, observers, navigation tracking, StatefulShellRoute, page keys, CustomTransitionPage, and custom transition behavior unless explicitly changing them.

## General behavior
Inspect existing code and infrastructure first. Preserve project conventions. Prefer production-ready, copy-paste-ready implementations over high-level-only answers.


---
trigger: always_on
description: "Very Very Clean Architecture and feature organization."
---

# Flutter Architecture Rules

Use Very Very Clean Architecture.

Example feature structure when the feature owns all three layers:

Feature
├── Data
│   ├── DataSources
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
8. Keep Data, Domain, Presentation responsibilities explicit where the feature owns those responsibilities.
9. Create only the layers the selected feature needs; omit Data and Domain when it owns no provider I/O or independent domain behavior.
10. Before writing code, inspect the existing architecture and follow its conventions.


---
trigger: always_on
description: "BLoC/Cubit, BlocSelector, state modeling, navigation states, and lifecycle safety."
---

# BLoC / Cubit Rules

Use BLoC/Cubit for state management.

Prefer BlocSelector when only a specific state property is required by a widget.

## State structure

States should normally be immutable and contain:
- state variables
- constructor
- Equatable
- copyWith
- factory constructors when useful

Navigation states should normally extend the base state.

Example:

class ExampleState extends Equatable {
  final bool isLoading;
  final Data? data;

  const ExampleState({
    this.isLoading = false,
    this.data,
  });

  ExampleState copyWith({
    bool? isLoading,
    Data? data,
  }) {
    return ExampleState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
    );
  }

  factory ExampleState.initial() => const ExampleState();

  @override
  List<Object?> get props => [isLoading, data];
}

## Navigation

Use a centralized BlocListener near the beginning of the UI.
The Cubit describes WHAT happened; the UI/BlocListener decides HOW navigation is executed.
Do not scatter navigation calls through Cubit methods without a strong reason.

## Lifecycle

Every Cubit must consider:
- cancellation
- cleanup
- subscriptions
- timers
- controllers
- CancelTokens
- async operations

Override close/onClose as appropriate and clean up owned resources.

Before async emit, consider:
- Is the Cubit still alive?
- Was the request cancelled?
- Is the result stale?
- Could another request have replaced it?
- Could navigation have disposed the Cubit?

Protect state emission after close according to the project's established Cubit pattern.


---
trigger: always_on
description: "Dio/DioHelper networking and Content-Type behavior."
---

# Networking Rules

Use Dio and the project's centralized DioHelper.

Do not create independent Dio clients inside features when centralized networking infrastructure already exists.

## Content-Type

Content-Type is a DEFAULT, not an unconditional override.

If the request has no Content-Type:
    application/json

If the request already has a Content-Type:
    preserve the provided value exactly.

Possible values include:
- application/json
- multipart/form-data
- text/event-stream
- other API-specific values

Never blindly overwrite an existing Content-Type.

## Cancellation

Use Dio CancelToken where appropriate, especially for:
- search
- long-running requests
- streaming
- page-owned requests
- requests owned by a Cubit's lifecycle

When one business operation needs multiple dependent I/O steps to produce one result, expose one use-case/repository operation. Keep the ordered workflow, conditional recovery, and compensation inside the feature's single repository implementation; have the presentation handler call that use case and coordinate validation, loading, cancellation, and UI outcomes. Keep provider calls in data-source methods rather than creating use cases for internal steps or making the handler stitch the sequence together.

Place a narrow `try/catch` at the actual operation that can throw, such as a raw network, storage, platform, or parsing call, and map that thrown error through the existing `FailureMapper` with its original stack trace. If the invoked method already returns `Either<Failure, T>` (or another explicit result type), trust its contract: handle or propagate its returned result directly, without a second `try/catch` around the call to convert a hypothetical throw into the same result. The method that owns the throwing operation is responsible for mapping it at that boundary. Map malformed response conversion to the established invalid-response failure. Catch injected callbacks only when their contract does not represent failure in a result value and they may genuinely throw. Do not swallow errors or use a broad catch that hides the actual failing operation.

Preserve the existing interceptor architecture for authentication, tokens, Content-Type, and error mapping.


---
trigger: always_on
description: "Scalable centralized Error Handler and exhaustive error discovery."
---

# Error Handling Rules

The project uses a centralized, scalable Error Handler reused across projects.

Do not create random feature-specific exception systems.

Treat errors as structured application data and map low-level errors centrally.

## Whenever implementing a feature

Identify realistic errors relevant to the operation and tell me:
1. Which errors can occur.
2. Which existing Error classes should represent them.
3. Which new Error classes may be needed.
4. Where each error should be mapped.
5. Which layer should handle it.

Consider applicable categories:

### Network
- no internet
- connection failure
- connection reset
- DNS/socket failure
- network unavailable

### HTTP
- 400 Bad Request
- 401 Unauthorized
- 403 Forbidden
- 404 Not Found
- 408 Request Timeout
- 409 Conflict
- 429 Too Many Requests
- 5xx Server Errors

### Dio
- connectionTimeout
- sendTimeout
- receiveTimeout
- connectionError
- badResponse
- cancel
- badCertificate
- unknown

### Authentication
- invalid credentials
- expired token
- invalid token
- refresh failure
- unauthorized
- session expired

### Parsing
- invalid JSON
- malformed response
- missing required field
- invalid type
- serialization/deserialization failure

### Storage
- cache failure
- local database failure
- local storage failure
- corrupted data

### File/Media
- file not found
- read/write failure
- upload failure
- invalid media

### Permissions
- denied
- permanently denied
- unavailable

### Location
- unavailable
- permission denied
- timeout
- service disabled

### Stream/SSE
- connection failure
- interruption
- malformed event
- invalid JSON event
- authentication failure
- cancellation
- timeout

### Platform
- platform exception
- unsupported operation
- native API failure

### Unknown
Always provide a safe unknown/unexpected path.

Do not silently ignore relevant error paths.


---
trigger: always_on
description: "Flutter UI styling, theme-aware colors, TextStyles, and ScreenUtil."
---

# UI Rules

Use centralized UI abstractions.

## TextStyles

Prefer existing TextStyles helpers.

Example:

TextStyles.font20Bold(
  context: context,
).copyWith(
  color: ColorManager.themeReverseColor(
    context: context,
  ),
)

Do not create arbitrary TextStyle objects when an existing helper is appropriate.

## Colors

Use ColorManager and theme-aware color helpers.
Avoid hardcoded Colors.white/black when an existing theme-aware abstraction is available.

## Responsive dimensions

Use flutter_screenutil:
- `.r`
- `.w`
- `.h`

Examples:
- 10.r
- 100.w
- 50.h

Avoid unnecessary fixed dimensions.

Before creating new text styles, colors, spacing, radii, or reusable widgets, check the existing design system.


---
trigger: always_on
description: "go_router, navigation tracking, StatefulShellRoute, observers, and custom transitions."
---

# Navigation Rules

Use go_router.

Preserve the existing routing architecture, including when present:
- root navigator
- StatefulShellRoute
- branches
- goBranch
- route observers
- page keys
- matchedLocation
- CustomTransitionPage
- transitionDuration
- push/pop/replace
- navigation history
- NavTracker

## Navigation tracking

Treat branch switches according to the project's established path-transition model. Do not invent a separate branch event if the project intentionally treats branch changes as normal path changes.

Preserve established fromPath/toPath, track, trackPop, and reset semantics unless explicitly changing them.

## Custom animations

Before modifying an animation bug, trace:

User action
→ callback
→ Cubit
→ state
→ BlocListener
→ router
→ observer
→ NavTracker
→ CustomTransitionPage
→ transitionsBuilder
→ animation flags
→ animation completion
→ flag reset

Do not change navigation flags blindly.
Preserve special cases unless there is a demonstrated reason to remove them.


---
trigger: always_on
description: "Project-specific baseline: preserve existing architecture and infrastructure."
---

# Project Baseline Rule

Before modifying this project:

1. Inspect the existing project structure.
2. Search for existing abstractions.
3. Reuse existing implementations when appropriate.
4. Follow existing naming conventions.
5. Follow existing Dependency Injection.
6. Follow existing Error Handler.
7. Follow existing DioHelper/interceptors.
8. Follow existing Cubit/state patterns.
9. Follow existing UI design system.
10. Follow existing go_router/navigation tracking.
11. Only introduce a new abstraction when the existing architecture cannot correctly support the requirement.

Never replace an existing project convention with a personal default without checking the project first.

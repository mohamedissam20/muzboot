---
trigger: always_on
description: "Project-specific Cubit architecture: coordinator Cubit, handler classes, child field Cubits, state immutability, and safe lifecycle cleanup."
---

# State Management Rules

Use Cubit/BLoC for UI state and workflow orchestration.

This project follows a coordinator + handler pattern instead of putting every branch of logic directly inside the Cubit.

## Core pattern used in this app

### 1) Cubit = orchestration layer
The Cubit is responsible for:
- holding the main state
- exposing public methods to the screen
- delegating work to dedicated handler classes
- owning/disposing child resources

Examples in the project:
- `AppCubit` delegates theme, like/unlike, logout, update-user-data, favorites cleanup to handlers.
- `CheckMailCubit` delegates timer, email sending, and code submit logic to handlers.
- `CreateAccountCubit` delegates country/city/location validation and account creation to handlers.

This keeps the Cubit small and readable, while giving each feature a clear responsibility boundary.

### 2) Handler = feature-specific logic
Each handler owns the logic for one concern, such as:
- `ThemeHandler`
- `SendEmailHandler`
- `CodeSubmitHandler`
- `LocationAndAddressHandler`
- `CreateAccountHandler`

The Cubit passes itself into the handler so the handler can:
- read and update UI state variables
- call `emit()` on the parent Cubit
- reuse the same state model without creating a separate global state layer

The Cubit should not become a giant file with every function mixed together.

### 3) UI state variables live on the Cubit
When the screen needs a mutable field that is only relevant for this screen, keep it on the Cubit as direct state.
Examples:
- `bool performAnimation`
- `bool phoneShake`
- `String? selectedCountry`
- `String? selectedCity`
- `LatLng? userLocation`
- `String? myCode`
- `bool clearText`

These values are often read by handlers and updated via `emit(state.copyWith(...))` or direct assignment when they are not part of the formal state model.

### 4) Use child Cubits for field-level validation
When a form field has its own validation, UI state, and error handling, create a dedicated Cubit for that field.
Examples from this project:
- `NameFormFieldCubit`
- `PasswordFormFieldCubit`
- `LocationFormFieldCubit`
- `PhoneFormFieldWithVerificationButtonCubit`

The parent Cubit should own these child Cubits and dispose them in `close()`.

### 5) Prefer forwarding methods
This project follows the pattern:

```dart
void startTimer() => verificationTimerHandler.startTimer();
Future<void> sendMessage({required String email}) =>
    sendEmailHandler.sendMessage(email: email);
```

This exposes a clean public API to the UI while hiding the implementation details.

## State model rules

States should normally be immutable and contain:
- state variables
- constructor
- Equatable
- copyWith
- factory constructors when useful

Navigation states should normally extend the base state.
Use one state file per feature or Cubit by default, keeping its base and navigation states together. State files follow the feature/Cubit boundary, not the handler or view boundary. Do not create a separate state file just because behavior has a separate handler or view. Split only when independent state families make the shared file hard to navigate, or when the user explicitly requests a split.

Example:

```dart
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
```

## Navigation

Use a centralized `BlocListener` near the start of the screen.
The Cubit describes WHAT happened; the UI/BlocListener decides HOW to navigate.
Do not scatter navigation calls through Cubit methods without a strong reason.

## Lifecycle safety

Every Cubit must consider:
- cancellation
- cleanup
- subscriptions
- timers
- controllers
- async requests
- stale results

This project uses the pattern:

```dart
@override
void emit(State state) {
  if (isClosed) return;
  super.emit(state);
}
```

And in `close()` we clean up all owned resources:

```dart
@override
Future<void> close() async {
  subscription?.cancel();
  timer?.cancel();
  handler.dispose();
  childCubit.close();
  await super.close();
}
```

Rules:
- guard `emit()` after close
- dispose handlers and listeners in `close()`
- stop timers/subscriptions when the Cubit is destroyed
- cancel request tokens for any remote API call (`CancelToken`)
- do not rely on `CancelToken` alone to protect state updates; it only cancels the network request, not local emits or timers
- before any async result, listener callback, or post-request side effect, check `if (isClosed) return;`
- avoid stale async results from overwriting current UI state
- if a method triggers `emit`, `showToast`, navigation, or state mutation after an await, always guard it against a closed Cubit

### Required safety pattern

Use both layers together:

```dart
@override
Future<void> close() async {
  subscription?.cancel();
  cancelToken?.cancel();
  timer?.cancel();
  await childCubit.close();
  await super.close();
}

void someAsyncCallback() async {
  if (isClosed) return;

  final result = await useCase.call(
    email: 'user@example.com',
    cancelToken: cancelToken!,
  );

  if (isClosed) return;
  emit(state.copyWith(startLoading: false));
}
```

Important rule:
- `close()` may be async and should `await` child resources when needed.
- Do not rely on `cancelToken` alone, because it cancels the HTTP request but not local emits, timers, listeners, or stale logic.
- `if (isClosed) return;` is still required before async side effects and emits.

This is the project's standard for safe async lifecycle management.

## Widget usage guidance

Prefer `BlocSelector` when a widget only needs one state field.
Use `BlocBuilder` for a wider view of the state.
Use `BlocListener` only for navigation, side effects, and one-time actions.

## Project-specific anti-patterns to avoid

- Putting all logic and use cases directly in the Cubit
- Creating giant, unstructured state files
- Letting screens call `UseCase` directly instead of going through Cubit/handler
- Forgetting to dispose child Cubits or handlers
- Emitting state after the Cubit has closed
- Mixing validation logic, network logic, and navigation logic into the same method without separation

## In one sentence

The app’s Cubit design is: one coordinator Cubit, one or more focused handlers for business logic, child Cubits for field validation, immutable state objects, and strict cleanup for lifecycle safety.

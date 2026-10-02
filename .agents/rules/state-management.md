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

import 'package:equatable/equatable.dart';

class RemindMeStates extends Equatable {
  final bool startLoading;

  const RemindMeStates({
    required this.startLoading,
  });

  factory RemindMeStates.initial() {
    return RemindMeStates(
      startLoading: false,
    );
  }

  RemindMeStates copyWith({
    bool? startLoading,
  }) {
    return RemindMeStates(
      startLoading: startLoading ?? this.startLoading,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
  ];
}

class FailureState extends RemindMeStates {
  FailureState({
    required RemindMeStates previousState,
  }) : super(
    startLoading: previousState.startLoading,
  );
}
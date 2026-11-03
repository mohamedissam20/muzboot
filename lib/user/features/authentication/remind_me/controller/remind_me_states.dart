import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class RemindMeStates extends Equatable {
  final bool startLoading;

  const RemindMeStates({required this.startLoading});

  factory RemindMeStates.initial() {
    return RemindMeStates(startLoading: false);
  }

  RemindMeStates copyWith({bool? startLoading}) {
    return RemindMeStates(startLoading: startLoading ?? this.startLoading);
  }

  @override
  List<Object?> get props => [startLoading];
}

class FailureState extends RemindMeStates {
  final Failure failure;
  final bool shouldGoToLogin;

  const FailureState({required this.failure, this.shouldGoToLogin = false})
    : super(startLoading: false);

  @override
  List<Object?> get props => [...super.props, failure, shouldGoToLogin];
}

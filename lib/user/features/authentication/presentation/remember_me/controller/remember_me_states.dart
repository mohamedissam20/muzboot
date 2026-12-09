import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_entity.dart';

class RememberMeStates extends Equatable {
  final bool startLoading;
  final SessionEntity? sessionEntity;

  const RememberMeStates({required this.startLoading, this.sessionEntity});

  factory RememberMeStates.initial() {
    return const RememberMeStates(startLoading: false);
  }

  RememberMeStates copyWith({
    bool? startLoading,
    SessionEntity? sessionEntity,
  }) {
    return RememberMeStates(
      startLoading: startLoading ?? this.startLoading,
      sessionEntity: sessionEntity ?? this.sessionEntity,
    );
  }

  @override
  List<Object?> get props => [startLoading, sessionEntity];
}

class RememberMeFailureState extends RememberMeStates {
  final Failure failure;
  final bool shouldGoToSignIn;

  const RememberMeFailureState({
    required this.failure,
    required this.shouldGoToSignIn,
  }) : super(startLoading: false);

  @override
  List<Object?> get props => [...super.props, failure, shouldGoToSignIn];
}

class NavigateToHomeAfterSavedAccountActivated extends RememberMeStates {
  final AuthenticationUserEntity authenticationUserEntity;

  const NavigateToHomeAfterSavedAccountActivated({
    required this.authenticationUserEntity,
    required SessionEntity sessionEntity,
  }) : super(startLoading: false, sessionEntity: sessionEntity);

  @override
  List<Object?> get props => [...super.props, authenticationUserEntity];
}

class NavigateToSignInAfterSavedAccountRemoved extends RememberMeStates {
  final Failure? sessionCleanupFailure;

  const NavigateToSignInAfterSavedAccountRemoved({this.sessionCleanupFailure})
    : super(startLoading: false);

  @override
  List<Object?> get props => [...super.props, sessionCleanupFailure];
}

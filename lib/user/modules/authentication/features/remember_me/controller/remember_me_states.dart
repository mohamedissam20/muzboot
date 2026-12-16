import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/session_entity.dart';

class RememberMeStates extends Equatable {
  final bool isLoadingSavedAccount;
  final bool isActivatingSavedAccount;
  final bool isRemovingSavedAccount;
  final SessionEntity? sessionEntity;

  const RememberMeStates({
    this.isLoadingSavedAccount = false,
    this.isActivatingSavedAccount = false,
    this.isRemovingSavedAccount = false,
    this.sessionEntity,
  });

  bool get isAnyActionLoading =>
      isLoadingSavedAccount ||
      isActivatingSavedAccount ||
      isRemovingSavedAccount;

  factory RememberMeStates.initial() {
    return const RememberMeStates();
  }

  RememberMeStates copyWith({
    bool? isLoadingSavedAccount,
    bool? isActivatingSavedAccount,
    bool? isRemovingSavedAccount,
    SessionEntity? sessionEntity,
  }) {
    return RememberMeStates(
      isLoadingSavedAccount:
          isLoadingSavedAccount ?? this.isLoadingSavedAccount,
      isActivatingSavedAccount:
          isActivatingSavedAccount ?? this.isActivatingSavedAccount,
      isRemovingSavedAccount:
          isRemovingSavedAccount ?? this.isRemovingSavedAccount,
      sessionEntity: sessionEntity ?? this.sessionEntity,
    );
  }

  @override
  List<Object?> get props => [
    isLoadingSavedAccount,
    isActivatingSavedAccount,
    isRemovingSavedAccount,
    sessionEntity,
  ];
}

class RememberMeFailureState extends RememberMeStates {
  final Failure failure;
  final bool shouldGoToSignIn;

  const RememberMeFailureState({
    required this.failure,
    required this.shouldGoToSignIn,
  });

  @override
  List<Object?> get props => [...super.props, failure, shouldGoToSignIn];
}

class NavigateToHomeAfterSavedAccountActivated extends RememberMeStates {
  final AuthenticationUserEntity authenticationUserEntity;

  const NavigateToHomeAfterSavedAccountActivated({
    required this.authenticationUserEntity,
    required SessionEntity sessionEntity,
  }) : super(sessionEntity: sessionEntity);

  @override
  List<Object?> get props => [...super.props, authenticationUserEntity];
}

class NavigateToSignInAfterSavedAccountRemoved extends RememberMeStates {
  final Failure? sessionCleanupFailure;

  const NavigateToSignInAfterSavedAccountRemoved({this.sessionCleanupFailure});

  @override
  List<Object?> get props => [...super.props, sessionCleanupFailure];
}

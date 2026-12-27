import 'package:equatable/equatable.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/user_profile_entity.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';

class ApplicationStates extends Equatable {
  static const _unset = Object();

  final bool isLoggingOut;
  final bool isLoadingUserProfile;
  final bool isRestoringSession;
  final UserProfileEntity? userProfileEntity;
  final Failure? userProfileFailure;
  final Failure? sessionRecoveryFailure;

  const ApplicationStates({
    required this.isLoggingOut,
    required this.isLoadingUserProfile,
    required this.isRestoringSession,
    required this.userProfileEntity,
    required this.userProfileFailure,
    required this.sessionRecoveryFailure,
  });

  factory ApplicationStates.initial({
    bool isLoadingUserProfile = false,
    bool isRestoringSession = false,
  }) {
    return ApplicationStates(
      isLoggingOut: false,
      isLoadingUserProfile: isLoadingUserProfile,
      isRestoringSession: isRestoringSession,
      userProfileEntity: null,
      userProfileFailure: null,
      sessionRecoveryFailure: null,
    );
  }

  ApplicationStates copyWith({
    bool? isLoggingOut,
    bool? isLoadingUserProfile,
    bool? isRestoringSession,
    Object? userProfileEntity = _unset,
    Object? userProfileFailure = _unset,
    Object? sessionRecoveryFailure = _unset,
  }) {
    return ApplicationStates(
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      isLoadingUserProfile: isLoadingUserProfile ?? this.isLoadingUserProfile,
      isRestoringSession: isRestoringSession ?? this.isRestoringSession,
      userProfileEntity: userProfileEntity == _unset
          ? this.userProfileEntity
          : userProfileEntity as UserProfileEntity?,
      userProfileFailure: userProfileFailure == _unset
          ? this.userProfileFailure
          : userProfileFailure as Failure?,
      sessionRecoveryFailure: sessionRecoveryFailure == _unset
          ? this.sessionRecoveryFailure
          : sessionRecoveryFailure as Failure?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    isLoggingOut,
    isLoadingUserProfile,
    isRestoringSession,
    userProfileEntity,
    userProfileFailure,
    sessionRecoveryFailure,
  ];
}

class ApplicationAccessTerminated extends ApplicationStates {
  final Failure failure;

  ApplicationAccessTerminated({
    required this.failure,
    required ApplicationStates previousState,
  }) : super(
         isLoggingOut: previousState.isLoggingOut,
         isLoadingUserProfile: previousState.isLoadingUserProfile,
         isRestoringSession: previousState.isRestoringSession,
         userProfileEntity: previousState.userProfileEntity,
         userProfileFailure: previousState.userProfileFailure,
         sessionRecoveryFailure: previousState.sessionRecoveryFailure,
       );

  @override
  List<Object?> get props => <Object?>[...super.props, failure];
}

class NavigateToAuthenticationAfterLogout extends ApplicationStates {
  final LogoutResultEntity logoutResult;

  NavigateToAuthenticationAfterLogout({
    required this.logoutResult,
    required ApplicationStates previousState,
  }) : super(
         isLoggingOut: previousState.isLoggingOut,
         isLoadingUserProfile: previousState.isLoadingUserProfile,
         isRestoringSession: previousState.isRestoringSession,
         userProfileEntity: previousState.userProfileEntity,
         userProfileFailure: previousState.userProfileFailure,
         sessionRecoveryFailure: previousState.sessionRecoveryFailure,
       );

  @override
  List<Object?> get props => <Object?>[...super.props, logoutResult];
}

class NavigateAfterSessionRecovery extends ApplicationStates {
  final AuthenticationUserEntity user;

  NavigateAfterSessionRecovery({
    required this.user,
    required ApplicationStates previousState,
  }) : super(
         isLoggingOut: previousState.isLoggingOut,
         isLoadingUserProfile: previousState.isLoadingUserProfile,
         isRestoringSession: previousState.isRestoringSession,
         userProfileEntity: previousState.userProfileEntity,
         userProfileFailure: previousState.userProfileFailure,
         sessionRecoveryFailure: previousState.sessionRecoveryFailure,
       );

  @override
  List<Object?> get props => <Object?>[...super.props, user];
}

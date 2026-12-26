import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/entities_and_models/user_profile_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';

class ApplicationStates extends Equatable {
  static const _unset = Object();

  final bool isLoggingOut;
  final bool isLoadingUserProfile;
  final UserProfileEntity? userProfileEntity;
  final Failure? userProfileFailure;

  const ApplicationStates({
    required this.isLoggingOut,
    required this.isLoadingUserProfile,
    required this.userProfileEntity,
    required this.userProfileFailure,
  });

  factory ApplicationStates.initial({bool isLoadingUserProfile = false}) {
    return ApplicationStates(
      isLoggingOut: false,
      isLoadingUserProfile: isLoadingUserProfile,
      userProfileEntity: null,
      userProfileFailure: null,
    );
  }

  ApplicationStates copyWith({bool? isLoggingOut, bool? isLoadingUserProfile, Object? userProfileEntity = _unset, Object? userProfileFailure = _unset}) {
    return ApplicationStates(isLoggingOut: isLoggingOut ?? this.isLoggingOut, isLoadingUserProfile: isLoadingUserProfile ?? this.isLoadingUserProfile, userProfileEntity: userProfileEntity == _unset ? this.userProfileEntity : userProfileEntity as UserProfileEntity?, userProfileFailure: userProfileFailure == _unset ? this.userProfileFailure : userProfileFailure as Failure?);
  }

  @override
  List<Object?> get props => <Object?>[isLoggingOut, isLoadingUserProfile, userProfileEntity, userProfileFailure];
}

class ApplicationAccessTerminated extends ApplicationStates {
  final Failure failure;

  ApplicationAccessTerminated({
    required this.failure,
    required ApplicationStates previousState,
  }) : super(
         isLoggingOut: previousState.isLoggingOut,
         isLoadingUserProfile: previousState.isLoadingUserProfile,
         userProfileEntity: previousState.userProfileEntity,
         userProfileFailure: previousState.userProfileFailure,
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
         userProfileEntity: previousState.userProfileEntity,
         userProfileFailure: previousState.userProfileFailure,
       );

  @override
  List<Object?> get props => <Object?>[...super.props, logoutResult];
}

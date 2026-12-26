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

  const ApplicationStates({this.isLoggingOut = false, this.isLoadingUserProfile = false, this.userProfileEntity, this.userProfileFailure});

  factory ApplicationStates.initial({bool isLoadingUserProfile = false}) {
    return ApplicationStates(isLoadingUserProfile: isLoadingUserProfile);
  }

  ApplicationStates copyWith({bool? isLoggingOut, bool? isLoadingUserProfile, Object? userProfileEntity = _unset, Object? userProfileFailure = _unset}) {
    return ApplicationStates(isLoggingOut: isLoggingOut ?? this.isLoggingOut, isLoadingUserProfile: isLoadingUserProfile ?? this.isLoadingUserProfile, userProfileEntity: userProfileEntity == _unset ? this.userProfileEntity : userProfileEntity as UserProfileEntity?, userProfileFailure: userProfileFailure == _unset ? this.userProfileFailure : userProfileFailure as Failure?);
  }

  @override
  List<Object?> get props => <Object?>[isLoggingOut, isLoadingUserProfile, userProfileEntity, userProfileFailure];
}

class ApplicationAccessTerminated extends ApplicationStates {
  final Failure failure;

  const ApplicationAccessTerminated({required this.failure});

  @override
  List<Object?> get props => <Object?>[...super.props, failure];
}

class NavigateToAuthenticationAfterLogout extends ApplicationStates {
  final LogoutResultEntity logoutResult;

  const NavigateToAuthenticationAfterLogout({required this.logoutResult});

  @override
  List<Object?> get props => <Object?>[...super.props, logoutResult];
}

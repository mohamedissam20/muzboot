import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';

abstract class ProfileSetupStates extends Equatable {
  const ProfileSetupStates();

  @override
  List<Object?> get props => [];
}

class ProfileSetupInitial extends ProfileSetupStates {
  const ProfileSetupInitial();
}

class ProfileSetupWorking extends ProfileSetupStates {
  const ProfileSetupWorking();
}

class ProfileSetupFailure extends ProfileSetupStates {
  final String message;

  const ProfileSetupFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class ProfileSetupCompleted extends ProfileSetupStates {
  final CompletedUserProfileEntity profile;

  const ProfileSetupCompleted({required this.profile});

  @override
  List<Object?> get props => [profile];
}

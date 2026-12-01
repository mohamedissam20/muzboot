import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class CompletedUserProfileEntity extends Equatable {
  final UserProfileEntity profile;
  final UserLocationEntity homeLocation;

  const CompletedUserProfileEntity({
    required this.profile,
    required this.homeLocation,
  });

  @override
  List<Object?> get props => [profile, homeLocation];
}

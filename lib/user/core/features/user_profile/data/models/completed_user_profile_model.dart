import 'package:shopping/user/core/features/user_profile/data/models/user_location_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';

class CompletedUserProfileModel {
  final UserProfileModel profile;
  final UserLocationModel homeLocation;

  const CompletedUserProfileModel({
    required this.profile,
    required this.homeLocation,
  });

  factory CompletedUserProfileModel.fromJson(Map<String, dynamic> json) {
    final dynamic profileValue = json['user'];
    final dynamic homeValue = json['home'];
    if (profileValue is! Map<String, dynamic> ||
        homeValue is! Map<String, dynamic>) {
      throw const FormatException('Completed profile response was incomplete');
    }

    return CompletedUserProfileModel(
      profile: UserProfileModel.fromJson(profileValue),
      homeLocation: UserLocationModel.fromJson(homeValue),
    );
  }

  CompletedUserProfileEntity toEntity() => CompletedUserProfileEntity(
    profile: profile.toEntity(),
    homeLocation: homeLocation.toEntity(),
  );
}

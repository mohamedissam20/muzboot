import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class UserProfileLookupEntity extends Equatable {
  final UserProfileEntity? profile;
  final UserLocationEntity? homeLocation;

  const UserProfileLookupEntity({
    required this.profile,
    required this.homeLocation,
  });

  bool get isReady => profile != null && homeLocation != null;

  @override
  List<Object?> get props => [profile, homeLocation];
}

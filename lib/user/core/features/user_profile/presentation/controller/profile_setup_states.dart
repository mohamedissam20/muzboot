import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';

enum ProfileSetupStatus { initial, working, failure, completed }

class ProfileSetupState extends Equatable {
  final ProfileSetupStatus status;
  final double? homeLatitude;
  final double? homeLongitude;
  final String? imagePath;
  final String? imageMimeType;
  final CompletedUserProfileEntity? completedProfile;

  const ProfileSetupState({
    this.status = ProfileSetupStatus.initial,
    this.homeLatitude,
    this.homeLongitude,
    this.imagePath,
    this.imageMimeType,
    this.completedProfile,
  });

  bool get isWorking => status == ProfileSetupStatus.working;

  ProfileSetupState copyWith({
    ProfileSetupStatus? status,
    double? homeLatitude,
    double? homeLongitude,
    bool clearHomeLocation = false,
    String? imagePath,
    String? imageMimeType,
    bool clearImage = false,
    CompletedUserProfileEntity? completedProfile,
    bool clearCompletedProfile = false,
  }) {
    return ProfileSetupState(
      status: status ?? this.status,
      homeLatitude: clearHomeLocation
          ? null
          : homeLatitude ?? this.homeLatitude,
      homeLongitude: clearHomeLocation
          ? null
          : homeLongitude ?? this.homeLongitude,
      imagePath: clearImage ? null : imagePath ?? this.imagePath,
      imageMimeType: clearImage ? null : imageMimeType ?? this.imageMimeType,
      completedProfile: clearCompletedProfile
          ? null
          : completedProfile ?? this.completedProfile,
    );
  }

  factory ProfileSetupState.initial() => const ProfileSetupState();

  @override
  List<Object?> get props => [
    status,
    homeLatitude,
    homeLongitude,
    imagePath,
    imageMimeType,
    completedProfile,
  ];
}

import 'package:equatable/equatable.dart';

class ProfileSetupInputEntity extends Equatable {
  final String fullName;
  final double latitude;
  final double longitude;
  final String? imagePath;
  final String? imageMimeType;

  const ProfileSetupInputEntity({
    required this.fullName,
    required this.latitude,
    required this.longitude,
    required this.imagePath,
    required this.imageMimeType,
  });

  @override
  List<Object?> get props => [
    fullName,
    latitude,
    longitude,
    imagePath,
    imageMimeType,
  ];
}

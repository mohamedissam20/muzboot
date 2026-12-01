import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class UserProfileModel {
  final String id;
  final String fullName;
  final String? imageLink;

  const UserProfileModel({
    required this.id,
    required this.fullName,
    required this.imageLink,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final String fullName = json['full_name'] as String? ?? '';
    final dynamic imageLinkValue = json['image_link'];
    if (id.isEmpty ||
        fullName.trim().isEmpty ||
        (imageLinkValue != null && imageLinkValue is! String)) {
      throw const FormatException('Profile response was incomplete');
    }

    return UserProfileModel(
      id: id,
      fullName: fullName,
      imageLink: imageLinkValue as String?,
    );
  }

  UserProfileEntity toEntity() =>
      UserProfileEntity(id: id, fullName: fullName, imageLink: imageLink);
}

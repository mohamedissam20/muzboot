import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';

class UserLocationModel {
  final String id;
  final String userId;
  final String name;
  final double latitude;
  final double longitude;

  const UserLocationModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory UserLocationModel.fromJson(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final String userId = json['user_id'] as String? ?? '';
    final String name = json['name'] as String? ?? '';
    final dynamic latitudeValue = json['latitude'];
    final dynamic longitudeValue = json['longitude'];
    final double? latitude = latitudeValue is num
        ? latitudeValue.toDouble()
        : null;
    final double? longitude = longitudeValue is num
        ? longitudeValue.toDouble()
        : null;

    if (id.isEmpty ||
        userId.isEmpty ||
        name.isEmpty ||
        latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException('Location response was incomplete');
    }

    return UserLocationModel(
      id: id,
      userId: userId,
      name: name,
      latitude: latitude,
      longitude: longitude,
    );
  }

  UserLocationEntity toEntity() => UserLocationEntity(
    id: id,
    userId: userId,
    name: name,
    latitude: latitude,
    longitude: longitude,
  );
}

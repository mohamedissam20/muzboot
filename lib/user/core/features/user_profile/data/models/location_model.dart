import '../../domain/entities/location_entity.dart';

class LocationModel extends LocationEntity {
  const LocationModel({
    required super.latitude,
    required super.longitude,
    required super.id,
    required super.name,
    required super.written,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    final Object? latitude = json['latitude'];
    final Object? longitude = json['longitude'];
    final Object? id = json['id'];
    final Object? name = json['name'];
    final Object? written = json['written'];

    if ((latitude is! num) ||
        (longitude is! num) ||
        id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        written is! String ||
        written.trim().isEmpty) {
      throw const FormatException('The user profile has an invalid location');
    }

    return LocationModel(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      id: id.trim(),
      name: name.trim(),
      written: written.trim(),
    );
  }

  LocationEntity toEntity() {
    return LocationEntity(
      latitude: latitude,
      longitude: longitude,
      id: id,
      name: name,
      written: written,
    );
  }
}

import '../../domain/entities/searched_location_entity.dart';

class LocationLatLngAndDisplayNameModel
    extends LocationLatLngAndDisplayNameEntity {
  const LocationLatLngAndDisplayNameModel({
    required super.lat,
    required super.lon,
    required super.displayName,
  });

  factory LocationLatLngAndDisplayNameModel.fromJson(
    Map<String, dynamic> json,
  ) {
    double parseCoordinate(String key, double minimum, double maximum) {
      final Object? value = json[key];
      final double? coordinate = value is num
          ? value.toDouble()
          : value is String
          ? double.tryParse(value)
          : null;

      if (coordinate == null ||
          !coordinate.isFinite ||
          coordinate < minimum ||
          coordinate > maximum) {
        throw FormatException(
          'Schema validation failed: "$key" is not a valid coordinate.',
        );
      }

      return coordinate;
    }

    final Object? displayNameValue = json['display_name'];
    if (displayNameValue is! String || displayNameValue.trim().isEmpty) {
      throw const FormatException(
        'Schema validation failed: "display_name" is missing.',
      );
    }

    return LocationLatLngAndDisplayNameModel(
      lat: parseCoordinate('lat', -90, 90),
      lon: parseCoordinate('lon', -180, 180),
      displayName: displayNameValue.trim(),
    );
  }

  LocationLatLngAndDisplayNameEntity toEntity() {
    return LocationLatLngAndDisplayNameEntity(
      lat: lat,
      lon: lon,
      displayName: displayName,
    );
  }
}

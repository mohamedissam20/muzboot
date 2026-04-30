import '../../domain/entities/searched_location_entity.dart';

class LocationLatLngAndDisplayNameModel
    extends LocationLatLngAndDisplayNameEntity {
  LocationLatLngAndDisplayNameModel({
    required super.lat,
    required super.lon,
    required super.displayName,
  });

  factory LocationLatLngAndDisplayNameModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return LocationLatLngAndDisplayNameModel(
      lat: double.tryParse(json['lat'])!,
      lon: double.tryParse(json['lon'])!,
      displayName: json['display_name'],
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

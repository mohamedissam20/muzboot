import '../../domain/entities/searched_location_entity.dart';

class LocationModel extends LocationEntity {
  LocationModel({
    required super.lat,
    required super.lon,
    required super.displayName,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      lat: double.tryParse(json['lat'])!,
      lon: double.tryParse(json['lon'])!,
      displayName: json['display_name'],
    );
  }
}

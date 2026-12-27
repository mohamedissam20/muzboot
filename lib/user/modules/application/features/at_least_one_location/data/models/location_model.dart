import 'package:shopping/user/modules/application/features/at_least_one_location/domain/entities/location_entity.dart';
import 'package:shopping/user/core/utils/json_value_reader.dart';

class LocationModel extends LocationEntity {
  static const String latitudeEndPoint = 'latitude';
  static const String longitudeEndPoint = 'longitude';
  static const String idEndPoint = 'id';
  static const String nameEndPoint = 'name';
  static const String writtenEndPoint = 'written';

  const LocationModel({
    required super.latitude,
    required super.longitude,
    required super.id,
    required super.name,
    required super.written,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    final double latitude = JsonValueReader.requiredDouble(json, latitudeEndPoint);
    final double longitude = JsonValueReader.requiredDouble(json, longitudeEndPoint);

    if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
      throw const FormatException('The saved location response is invalid.');
    }

    return LocationModel(
      latitude: latitude,
      longitude: longitude,
      id: JsonValueReader.requiredString(json, idEndPoint),
      name: JsonValueReader.requiredString(json, nameEndPoint),
      written: JsonValueReader.requiredString(json, writtenEndPoint),
    );
  }
}

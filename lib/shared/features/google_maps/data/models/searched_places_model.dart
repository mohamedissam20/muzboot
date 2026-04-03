import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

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

  Map<String, dynamic> toMap() {
    return {
      UserModel.latEndPoint: lat,
      UserModel.lngEndPoint: lon,
      UserModel.writtenLocationEndPoint: displayName,
    };
  }
}

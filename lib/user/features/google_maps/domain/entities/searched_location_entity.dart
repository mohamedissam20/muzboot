import 'package:equatable/equatable.dart';

class LocationLatLngAndDisplayNameEntity extends Equatable {
  final num lat;
  final num lon;
  final String displayName;

  const LocationLatLngAndDisplayNameEntity({
    required this.lat,
    required this.lon,
    required this.displayName,
  });

  @override
  List<Object?> get props => [lat, lon, displayName];
}

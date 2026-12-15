import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final double latitude;
  final double longitude;
  final String id;
  final String name;
  final String written;

  const LocationEntity({
    required this.latitude,
    required this.longitude,
    required this.id,
    required this.name,
    required this.written,
  });

  @override
  List<Object?> get props => [latitude, longitude, id, name, written];
}

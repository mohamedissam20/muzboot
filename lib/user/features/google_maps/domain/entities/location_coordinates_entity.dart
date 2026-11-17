import 'package:equatable/equatable.dart';

class LocationCoordinatesEntity extends Equatable {
  final double latitude;
  final double longitude;

  const LocationCoordinatesEntity({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

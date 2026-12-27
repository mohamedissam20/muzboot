import 'package:equatable/equatable.dart';

import 'location_coordinates_entity.dart';

class MapSelectionBoundaryEntity extends Equatable {
  final List<LocationCoordinatesEntity> points;
  final String outsideAreaMessage;

  MapSelectionBoundaryEntity({
    required List<LocationCoordinatesEntity> points,
    this.outsideAreaMessage = 'Choose a location inside the allowed area.',
  }) : points = List<LocationCoordinatesEntity>.unmodifiable(points);

  @override
  List<Object?> get props => [points, outsideAreaMessage];
}

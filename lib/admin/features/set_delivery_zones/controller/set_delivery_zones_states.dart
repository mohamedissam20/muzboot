import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SetDeliveryZonesStates extends Equatable {
  static const _unset = Object();

  final MapType mapType;
  final List<LatLng> polygonPoints;
  final int? activeNodeIndex;
  final bool isMovingPolygon;
  final bool areIconsLoaded;

  const SetDeliveryZonesStates({
    required this.mapType,
    this.polygonPoints = const [],
    this.activeNodeIndex,
    this.isMovingPolygon = false,
    this.areIconsLoaded = false,
  });

  factory SetDeliveryZonesStates.initial() {
    return const SetDeliveryZonesStates(mapType: MapType.normal);
  }

  SetDeliveryZonesStates copyWith({
    MapType? mapType,
    List<LatLng>? polygonPoints,
    Object? activeNodeIndex = _unset,
    bool? isMovingPolygon,
    bool? areIconsLoaded,
  }) {
    return SetDeliveryZonesStates(
      mapType: mapType ?? this.mapType,
      polygonPoints: polygonPoints ?? this.polygonPoints,
      activeNodeIndex: activeNodeIndex == _unset
          ? this.activeNodeIndex
          : activeNodeIndex as int?,
      isMovingPolygon: isMovingPolygon ?? this.isMovingPolygon,
      areIconsLoaded: areIconsLoaded ?? this.areIconsLoaded,
    );
  }

  @override
  List<Object?> get props => [
    mapType,
    polygonPoints,
    activeNodeIndex,
    isMovingPolygon,
    areIconsLoaded,
  ];
}

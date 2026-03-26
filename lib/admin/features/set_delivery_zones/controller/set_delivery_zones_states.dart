import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SetDeliveryZonesStates extends Equatable {
  static const _unset = Object();

  final String? hintText;
  final MapType mapType;
  final List<LatLng> polygonPoints;
  final int? activeNodeIndex;
  final bool isMovingPolygon;

  const SetDeliveryZonesStates({
    this.hintText,
    required this.mapType,
    this.polygonPoints = const [],
    this.activeNodeIndex,
    this.isMovingPolygon = false,
  });

  factory SetDeliveryZonesStates.initial() {
    return const SetDeliveryZonesStates(
      hintText: null,
      mapType: MapType.normal,
    );
  }

  SetDeliveryZonesStates copyWith({
    Object? hintText = _unset,
    MapType? mapType,
    List<LatLng>? polygonPoints,
    Object? activeNodeIndex = _unset,
    bool? isMovingPolygon,
  }) {
    return SetDeliveryZonesStates(
      hintText: hintText == _unset ? this.hintText : hintText as String?,
      mapType: mapType ?? this.mapType,
      polygonPoints: polygonPoints ?? this.polygonPoints,
      activeNodeIndex: activeNodeIndex == _unset
          ? this.activeNodeIndex
          : activeNodeIndex as int?,
      isMovingPolygon: isMovingPolygon ?? this.isMovingPolygon,
    );
  }

  @override
  List<Object?> get props => [
    hintText,
    mapType,
    polygonPoints,
    activeNodeIndex,
    isMovingPolygon,
  ];
}

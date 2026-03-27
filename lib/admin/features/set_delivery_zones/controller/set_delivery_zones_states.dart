import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';

class DeliveryZone extends Equatable {
  final String id;
  final String name;
  final Color color;
  final List<LatLng> points;

  const DeliveryZone({
    required this.id,
    required this.name,
    required this.color,
    required this.points,
  });

  DeliveryZone copyWith({
    String? id,
    String? name,
    Color? color,
    List<LatLng>? points,
  }) {
    return DeliveryZone(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      points: points ?? this.points,
    );
  }

  @override
  List<Object?> get props => [id, name, color, points];
}

class SetDeliveryZonesStates extends Equatable {
  static const _unset = Object();

  final MapType mapType;
  final List<DeliveryZone> zones;
  final String? activeZoneId;
  final int? activeNodeIndex;
  final bool isMovingPolygon;
  final bool areIconsLoaded;
  final int activeTabIndex;

  const SetDeliveryZonesStates({
    required this.mapType,
    this.zones = const [],
    this.activeZoneId,
    this.activeNodeIndex,
    this.isMovingPolygon = false,
    this.areIconsLoaded = false,
    this.activeTabIndex = 0,
  });

  factory SetDeliveryZonesStates.initial() {
    return const SetDeliveryZonesStates(mapType: MapType.normal);
  }

  SetDeliveryZonesStates copyWith({
    MapType? mapType,
    List<DeliveryZone>? zones,
    Object? activeZoneId = _unset,
    Object? activeNodeIndex = _unset,
    bool? isMovingPolygon,
    bool? areIconsLoaded,
    int? activeTabIndex,
  }) {
    return SetDeliveryZonesStates(
      mapType: mapType ?? this.mapType,
      zones: zones ?? this.zones,
      activeZoneId: activeZoneId == _unset
          ? this.activeZoneId
          : activeZoneId as String?,
      activeNodeIndex: activeNodeIndex == _unset
          ? this.activeNodeIndex
          : activeNodeIndex as int?,
      isMovingPolygon: isMovingPolygon ?? this.isMovingPolygon,
      areIconsLoaded: areIconsLoaded ?? this.areIconsLoaded,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
    );
  }

  @override
  List<Object?> get props => [
    mapType,
    zones,
    activeZoneId,
    activeNodeIndex,
    isMovingPolygon,
    areIconsLoaded,
    activeTabIndex,
  ];
}

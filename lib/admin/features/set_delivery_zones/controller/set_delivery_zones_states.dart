import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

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

class DeliveryZoneModel extends DeliveryZone {
  static const String idEndPoint = 'id';
  static const String nameEndPoint = 'name';
  static const String colorEndPoint = 'color';
  static const String pointsEndPoint = 'points';

  const DeliveryZoneModel({
    required super.id,
    required super.name,
    required super.color,
    required super.points,
  });

  factory DeliveryZoneModel.fromJson(dynamic json) {
    // Backward compatibility: old payload was a plain list of [lat, lng].
    if (json is List) {
      return DeliveryZoneModel(
        id: '',
        name: 'zone',
        color: Colors.blue,
        points: json
            .map((point) => LatLng(point[0] as double, point[1] as double))
            .toList(),
      );
    }

    final map = json as Map<String, dynamic>;
    final rawPoints = map[pointsEndPoint] as List;
    return DeliveryZoneModel(
      id: (map[idEndPoint] as String?) ?? '',
      name: (map[nameEndPoint] as String?) ?? 'zone',
      color: _parseColor(map[colorEndPoint]),
      points: rawPoints
          .map((point) => LatLng(point[0] as double, point[1] as double))
          .toList(),
    );
  }

  dynamic toJson({bool legacyArrayFormat = true}) {
    final pointsJson = points
        .map((point) => [point.latitude, point.longitude])
        .toList();

    if (legacyArrayFormat) {
      return pointsJson;
    }

    return {
      idEndPoint: id,
      nameEndPoint: name,
      colorEndPoint: color.toARGB32(),
      pointsEndPoint: pointsJson,
    };
  }

  static Color _parseColor(dynamic rawColor) {
    if (rawColor is int) {
      return Color(rawColor);
    }
    if (rawColor is String) {
      final cleaned = rawColor.replaceFirst('#', '');
      final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      final value = int.tryParse(normalized, radix: 16);
      if (value != null) {
        return Color(value);
      }
    }
    return Colors.blue;
  }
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

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';

import '../../../admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';

class BrandDeliveryEntity extends Equatable {
  final int deliveryTimeFrom;
  final int deliveryTimeTo;
  final double deliveryFee;
  final List<DeliveryZone> deliveryZones;

  const BrandDeliveryEntity({
    required this.deliveryTimeFrom,
    required this.deliveryTimeTo,
    required this.deliveryFee,
    required this.deliveryZones,
  });

  @override
  List<Object?> get props => [
    deliveryTimeFrom,
    deliveryTimeTo,
    deliveryFee,
    deliveryZones,
  ];
}

class BrandDeliveryModel extends BrandDeliveryEntity {
  static const String deliveryTimeFromEndPoint = 'delivery_time_from';
  static const String deliveryTimeToEndPoint = 'delivery_time_to';
  static const String deliveryFeeEndPoint = 'delivery_fee';
  static const String deliveryZonesEndPoint = 'delivery_zones';

  const BrandDeliveryModel({
    required super.deliveryTimeFrom,
    required super.deliveryTimeTo,
    required super.deliveryFee,
    required super.deliveryZones,
  });

  factory BrandDeliveryModel.fromJson(Map<String, dynamic> json) {
    final rawZones = (json[deliveryZonesEndPoint] as List?) ?? const [];
    return BrandDeliveryModel(
      deliveryTimeFrom: json[deliveryTimeFromEndPoint],
      deliveryTimeTo: json[deliveryTimeToEndPoint],
      deliveryFee: json[deliveryFeeEndPoint],
      deliveryZones: rawZones.map(_zoneFromJson).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      deliveryTimeFromEndPoint: deliveryTimeFrom,
      deliveryTimeToEndPoint: deliveryTimeTo,
      deliveryFeeEndPoint: deliveryFee,
      // Firestore does not allow nested arrays, so each point is a map.
      deliveryZonesEndPoint: deliveryZones
          .map(
            (zone) => {
              'id': zone.id,
              'name': zone.name,
              'color': zone.color.toARGB32(),
              'points': zone.points
                  .map(
                    (point) => {
                      'lat': point.latitude,
                      'lng': point.longitude,
                    },
                  )
                  .toList(),
            },
          )
          .toList(),
    };
  }

  static DeliveryZone _zoneFromJson(dynamic rawZone) {
    if (rawZone is DeliveryZone) return rawZone;

    // Legacy format: zone was a direct list of [lat, lng] points.
    if (rawZone is List) {
      return DeliveryZone(
        id: '',
        name: 'zone',
        color: Colors.blue,
        points: rawZone.map(_pointFromJson).toList(),
      );
    }

    final map = rawZone as Map<String, dynamic>;
    final rawPoints = (map['points'] as List?) ?? const [];

    return DeliveryZone(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? 'zone',
      color: _parseColor(map['color']),
      points: rawPoints.map(_pointFromJson).toList(),
    );
  }

  static LatLng _pointFromJson(dynamic rawPoint) {
    if (rawPoint is LatLng) return rawPoint;

    if (rawPoint is List && rawPoint.length >= 2) {
      return LatLng(
        (rawPoint[0] as num).toDouble(),
        (rawPoint[1] as num).toDouble(),
      );
    }

    final map = rawPoint as Map<String, dynamic>;
    return LatLng(
      (map['lat'] as num).toDouble(),
      (map['lng'] as num).toDouble(),
    );
  }

  static Color _parseColor(dynamic rawColor) {
    if (rawColor is int) return Color(rawColor);
    if (rawColor is String) {
      final cleaned = rawColor.replaceFirst('#', '');
      final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      final value = int.tryParse(normalized, radix: 16);
      if (value != null) return Color(value);
    }
    return Colors.blue;
  }
}

class BrandEntity extends Equatable {
  final String? brandId;
  final String brandName;
  final String brandImage;
  final String brandCoverImage;
  final String brandDescription;
  final String brandPhone;
  final String brandCountryKey;
  final String brandCountryCode;
  final String brandEmail;
  final LatLng brandLatLng;
  final String brandWrittenLocation;
  final BrandDeliveryEntity brandDelivery;
  final bool isBrandVerified;
  final double brandOrdersRate;
  final double brandRank;
  final bool isBrandOpen;
  final PartitionEntity brandPartition;

  const BrandEntity({
    required this.brandId,
    required this.brandName,
    required this.brandImage,
    required this.brandCoverImage,
    required this.brandDescription,
    required this.brandPhone,
    required this.brandCountryKey,
    required this.brandCountryCode,
    required this.brandEmail,
    required this.brandLatLng,
    required this.brandWrittenLocation,
    required this.brandDelivery,
    required this.isBrandVerified,
    required this.brandOrdersRate,
    required this.brandRank,
    required this.brandPartition,
    required this.isBrandOpen,
  });

  @override
  List<Object?> get props => [
    brandId,
    brandName,
    brandImage,
    brandCoverImage,
    brandDescription,
    brandPhone,
    brandCountryKey,
    brandCountryCode,
    brandEmail,
    brandLatLng,
    brandWrittenLocation,
    brandDelivery,
    isBrandVerified,
    brandOrdersRate,
    brandRank,
    brandPartition,
    isBrandOpen,
  ];
}
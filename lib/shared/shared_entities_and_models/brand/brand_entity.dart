import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';

import '../../../admin/features/set_delivery_zones/controller/set_delivery_zones_states.dart';

class BrandDeliveryEntity extends Equatable {
  final String deliveryPeriod;
  final double brandFee;
  final List<DeliveryZone> deliveryZones;

  const BrandDeliveryEntity({
    required this.deliveryPeriod,
    required this.brandFee,
    required this.deliveryZones,
  });

  @override
  List<Object?> get props => [
    deliveryPeriod,
    brandFee,
    deliveryZones,
  ];
}

class BrandDeliveryModel extends BrandDeliveryEntity {
  static const String deliveryPeriodEndPoint = 'delivery_period';
  static const String brandFeeEndPoint = 'brand_fee';
  static const String deliveryZonesEndPoint = 'delivery_zones';

  const BrandDeliveryModel({
    required super.deliveryPeriod,
    required super.brandFee,
    required super.deliveryZones,
  });

  factory BrandDeliveryModel.fromJson(Map<String, dynamic> json) {
    return BrandDeliveryModel(
      deliveryPeriod: json[deliveryPeriodEndPoint],
      brandFee: json[brandFeeEndPoint],
      deliveryZones: (json[deliveryZonesEndPoint] as List)
          .map((zone) => DeliveryZoneModel.fromJson(zone))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      deliveryPeriodEndPoint: deliveryPeriod,
      brandFeeEndPoint: brandFee,
      deliveryZonesEndPoint: deliveryZones
          .map(
            (zone) => DeliveryZoneModel(
              id: zone.id,
              name: zone.name,
              points: zone.points,
              color: zone.color,
            ).toJson(),
          )
          .toList(),
    };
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
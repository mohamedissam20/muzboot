import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';

import '../../../home/data/models/partition_model.dart';

class BrandModel extends BrandEntity {
  static const String brandIdEndPoint = 'brand_id';
  static const String brandNameEndPoint = 'brand_name';
  static const String brandImageEndPoint = 'brand_image';
  static const String brandCoverImageEndPoint = 'brand_cover_image';
  static const String brandDescriptionEndPoint = 'brand_description';
  static const String brandPhoneEndPoint = 'brand_phone';
  static const String brandCountryKeyEndPoint = 'brand_country_key';
  static const String brandCountryCodeEndPoint = 'brand_country_code';
  static const String brandEmailEndPoint = 'brand_email';
  static const String brandLatLngEndPoint = 'brand_lat_lng';
  static const String brandWrittenLocationEndPoint = 'brand_written_location';
  static const String brandDeliveryEndPoint = 'brand_delivery';
  static const String isBrandVerifiedEndPoint = 'is_brand_verified';
  static const String brandOrdersRateEndPoint = 'brand_orders_rate';
  static const String brandRankEndPoint = 'brand_rank';
  static const String isBrandOpenEndPoint = 'is_brand_open';
  static const String brandPartitionEndPoint = 'brand_partition';

  const BrandModel({
    required super.brandId,
    required super.brandName,
    required super.brandImage,
    required super.brandCoverImage,
    required super.brandDescription,
    required super.brandPhone,
    required super.brandCountryKey,
    required super.brandCountryCode,
    required super.brandEmail,
    required super.brandLatLng,
    required super.brandWrittenLocation,
    required super.brandDelivery,
    required super.isBrandVerified,
    required super.brandOrdersRate,
    required super.brandRank,
    required super.brandPartition,
    required super.isBrandOpen,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      brandId: json[brandIdEndPoint],
      brandName: json[brandNameEndPoint],
      brandImage: json[brandImageEndPoint],
      brandCoverImage: json[brandCoverImageEndPoint],
      brandDescription: json[brandDescriptionEndPoint],
      brandPhone: json[brandPhoneEndPoint],
      brandCountryKey: json[brandCountryKeyEndPoint],
      brandCountryCode: json[brandCountryCodeEndPoint],
      brandEmail: json[brandEmailEndPoint],
      brandLatLng: json[brandLatLngEndPoint] is LatLng
          ? json[brandLatLngEndPoint]
          : LatLng.fromJson(json[brandLatLngEndPoint])!,
      brandWrittenLocation: json[brandWrittenLocationEndPoint],
      brandDelivery: BrandDeliveryModel.fromJson(json[brandDeliveryEndPoint]),
      isBrandVerified: json[isBrandVerifiedEndPoint],
      brandOrdersRate: json[brandOrdersRateEndPoint],
      brandRank: json[brandRankEndPoint],
      isBrandOpen: json[isBrandOpenEndPoint],
      brandPartition: PartitionModel.fromJson(json[brandPartitionEndPoint]),
    );
  }

  BrandModel copyWith({
    String? brandId,
    String? brandName,
    String? brandImage,
    String? brandCoverImage,
    String? brandDescription,
    String? brandPhone,
    String? brandCountryKey,
    String? brandCountryCode,
    String? brandEmail,
    LatLng? brandLatLng,
    String? brandWrittenLocation,
    BrandDeliveryModel? brandDelivery,
    bool? isBrandVerified,
    double? brandOrdersRate,
    double? brandRank,
    bool? isBrandOpen,
    PartitionModel? brandPartition,
  }) {
    return BrandModel(
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      brandImage: brandImage ?? this.brandImage,
      brandCoverImage: brandCoverImage ?? this.brandCoverImage,
      brandDescription: brandDescription ?? this.brandDescription,
      brandPhone: brandPhone ?? this.brandPhone,
      brandCountryKey: brandCountryKey ?? this.brandCountryKey,
      brandCountryCode: brandCountryCode ?? this.brandCountryCode,
      brandEmail: brandEmail ?? this.brandEmail,
      brandLatLng: brandLatLng ?? this.brandLatLng,
      brandWrittenLocation: brandWrittenLocation ?? this.brandWrittenLocation,
      brandDelivery: brandDelivery ?? this.brandDelivery,
      isBrandVerified: isBrandVerified ?? this.isBrandVerified,
      brandOrdersRate: brandOrdersRate ?? this.brandOrdersRate,
      brandRank: brandRank ?? this.brandRank,
      isBrandOpen: isBrandOpen ?? this.isBrandOpen,
      brandPartition: brandPartition ?? this.brandPartition,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      brandIdEndPoint: brandId,
      brandNameEndPoint: brandName,
      brandImageEndPoint: brandImage,
      brandDescriptionEndPoint: brandDescription,
      brandPhoneEndPoint: brandPhone,
      brandCountryKeyEndPoint: brandCountryKey,
      brandCountryCodeEndPoint: brandCountryCode,
      brandEmailEndPoint: brandEmail,
      brandLatLngEndPoint: brandLatLng.toJson(),
      brandWrittenLocationEndPoint: brandWrittenLocation,
      brandDeliveryEndPoint: BrandDeliveryModel(
        deliveryTimeFrom: brandDelivery.deliveryTimeFrom,
        deliveryTimeTo: brandDelivery.deliveryTimeTo,
        deliveryFee: brandDelivery.deliveryFee,
        deliveryZones: brandDelivery.deliveryZones,
      ).toMap(),
      isBrandVerifiedEndPoint: isBrandVerified,
      brandOrdersRateEndPoint: brandOrdersRate,
      brandRankEndPoint: brandRank,
      isBrandOpenEndPoint: isBrandOpen,
      brandPartitionEndPoint: PartitionModel(
        partitionId: brandPartition.partitionId,
        partitionName: brandPartition.partitionName,
        partitionImage: brandPartition.partitionImage,
      ).toMap(),
      brandCoverImageEndPoint: brandCoverImage,
    };
  }
  

  factory BrandModel.fromEntity(BrandEntity entity) {
    return BrandModel(
      brandId: entity.brandId,
      brandName: entity.brandName,
      brandImage: entity.brandImage,
      brandCoverImage: entity.brandCoverImage,
      brandDescription: entity.brandDescription,
      brandPhone: entity.brandPhone,
      brandCountryKey: entity.brandCountryKey,
      brandCountryCode: entity.brandCountryCode,
      brandEmail: entity.brandEmail,
      brandLatLng: entity.brandLatLng,
      brandWrittenLocation: entity.brandWrittenLocation,
      brandDelivery: entity.brandDelivery,
      isBrandVerified: entity.isBrandVerified,
      brandOrdersRate: entity.brandOrdersRate,
      brandRank: entity.brandRank,
      isBrandOpen: entity.isBrandOpen,
      brandPartition: entity.brandPartition,
    );
  }
}

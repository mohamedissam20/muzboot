import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_entity.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';


class OfferEntity extends Equatable{
  final String? offerId;
  final List<OfferProductEntity> offerProducts;
  final String offerName;
  final String? offerDescription;
  final num offerNewPrice;
  final DateTime? offerExpirationDate;
  final num? offerMaxPieces;
  final PartitionEntity offerPartition;
  final BrandEntity offerBrand;
  final num offerFullStars;
  final num offerHalfStars;
  final num offerEmptyStars;

  const OfferEntity({
    required this.offerId,
    required this.offerProducts,
    required this.offerName,
    required this.offerDescription,
    required this.offerNewPrice,
    required this.offerExpirationDate,
    required this.offerMaxPieces,
    required this.offerPartition,
    required this.offerBrand,
    required this.offerFullStars,
    required this.offerHalfStars,
    required this.offerEmptyStars,
  });

  @override
  List<Object?> get props => [
    offerId,
    offerProducts,
    offerName,
    offerDescription,
    offerNewPrice,
    offerExpirationDate,
    offerMaxPieces,
    offerPartition,
    offerBrand,
    offerFullStars,
    offerHalfStars,
    offerEmptyStars,
  ];
}
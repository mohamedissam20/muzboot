import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import 'offer_product_with_real_products_values.dart';

class OfferWithRealProductsValues extends RealValuesAbstractClass{
  final String offerId;
  final List<OfferProductWithRealProductsValues> offerProducts;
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

  OfferWithRealProductsValues({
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
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_entity.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';
import '../product_models/product_address_headers_model.dart';
import 'offer_product_model.dart';

class OfferModel extends OfferEntity {
  static const String offerIdEndPoint = "offer_id";
  static const String offerProductsEndPoint = "offer_products";
  static const String offerNameEndPoint = "offer_name";
  static const String offerDescriptionEndPoint = "offer_description";
  static const String offerNewPriceEndPoint = 'offer_new_price';
  static const String offerExpirationDateEndPoint = 'offer_expiration_date';
  static const String offerMaxPiecesEndPoint = 'offer_max_pieces';
  static const String offerPartitionEndPoint = "offer_partition";
  static const String offerBrandEndPoint = "offer_brand";
  static const String offerFullStarsEndPoint = 'offer_full_stars';
  static const String offerHalfStarsEndPoint = 'offer_half_stars';
  static const String offerEmptyStarsEndPoint = 'offer_empty_stars';

  const OfferModel({
    required super.offerId,
    required super.offerProducts,
    required super.offerName,
    required super.offerDescription,
    required super.offerNewPrice,
    required super.offerExpirationDate,
    required super.offerMaxPieces,
    required super.offerPartition,
    required super.offerBrand,
    required super.offerFullStars,
    required super.offerHalfStars,
    required super.offerEmptyStars,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      offerId: json[offerIdEndPoint],
      offerProducts: List<Map<String, dynamic>>.from(
        json[offerProductsEndPoint],
      ).map((x) => OfferProductModel.fromJson(x)).toList(),
      offerName: json[offerNameEndPoint],
      offerDescription: json[offerDescriptionEndPoint],
      offerNewPrice: json[offerNewPriceEndPoint],
      offerExpirationDate: json[offerExpirationDateEndPoint],
      offerMaxPieces: json[offerMaxPiecesEndPoint],
      offerPartition: PartitionModel.fromJson(json[offerPartitionEndPoint]),
      offerBrand: BrandModel.fromJson(json[offerBrandEndPoint]),
      offerFullStars: json[offerFullStarsEndPoint],
      offerHalfStars: json[offerHalfStarsEndPoint],
      offerEmptyStars: json[offerEmptyStarsEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      offerIdEndPoint: offerId,
      offerProductsEndPoint: offerProducts.map((e) {
        return OfferProductModel(
          productAddressHeadersEntity: ProductAddressHeadersModel(
            productPartition: e.productAddressHeadersEntity.productPartition,
            productBrand: e.productAddressHeadersEntity.productBrand,
            productCategory: e.productAddressHeadersEntity.productCategory,
            productId: e.productAddressHeadersEntity.productId,
          ),
          offerProductOfferPieces: e.offerProductOfferPieces,
          productSpecifies: e.productSpecifies,
          productAdditions: e.productAdditions,
        ).toMap();
      }).toList(),
      offerNameEndPoint: offerName,
      offerDescriptionEndPoint: offerDescription,
      offerNewPriceEndPoint: offerNewPrice,
      offerExpirationDateEndPoint: offerExpirationDate
          ?.toUtc()
          .toIso8601String(),
      offerMaxPiecesEndPoint: offerMaxPieces,
      offerPartitionEndPoint: PartitionModel.fromEntity(offerPartition).toMap(),
      offerBrandEndPoint: BrandModel.fromEntity(offerBrand).toMap(),
      offerFullStarsEndPoint: offerFullStars,
      offerHalfStarsEndPoint: offerHalfStars,
      offerEmptyStarsEndPoint: offerEmptyStars,
    };
  }
}

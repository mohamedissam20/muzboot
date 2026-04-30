import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';

import '../../../domain/entities/offer_entities/offer_product_entity.dart';

class OfferProductModel extends OfferProductEntity {
  static const String offerProductEndPoint = "offer_product";
  static const String offerProductOfferPiecesEndPoint =
      "offer_product_offer_pieces";

  const OfferProductModel({
    required super.productAddressHeadersEntity,
    required super.offerProductOfferPieces,
    required super.productSpecifies,
    required super.productAdditions,
  });

  factory OfferProductModel.fromJson(Map<String, dynamic> json) {
    return OfferProductModel(
      productAddressHeadersEntity: ProductAddressHeadersModel.fromJson(
        Map<String, dynamic>.of(json[offerProductEndPoint]),
      ),
      offerProductOfferPieces: json[offerProductOfferPiecesEndPoint],
      productSpecifies: json[ProductModel.productSpecifiesEndPoint],
      productAdditions: json[ProductModel.productAdditionsEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      offerProductEndPoint: ProductAddressHeadersModel(
        productId: productAddressHeadersEntity.productId,
        productPartition: productAddressHeadersEntity.productPartition,
        productBrand: productAddressHeadersEntity.productBrand,
        productCategory: productAddressHeadersEntity.productCategory,
      ).toMap(),
      offerProductOfferPiecesEndPoint: offerProductOfferPieces,
      ProductModel.productSpecifiesEndPoint: productSpecifies,
      ProductModel.productAdditionsEndPoint: productAdditions,
    };
  }

  OfferProductEntity toEntity() {
    return OfferProductEntity(
      productAddressHeadersEntity: productAddressHeadersEntity,
      offerProductOfferPieces: offerProductOfferPieces,
      productSpecifies: productSpecifies,
      productAdditions: productAdditions,
    );
  }
}

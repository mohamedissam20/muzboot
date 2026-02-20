import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

import 'offer_product_entity.dart';

class OfferProductModel extends OfferProductEntity{

  static const String offerProductEndPoint = "offer_product";
  static const String offerProductOfferPiecesEndPoint = "offer_product_offer_pieces";

  const OfferProductModel({
    required super.productAddressHeadersEntity,
    required super.offerProductOfferPieces,
    required super.productSpecifies,
    required super.productAdditions,
  });

  factory OfferProductModel.fromJson(Map<String, dynamic> json) {
    return OfferProductModel(
      productAddressHeadersEntity : ProductAddressHeadersModel.fromJson(
        Map<String, dynamic>.of(json[offerProductEndPoint]),
      ),
      offerProductOfferPieces : json[offerProductOfferPiecesEndPoint],
      productSpecifies : json[ProductModel.productSpecifiesEndPoint],
      productAdditions : json[ProductModel.productAdditionsEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      offerProductEndPoint : ProductAddressHeadersModel(
        productId: productAddressHeadersEntity.productId,
        productPartition: productAddressHeadersEntity.productPartition,
        productBrand: productAddressHeadersEntity.productBrand,
        productCategory: productAddressHeadersEntity.productCategory,
      ).toMap(),
      offerProductOfferPiecesEndPoint: offerProductOfferPieces,
      ProductModel.productSpecifiesEndPoint : productSpecifies,
      ProductModel.productAdditionsEndPoint : productAdditions,
    };
  }
}
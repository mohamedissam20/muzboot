import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';

import '../../../../../utils/app_constants.dart';
import '../product_models/product_address_headers_model.dart';
import 'offer_model.dart';
import '../../../domain/entities/abstract_classes/cart_item.dart';

class CartOfferModel extends CartOfferEntity {
  static const offerAddressHeadersEndPoint = "offer_address_headers";

  const CartOfferModel({
    required super.offerAddressHeaders,
    required super.offerProducts,
    required super.itemQuantity,
    required super.itemNotes,
    required super.cartItemId,
  });

  factory CartOfferModel.fromJson(Map<String, dynamic> json) {
    return CartOfferModel(
      offerAddressHeaders: OfferAddressHeadersModel.fromJson(
        json[offerAddressHeadersEndPoint],
      ),
      offerProducts: List<Map<String, dynamic>>.from(
        json[OfferModel.offerProductsEndPoint],
      ).map((x) => OfferProductModel.fromJson(x)).toList(),
      itemQuantity: json[CartItem.itemQuantityEndPoint],
      itemNotes: json[CartItem.itemNotesEndPoint],
      cartItemId: json[CartItem.itemIdEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      offerAddressHeadersEndPoint: OfferAddressHeadersModel(
        offerPartition: offerAddressHeaders.offerPartition,
        offerBrand: offerAddressHeaders.offerBrand,
        offerId: offerAddressHeaders.offerId,
      ).toMap(),
      OfferModel.offerProductsEndPoint: offerProducts.map((e) {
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
      CartItem.itemQuantityEndPoint: itemQuantity,
      CartItem.itemNotesEndPoint: itemNotes,
      CartItem.itemIdEndPoint: cartItemId,
      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated: true,
    };
  }

  CartOfferEntity toEntity() {
    return CartOfferEntity(
      offerAddressHeaders: offerAddressHeaders,
      offerProducts: offerProducts,
      itemQuantity: itemQuantity,
      itemNotes: itemNotes,
      cartItemId: cartItemId,
    );
  }
}

import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/cart_item.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/product/cart_product_entity.dart';

import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

class CartProductModel extends CartProductEntity {
  static const productAddressHeadersEndPoint = "product_address_headers";

  const CartProductModel({
    required super.productAddressHeaders,
    required super.productSpecifies,
    required super.productAdditions,
    required super.itemQuantity,
    required super.itemNotes,
    required super.cartItemId,
  });

  factory CartProductModel.fromJson(Map<String, dynamic> json) {
    return CartProductModel(
      productAddressHeaders: ProductAddressHeadersModel.fromJson(
        json[productAddressHeadersEndPoint],
      ),
      productSpecifies: Map<String, dynamic>.of(
        json[ProductModel.productSpecifiesEndPoint],
      ),
      productAdditions: Map<String, dynamic>.of(
        json[ProductModel.productAdditionsEndPoint],
      ),
      itemQuantity: json[CartItem.itemQuantityEndPoint],
      itemNotes: json[CartItem.itemNotesEndPoint],
      cartItemId: json[CartItem.itemIdEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      productAddressHeadersEndPoint: ProductAddressHeadersModel(
        productId: productAddressHeaders.productId,
        productPartition: productAddressHeaders.productPartition,
        productBrand: productAddressHeaders.productBrand,
        productCategory: productAddressHeaders.productCategory,
      ).toMap(),
      ProductModel.productSpecifiesEndPoint: productSpecifies,
      ProductModel.productAdditionsEndPoint: productAdditions,
      CartItem.itemQuantityEndPoint: itemQuantity,
      CartItem.itemNotesEndPoint: itemNotes,
      CartItem.itemIdEndPoint: cartItemId,
      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated: false,
    };
  }
}

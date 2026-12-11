import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_product_entity.dart';

class CartProductModel extends CartProductEntity {
  static const productAddressHeadersEndPoint = "product_address_headers";
  static const productQuantityEndPoint = "product_quantity";
  static const productNotesEndPoint = "product_notes";
  static const cartProductIdEndPoint = "cart_product_id";

  const CartProductModel({
    required super.productAddressHeaders,
    required super.productSpecifies,
    required super.productAdditions,
    required super.productQuantity,
    required super.productNotes,
    required super.cartProductId,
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
      productQuantity: json[productQuantityEndPoint],
      productNotes: json[productNotesEndPoint],
      cartProductId: json[cartProductIdEndPoint],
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
      productQuantityEndPoint: productQuantity,
      productNotesEndPoint: productNotes,
      cartProductIdEndPoint: cartProductId,
    };
  }

  CartProductEntity toEntity() {
    return CartProductEntity(
      productAddressHeaders: productAddressHeaders,
      productSpecifies: productSpecifies,
      productAdditions: productAdditions,
      productQuantity: productQuantity,
      productNotes: productNotes,
      cartProductId: cartProductId,
    );
  }
}

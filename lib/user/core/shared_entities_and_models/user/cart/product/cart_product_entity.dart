import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:collection/collection.dart';

class CartProductEntity extends CartItem{
  final ProductAddressHeadersEntity productAddressHeaders;
  final Map<String,dynamic> productSpecifies;
  final Map<String,dynamic> productAdditions;

  const CartProductEntity({
    required this.productAddressHeaders,
    required this.productSpecifies,
    required this.productAdditions,
    required super.itemQuantity,
    required super.itemNotes,
    required super.cartItemId,
  }) : super(
    itemAddressHeaders: productAddressHeaders,
  );

  @override
  List<Object?> get props => [
    productAddressHeaders,
    DeepCollectionEquality.unordered().hash(productSpecifies),
    DeepCollectionEquality.unordered().hash(productAdditions),
  ];
}
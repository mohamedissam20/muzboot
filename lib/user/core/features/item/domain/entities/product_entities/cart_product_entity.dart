import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:collection/collection.dart';

class CartProductEntity extends CartItem {
  final ProductAddressHeadersEntity productAddressHeaders;
  final Map<String, dynamic> productSpecifies;
  final Map<String, dynamic> productAdditions;

  const CartProductEntity({
    required this.productAddressHeaders,
    required this.productSpecifies,
    required this.productAdditions,
    required super.itemQuantity,
    required super.itemNotes,
    required super.cartItemId,
  }) : super(itemAddressHeaders: productAddressHeaders);

  @override
  List<Object?> get props => [
    productAddressHeaders,
    DeepCollectionEquality.unordered().hash(productSpecifies),
    DeepCollectionEquality.unordered().hash(productAdditions),
  ];
}

import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';

class CartOfferEntity extends CartItem{
  final OfferAddressHeadersEntity offerAddressHeaders;
  final List<OfferProductEntity> offerProducts;

  const CartOfferEntity({
    required this.offerAddressHeaders,
    required this.offerProducts,
    required super.itemQuantity,
    required super.itemNotes,
    required super.cartItemId,
  }) : super(
    itemAddressHeaders: offerAddressHeaders,
  );

  @override
  List<Object?> get props => [
    offerAddressHeaders,
    offerProducts,
  ];
}
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';

class CartOfferEntity extends CartItem {
  final OfferAddressHeadersEntity offerAddressHeaders;
  final List<OfferProductEntity> offerProducts;

  const CartOfferEntity({
    required this.offerAddressHeaders,
    required this.offerProducts,
    required super.itemQuantity,
    required super.itemNotes,
    required super.cartItemId,
  }) : super(itemAddressHeaders: offerAddressHeaders);

  @override
  List<Object?> get props => [offerAddressHeaders, offerProducts];
}

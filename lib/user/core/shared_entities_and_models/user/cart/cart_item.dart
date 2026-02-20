import 'package:equatable/equatable.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

abstract class CartItem extends Equatable{

  static const itemQuantityEndPoint = "item_quantity";
  static const itemNotesEndPoint = "item_notes";
  static const itemIdEndPoint = "item_id";

  final AddressHeadersAbstractClass itemAddressHeaders;
  final int itemQuantity;
  final String? itemNotes;
  final String? cartItemId;

  const CartItem({
    required this.itemAddressHeaders,
    required this.itemQuantity,
    required this.itemNotes,
    required this.cartItemId,
  });

  @override
  List<Object?> get props => [
    itemAddressHeaders,
    itemQuantity,
    itemNotes,
    cartItemId,
  ];
}
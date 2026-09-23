import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:collection/collection.dart';

class CartProductEntity extends Equatable {
  final ProductAddressHeadersEntity productAddressHeaders;
  final Map<String, dynamic> productSpecifies;
  final Map<String, dynamic> productAdditions;
  final int productQuantity;
  final String? productNotes;
  final String? cartProductId;


  const CartProductEntity({
    required this.productAddressHeaders,
    required this.productSpecifies,
    required this.productAdditions,
    required this.productQuantity,
    required this.productNotes,
    required this.cartProductId,
  }) : super();

  @override
  List<Object?> get props => [
    productAddressHeaders,
    DeepCollectionEquality.unordered().hash(productSpecifies),
    DeepCollectionEquality.unordered().hash(productAdditions),
    productQuantity,
    productNotes,
    cartProductId,
  ];
}

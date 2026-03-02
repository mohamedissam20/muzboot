import 'package:equatable/equatable.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_entity.dart';

import '../../../../core/shared_entities_and_models/user/cart/offer/cart_offer_entity.dart';

abstract class CartItemWithRealValuesAbstractClass extends Equatable{}

class CartProductWithRealValues extends CartItemWithRealValuesAbstractClass{
  final CartProductEntity cartProductEntity;
  final ProductWithRealValues productWithRealValues;

  CartProductWithRealValues({
    required this.cartProductEntity,
    required this.productWithRealValues,
  });

  @override
  List<Object?> get props => [
    cartProductEntity,
    productWithRealValues,
  ];

}

class CartOfferWithRealProductValues extends CartItemWithRealValuesAbstractClass{
  final CartOfferEntity cartOfferEntity;
  final OfferWithRealProductsValues offerWithRealProductsValues;

  CartOfferWithRealProductValues({
    required this.cartOfferEntity,
    required this.offerWithRealProductsValues,
  });

  @override
  List<Object?> get props => [
    cartOfferEntity,
    offerWithRealProductsValues,
  ];

}
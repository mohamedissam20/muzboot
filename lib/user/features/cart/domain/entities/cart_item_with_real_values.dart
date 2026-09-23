import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';

class CartProductWithRealValues extends Equatable {
  final CartProductEntity cartProductEntity;
  final ProductEntity productEntity;

  const CartProductWithRealValues({
    required this.cartProductEntity,
    required this.productEntity,
  });

  @override
  List<Object?> get props => [cartProductEntity, productEntity];
}

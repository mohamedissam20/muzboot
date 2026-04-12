import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class ProductWithRealValues extends RealValuesAbstractClass{
  final ProductEntity productEntity;
  ProductWithRealValues({required this.productEntity});
  @override
  List<Object?> get props => [productEntity];
}
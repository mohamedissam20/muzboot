import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';

class ProductWithRealValues extends RealValuesAbstractClass{
  final ProductEntity productEntity;
  ProductWithRealValues({required this.productEntity});
  @override
  List<Object?> get props => [productEntity];
}
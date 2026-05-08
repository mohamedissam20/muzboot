import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';

import '../../../../../user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';

class SubmitOfferScreenEntity{
  final List<OfferProductWithRealProductsValues> selectedProducts;
  final ItemsScreenParametersEntity itemsScreenParametersEntity;

  const SubmitOfferScreenEntity({required this.selectedProducts, required this.itemsScreenParametersEntity});
}
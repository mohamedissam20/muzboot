import '../../../../../shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import '../../../../../shared/shared_entities_and_models/items_screen_parameters/items_screen_parameters_entity.dart';

class SubmitOfferScreenEntity{
  final List<OfferProductWithRealProductsValues> selectedProducts;
  final ItemsScreenParametersEntity itemsScreenParametersEntity;

  const SubmitOfferScreenEntity({required this.selectedProducts, required this.itemsScreenParametersEntity});
}
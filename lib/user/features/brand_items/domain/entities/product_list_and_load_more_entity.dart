import '../../../../core/utils/app_constants.dart';
import '../../../../core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class ProductListAndLoadMoreEntity{
  final List<ProductWithRealValues> products;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const ProductListAndLoadMoreEntity({
    required this.products,
    required this.loadMoreButtonStatus,
  });
}

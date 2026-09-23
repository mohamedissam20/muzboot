import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';

import '../../../../core/utils/app_constants.dart';

class ProductListAndLoadMoreEntity{
  final List<ProductEntity> products;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const ProductListAndLoadMoreEntity({
    required this.products,
    required this.loadMoreButtonStatus,
  });
}

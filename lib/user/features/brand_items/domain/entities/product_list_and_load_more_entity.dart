import 'package:equatable/equatable.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class ProductListAndLoadMoreEntity extends Equatable{

  final List<ProductWithRealValues> products;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const ProductListAndLoadMoreEntity({
    required this.products,
    required this.loadMoreButtonStatus,
  });

  @override
  List<Object?> get props => [
    products,
    loadMoreButtonStatus,
  ];
}
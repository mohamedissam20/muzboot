import 'package:equatable/equatable.dart';

import '../../app_constants.dart';
import '../item/product/product_model.dart';

class ProductListAndLoadMoreEntity extends Equatable{

  final List<ProductModel> products;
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
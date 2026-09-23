import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';

class BannersWithRealProductValues extends Equatable{
  final String bannerImage;
  final ProductEntity bannerProduct;

  const BannersWithRealProductValues({
    required this.bannerImage,
    required this.bannerProduct,
  });

  @override
  List<Object?> get props => [
    bannerImage,
    bannerProduct,
  ];
}
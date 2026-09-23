import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';

class BannerEntity extends Equatable {
  final String bannerImage;
  final ProductAddressHeadersModel bannerProduct;

  const BannerEntity({required this.bannerImage, required this.bannerProduct});

  @override
  List<Object?> get props => [bannerImage, bannerProduct];
}

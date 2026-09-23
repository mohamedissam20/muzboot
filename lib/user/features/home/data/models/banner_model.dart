import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';

import '../../domain/entities/banner_entity.dart';

class BannerModel extends BannerEntity {
  static const String bannerImageEndPoint = "banner_image";
  static const String bannerProductEndPoint = "banner_product_address_headers";

  const BannerModel({required super.bannerImage, required super.bannerProduct});

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      bannerImage: json[bannerImageEndPoint],
      bannerProduct: ProductAddressHeadersModel.fromJson(
        Map<String, dynamic>.of(json[bannerProductEndPoint]),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      bannerImageEndPoint: bannerImage,
      bannerProductEndPoint: ProductAddressHeadersModel(
        productPartition: bannerProduct.productPartition,
        productBrand: bannerProduct.productBrand,
        productCategory : bannerProduct.productCategory,
        productId: bannerProduct.productId,
      ).toMap(),
    };
  }
}

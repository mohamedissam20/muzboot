import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

class ProductAddressHeadersModel extends ProductAddressHeadersEntity {
  const ProductAddressHeadersModel({
    required super.productPartition,
    required super.productBrand,
    required super.productCategory,
    required super.productId,
  });

  factory ProductAddressHeadersModel.fromJson(Map<String, dynamic> json) {
    return ProductAddressHeadersModel(
      productPartition: json[ProductModel.productPartitionEndPoint],
      productBrand: json[ProductModel.productBrandEndPoint],
      productCategory: json[ProductModel.productCategoryEndPoint],
      productId: json[ProductModel.productIdEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      ProductModel.productPartitionEndPoint: productPartition,
      ProductModel.productBrandEndPoint: productBrand,
      ProductModel.productCategoryEndPoint: productCategory,
      ProductModel.productIdEndPoint: productId,
    };
  }

  ProductAddressHeadersEntity toEntity() {
    return ProductAddressHeadersEntity(
      productPartition: productPartition,
      productBrand: productBrand,
      productCategory: productCategory,
      productId: productId,
    );
  }
}

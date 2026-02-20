import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';
import 'product_address_headers_entity.dart';

class ProductAddressHeadersModel extends ProductAddressHeadersEntity{

  ProductAddressHeadersModel({
    required super.productPartition,
    required super.productBrand,
    required super.productCategory,
    required super.productId,
  });

  factory ProductAddressHeadersModel.fromJson(Map<String,dynamic> json){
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

}
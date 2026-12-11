import 'package:shopping/user/features/brand_items/data/models/category_model.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';

class ProductModel extends ProductEntity {
  static const String productIdEndPoint = 'product_id';
  static const String productFullStarsEndPoint = 'product_full_stars';
  static const String productHalfStarsEndPoint = 'product_half_stars';
  static const String productEmptyStarsEndPoint = 'product_empty_stars';
  static const String productDescriptionEndPoint = 'product_description';
  static const String productImagesEndPoint = 'product_images';
  static const String productNameEndPoint = 'product_name';
  static const String productPriceEndPoint = 'product_price';
  static const String productPartitionEndPoint = "product_partition";
  static const String productBrandEndPoint = "product_brand";
  static const String productCategoryEndPoint = "product_category";
  static const String productSpecifiesEndPoint = 'product_specifies';
  static const String productAdditionsEndPoint = "product_additions";
  static const String productMaxPiecesEndPoint = 'product_max_pieces';

  const ProductModel({
    required super.productId,
    required super.productFullStars,
    required super.productHalfStars,
    required super.productEmptyStars,
    required super.productDescription,
    required super.productImages,
    required super.productName,
    required super.productPrice,
    required super.productPartition,
    required super.productBrand,
    required super.productCategory,
    required super.productSpecifies,
    required super.productAdditions,
    required super.productMaxPieces,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: json[productIdEndPoint],
      productFullStars: json[productFullStarsEndPoint],
      productHalfStars: json[productHalfStarsEndPoint],
      productEmptyStars: json[productEmptyStarsEndPoint],
      productDescription: json[productDescriptionEndPoint],
      productImages: List<String>.from(json[productImagesEndPoint])
          .map((x) => x.toString())
          .toList(),
      productName: json[productNameEndPoint],
      productPrice: json[productPriceEndPoint],
      productPartition: PartitionModel.fromJson(json[productPartitionEndPoint]),
      productBrand: BrandModel.fromJson(json[productBrandEndPoint]),
      productCategory: CategoryModel.fromJson(json[productCategoryEndPoint]),
      productSpecifies: parseProductSpecifies(json[productSpecifiesEndPoint]),
      productAdditions: parseProductAdditions(json[productAdditionsEndPoint]),
      productMaxPieces: json[productMaxPiecesEndPoint],
    );
  }

  static Map<String, List<String>> parseProductSpecifies(dynamic data) {
    if (data == null) return {};

    final Map<String, dynamic> map = Map<String, dynamic>.from(data as Map);
    return map.map((key, value) {
      List<String> listValue = [];
      if (value is List) {
        listValue = value.map((item) => item.toString()).toList();
      }
      return MapEntry(key, listValue);
    });
  }

  static Map<String, num> parseProductAdditions(dynamic data) {
    if (data == null) return {};

    final Map<String, dynamic> map = Map<String, dynamic>.from(data as Map);
    return map.map((key, value) {
      num numValue = 0;
      if (value is num) {
        numValue = value;
      } else if (value is String) {
        numValue = num.tryParse(value) ?? 0;
      }
      return MapEntry(key, numValue);
    });
  }

  Map<String, dynamic> toMap() {
    return {
      productIdEndPoint: productId,
      productFullStarsEndPoint: productFullStars,
      productHalfStarsEndPoint: productHalfStars,
      productEmptyStarsEndPoint: productEmptyStars,
      productDescriptionEndPoint: productDescription,
      productImagesEndPoint: productImages,
      productNameEndPoint: productName,
      productPriceEndPoint: productPrice,
      productPartitionEndPoint: productPartition,
      productBrandEndPoint: productBrand,
      productCategoryEndPoint: productCategory,
      productSpecifiesEndPoint: productSpecifies,
      productAdditionsEndPoint: productAdditions,
      productMaxPiecesEndPoint: productMaxPieces,
    };
  }

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      productId: entity.productId,
      productFullStars: entity.productFullStars,
      productHalfStars: entity.productHalfStars,
      productEmptyStars: entity.productEmptyStars,
      productDescription: entity.productDescription,
      productImages: entity.productImages,
      productName: entity.productName,
      productPrice: entity.productPrice,
      productPartition: entity.productPartition,
      productBrand: entity.productBrand,
      productCategory: entity.productCategory,
      productSpecifies: entity.productSpecifies,
      productAdditions: entity.productAdditions,
      productMaxPieces: entity.productMaxPieces,
    );
  }
}

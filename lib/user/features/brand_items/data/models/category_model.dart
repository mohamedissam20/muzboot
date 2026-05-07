import 'package:shopping/user/features/brands/data/models/brand_model.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';

class CategoryModel extends CategoryEntity {
  static const String categoryIdEndPoint = "category_id";
  static const String categoryNameEndPoint = "category_name";
  static const String categoryImageURLEndPoint = "category_image_url";
  static const String categoryPartitionEndPoint = "category_partition";
  static const String categoryBrandEndPoint = "category_brand";

  const CategoryModel({
    required super.categoryId,
    required super.categoryName,
    required super.categoryImageURL,
    required super.categoryPartition,
    required super.categoryBrand,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: json[categoryIdEndPoint],
      categoryName: json[categoryNameEndPoint],
      categoryImageURL: json[categoryImageURLEndPoint],
      categoryPartition: PartitionModel.fromJson(
        json[categoryPartitionEndPoint],
      ),
      categoryBrand: BrandModel.fromJson(json[categoryBrandEndPoint]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      categoryIdEndPoint: categoryId,
      categoryNameEndPoint: categoryName,
      categoryImageURLEndPoint: categoryImageURL,
      categoryPartitionEndPoint: PartitionModel(
        partitionId: categoryPartition.partitionId,
        partitionName: categoryPartition.partitionName,
        partitionImage: categoryPartition.partitionImage,
      ).toMap(),
      categoryBrandEndPoint: BrandModel(
        brandId: categoryBrand.brandId,
        brandName: categoryBrand.brandName,
        brandImage: categoryBrand.brandImage,
        brandCoverImage: categoryBrand.brandCoverImage,
        brandDescription: categoryBrand.brandDescription,
        brandPhone: categoryBrand.brandPhone,
        brandCountryKey: categoryBrand.brandCountryKey,
        brandCountryCode: categoryBrand.brandCountryCode,
        brandEmail: categoryBrand.brandEmail,
        brandLatLng: categoryBrand.brandLatLng,
        brandWrittenLocation: categoryBrand.brandWrittenLocation,
        brandDelivery: categoryBrand.brandDelivery,
        isBrandVerified: categoryBrand.isBrandVerified,
        brandOrdersRate: categoryBrand.brandOrdersRate,
        brandRank: categoryBrand.brandRank,
        brandPartition: categoryBrand.brandPartition,
        isBrandOpen: categoryBrand.isBrandOpen,
      ).toMap(),
    };
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      categoryId: entity.categoryId,
      categoryName: entity.categoryName,
      categoryImageURL: entity.categoryImageURL,
      categoryPartition: entity.categoryPartition,
      categoryBrand: entity.categoryBrand,
    );
  }

  CategoryEntity toEntity() {
    return CategoryEntity(
      categoryId: categoryId,
      categoryName: categoryName,
      categoryImageURL: categoryImageURL,
      categoryPartition: categoryPartition,
      categoryBrand: categoryBrand,
    );
  }
}

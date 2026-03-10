import 'package:shopping/shared/shared_entities_and_models/category/category_entity.dart';

class CategoryModel extends CategoryEntity{

  static const String categoryIdEndPoint = "categoryId";
  static const String categoryNameEndPoint = "categoryName";
  static const String categoryImageURLEndPoint = "categoryImageURL";
  static const String categoryPartitionEndPoint = "categoryPartition";
  static const String categoryBrandEndPoint = "categoryBrand";

  const CategoryModel({
    required super.categoryId,
    required super.categoryName,
    required super.categoryImageURL,
    required super.categoryPartition,
    required super.categoryBrand,
  });

  CategoryModel fromJson(Map<String,dynamic> json){
    return CategoryModel(
      categoryId: json[categoryId],
      categoryName: json[categoryName],
      categoryImageURL: json[categoryImageURL],
      categoryPartition: json[categoryPartition],
      categoryBrand: json[categoryBrand],
    );
  }

  Map<String,dynamic> toMap(){
    return {
      categoryIdEndPoint: categoryId,
      categoryNameEndPoint: categoryName,
      categoryImageURLEndPoint: categoryImageURL,
      categoryPartitionEndPoint: categoryPartition,
      categoryBrandEndPoint: categoryBrand,
    };
  }

}
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';

class BrandModel extends BrandEntity{

  static const String brandNameEndPoint = "brand_name";
  static const String brandImageEndPoint = "brand_image";

  const BrandModel({
    required super.brandName,
    required super.brandImage,
  });

  factory BrandModel.fromJson(Map<String,dynamic> json){
    return BrandModel(
      brandName: json[brandNameEndPoint],
      brandImage: json[brandImageEndPoint],
    );
  }

  Map<String,dynamic> toMap(){
    return {
      brandNameEndPoint: brandName,
      brandImageEndPoint: brandImage,
    };
  }
}
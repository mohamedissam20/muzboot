import 'package:equatable/equatable.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';

class CategoryEntity extends Equatable{
  final String categoryId;
  final String categoryName;
  final String categoryImageURL;
  final PartitionEntity categoryPartition;
  final BrandEntity categoryBrand;

  const CategoryEntity({
    required this.categoryId,
    required this.categoryName,
    required this.categoryImageURL,
    required this.categoryPartition,
    required this.categoryBrand,
  });

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    categoryImageURL,
    categoryPartition,
    categoryBrand,
  ];
}
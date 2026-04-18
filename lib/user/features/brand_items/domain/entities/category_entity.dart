import 'package:equatable/equatable.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';

class CategoryEntity extends Equatable {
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

import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable{
  final String categoryId;
  final String categoryName;
  final String categoryImageURL;
  final String categoryPartition;
  final String categoryBrand;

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
import 'package:equatable/equatable.dart';
import 'package:collection/collection.dart';
import 'package:shopping/user/features/brand_items/domain/entities/category_entity.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';

class ProductEntity extends Equatable {
  final String? productId;
  final num productFullStars;
  final num productHalfStars;
  final num productEmptyStars;
  final String? productDescription;
  final List<String> productImages;
  final String productName;
  final num productPrice;
  final PartitionEntity productPartition;
  final BrandEntity productBrand;
  final CategoryEntity productCategory;
  final Map<String, dynamic> productSpecifies;
  final Map<String, dynamic> productAdditions;
  final num? productMaxPieces;

  const ProductEntity({
    required this.productId,
    required this.productFullStars,
    required this.productHalfStars,
    required this.productEmptyStars,
    required this.productDescription,
    required this.productImages,
    required this.productName,
    required this.productPrice,
    required this.productPartition,
    required this.productBrand,
    required this.productCategory,
    required this.productSpecifies,
    required this.productAdditions,
    required this.productMaxPieces,
  });

  ProductEntity copyWith({
    String? productId,
    num? productFullStars,
    num? productHalfStars,
    num? productEmptyStars,
    String? productDescription,
    List<String>? productImages,
    String? productName,
    num? productPrice,
    PartitionEntity? productPartition,
    BrandEntity? productBrand,
    CategoryEntity? productCategory,
    Map<String, dynamic>? productSpecifies,
    Map<String, dynamic>? productAdditions,
    num? productMaxPieces,
  }) {
    return ProductEntity(
      productId: productId ?? this.productId,
      productFullStars: productFullStars ?? this.productFullStars,
      productHalfStars: productHalfStars ?? this.productHalfStars,
      productEmptyStars: productEmptyStars ?? this.productEmptyStars,
      productDescription: productDescription ?? this.productDescription,
      productImages: productImages ?? this.productImages,
      productName: productName ?? this.productName,
      productPrice: productPrice ?? this.productPrice,
      productPartition: productPartition ?? this.productPartition,
      productBrand: productBrand ?? this.productBrand,
      productCategory: productCategory ?? this.productCategory,
      productSpecifies: productSpecifies ?? this.productSpecifies,
      productAdditions: productAdditions ?? this.productAdditions,
      productMaxPieces: productMaxPieces ?? this.productMaxPieces,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    productFullStars,
    productHalfStars,
    productEmptyStars,
    productDescription,
    productImages,
    productName,
    productPrice,
    productPartition,
    productBrand,
    productCategory,
    DeepCollectionEquality.unordered().hash(productSpecifies),
    DeepCollectionEquality.unordered().hash(productAdditions),
    productMaxPieces,
  ];
}


import 'package:equatable/equatable.dart';

class ProductAddressHeadersEntity extends Equatable {

  final String productPartition;
  final String productBrand;
  final String productCategory;
  final String productId;

  const ProductAddressHeadersEntity({
    required this.productPartition,
    required this.productBrand,
    required this.productCategory,
    required this.productId,
  });

  @override
  List<Object?> get props => [
    productPartition,
    productBrand,
    productCategory,
    productId,
  ];
}
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';

class ProductAddressHeadersEntity extends AddressHeadersAbstractClass{

  final String productPartition;
  final String productBrand;
  final String productCategory;
  final String productId;

  ProductAddressHeadersEntity({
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
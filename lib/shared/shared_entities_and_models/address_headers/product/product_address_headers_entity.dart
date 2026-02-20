import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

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
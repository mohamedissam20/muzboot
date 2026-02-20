import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

class OfferAddressHeadersEntity extends AddressHeadersAbstractClass{

  final String offerPartition;
  final String offerBrand;
  final String offerId;

  OfferAddressHeadersEntity({
    required this.offerPartition,
    required this.offerBrand,
    required this.offerId,
  });

  @override
  List<Object?> get props => [
    offerPartition,
    offerBrand,
    offerId,
  ];
}
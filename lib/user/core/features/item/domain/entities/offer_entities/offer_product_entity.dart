import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:collection/collection.dart';

class OfferProductEntity extends Equatable{
  final ProductAddressHeadersEntity productAddressHeadersEntity;
  final num offerProductOfferPieces;
  final Map<String,dynamic> productSpecifies;
  final Map<String,dynamic> productAdditions;

  const OfferProductEntity({
    required this.productAddressHeadersEntity,
    required this.offerProductOfferPieces,
    required this.productSpecifies,
    required this.productAdditions,
  });

  @override
  List<Object?> get props => [
    productAddressHeadersEntity,
    offerProductOfferPieces,
    DeepCollectionEquality.unordered().hash(productSpecifies),
    DeepCollectionEquality.unordered().hash(productAdditions),
  ];
}

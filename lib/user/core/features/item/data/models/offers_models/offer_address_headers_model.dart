import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'offer_model.dart';

class OfferAddressHeadersModel extends OfferAddressHeadersEntity {
  OfferAddressHeadersModel({
    required super.offerPartition,
    required super.offerBrand,
    required super.offerId,
  });

  factory OfferAddressHeadersModel.fromJson(Map<String, dynamic> json) {
    return OfferAddressHeadersModel(
      offerPartition: json[OfferModel.offerPartitionEndPoint],
      offerBrand: json[OfferModel.offerBrandEndPoint],
      offerId: json[OfferModel.offerIdEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      OfferModel.offerPartitionEndPoint: offerPartition,
      OfferModel.offerBrandEndPoint: offerBrand,
      OfferModel.offerIdEndPoint: offerId,
    };
  }

  OfferAddressHeadersEntity toEntity() {
    return OfferAddressHeadersEntity(
      offerPartition: offerPartition,
      offerBrand: offerBrand,
      offerId: offerId,
    );
  }
}

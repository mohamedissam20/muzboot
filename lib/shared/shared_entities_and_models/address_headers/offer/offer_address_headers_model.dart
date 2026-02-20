import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../item/offer/offer_model.dart';

class OfferAddressHeadersModel extends OfferAddressHeadersEntity{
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

}
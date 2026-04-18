import '../../../../core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import '../../domain/entities/banner_entity.dart';

class BannerModel extends BannerEntity {
  static const String bannerImageEndPoint = "banner_image";
  static const String bannerOfferEndPoint = "banner_offer_address_headers";

  const BannerModel({required super.bannerImage, required super.bannerOffer});

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      bannerImage: json[bannerImageEndPoint],
      bannerOffer: OfferAddressHeadersModel.fromJson(
        Map<String, dynamic>.of(json[bannerOfferEndPoint]),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      bannerImageEndPoint: bannerImage,
      bannerOfferEndPoint: OfferAddressHeadersModel(
        offerPartition: bannerOffer.offerPartition,
        offerBrand: bannerOffer.offerBrand,
        offerId: bannerOffer.offerId,
      ).toMap(),
    };
  }
}

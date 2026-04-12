import 'package:equatable/equatable.dart';

import '../../../user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';

class BannerEntity extends Equatable{
  final String bannerImage;
  final OfferAddressHeadersEntity bannerOffer;

  const BannerEntity({
    required this.bannerImage,
    required this.bannerOffer,
  });

  @override
  List<Object?> get props => [
    bannerImage,
    bannerOffer,
  ];
}
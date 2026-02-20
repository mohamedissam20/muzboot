import 'package:equatable/equatable.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';

class BannersWithRealOfferValues extends Equatable{
  final String bannerImage;
  final OfferWithRealProductsValues bannerOffer;

  const BannersWithRealOfferValues({
    required this.bannerImage,
    required this.bannerOffer,
  });

  @override
  List<Object?> get props => [
    bannerImage,
    bannerOffer,
  ];
}
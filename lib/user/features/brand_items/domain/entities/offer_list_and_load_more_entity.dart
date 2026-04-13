import 'package:equatable/equatable.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';

class OfferListAndLoadMoreEntity extends Equatable{

  final List<OfferWithRealProductsValues> offers;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const OfferListAndLoadMoreEntity({
    required this.offers,
    required this.loadMoreButtonStatus,
  });

  @override
  List<Object?> get props => [
    offers,
    loadMoreButtonStatus,
  ];
}
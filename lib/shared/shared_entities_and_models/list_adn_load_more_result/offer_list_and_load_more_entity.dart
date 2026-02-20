import 'package:equatable/equatable.dart';

import '../../app_constants.dart';
import '../item/offer/offer_model.dart';

class OfferListAndLoadMoreEntity extends Equatable{

  final List<OfferModel> offers;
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
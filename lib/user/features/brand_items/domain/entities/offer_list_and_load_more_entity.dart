import '../../../../core/utils/app_constants.dart';

class OfferListAndLoadMoreEntity{
  final List offers;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const OfferListAndLoadMoreEntity({
    required this.offers,
    required this.loadMoreButtonStatus,
  });
}

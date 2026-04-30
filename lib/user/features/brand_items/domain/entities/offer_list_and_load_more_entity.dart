import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_constants.dart';

class OfferListAndLoadMoreEntity extends Equatable {
  final List offers;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const OfferListAndLoadMoreEntity({
    required this.offers,
    required this.loadMoreButtonStatus,
  });

  @override
  List<Object?> get props => [offers, loadMoreButtonStatus];
}

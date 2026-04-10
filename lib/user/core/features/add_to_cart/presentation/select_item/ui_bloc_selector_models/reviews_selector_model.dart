import 'package:equatable/equatable.dart';

import '../../../domain/entities/reviews_entity.dart';

class ReviewsInBottomSheetModel extends Equatable {
  final bool isReviewsLoading;
  final bool isReviewsOpened;
  final List<ReviewsEntity>? reviews;
  final bool startLoading;

  const ReviewsInBottomSheetModel({
    required this.isReviewsOpened,
    required this.isReviewsLoading,
    required this.reviews,
    required this.startLoading,
  });

  @override
  List<Object?> get props => [
    isReviewsOpened,
    isReviewsLoading,
    reviews,
    startLoading,
  ];
}

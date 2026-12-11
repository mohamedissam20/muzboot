import 'package:equatable/equatable.dart';

class ReviewsEntity extends Equatable {
  final String reviewId;
  final String? reviewerImage;
  final String reviewerName;
  final DateTime reviewDate;
  final String reviewText;

  const ReviewsEntity({
    required this.reviewerImage,
    required this.reviewDate,
    required this.reviewText,
    required this.reviewerName,
    required this.reviewId,
  });

  @override
  List<Object?> get props => [
    reviewerImage,
    reviewDate,
    reviewText,
    reviewerName,
    reviewId,
  ];
}

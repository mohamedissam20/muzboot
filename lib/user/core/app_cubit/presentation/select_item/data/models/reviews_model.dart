import 'package:shopping/user/core/app_cubit/presentation/select_item/entities/reviews_entity.dart';

class ReviewsModel extends ReviewsEntity{

  static const String reviewIdEndPoint = "review_id";
  static const String reviewerImageEndPoint = "reviewer_image";
  static const String reviewerNameEndPoint = "reviewer_name";
  static const String reviewDateEndPoint = "review_date";
  static const String reviewTextEndPoint = "review_text";

  const ReviewsModel({
    required super.reviewerImage,
    required super.reviewDate,
    required super.reviewText,
    required super.reviewerName,
    required super.reviewId,
  });

  factory ReviewsModel.fromJson(Map<String,dynamic> json){
    return ReviewsModel(
      reviewerImage: json[reviewerImageEndPoint],
      reviewDate: json[reviewDateEndPoint],
      reviewText: json[reviewTextEndPoint],
      reviewerName: json[reviewerNameEndPoint],
      reviewId: json[reviewIdEndPoint],
    );
  }

  Map<String,dynamic> toMap(){
    return {
      reviewIdEndPoint : reviewId,
      reviewerImageEndPoint : reviewerImage,
      reviewerNameEndPoint : reviewerName,
      reviewDateEndPoint : reviewDate,
      reviewTextEndPoint : reviewText,
    };
  }
}
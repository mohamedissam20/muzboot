import 'package:shopping/user/core/failures/failure.dart';

class FetchProductFailure extends Failure {
  final String productId;

  const FetchProductFailure({required this.productId})
    : super(
        message: "Failed to fetch product $productId, please try again later.",
      );
}

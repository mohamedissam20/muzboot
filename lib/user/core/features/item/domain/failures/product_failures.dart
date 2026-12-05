import 'package:shopping/user/core/failures/failure.dart';

class FetchProductFailure extends Failure {
  final String productId;

  const FetchProductFailure({
    required this.productId,
    super.rawError,
    super.stackTrace,
  }) : super(
         message:
             'Product $productId is currently unavailable. Please try again later.',
       );
}

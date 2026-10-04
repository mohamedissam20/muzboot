import 'package:shopping/user/core/failures/failure.dart';

abstract class CustomFailure extends Failure {
  const CustomFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class FetchProductFailure extends CustomFailure {
  final String productId;

  const FetchProductFailure({
    required this.productId,
    super.rawError,
    super.stackTrace,
  }) : super(
          message: 'Product $productId is currently unavailable. Please try again later.',
        );
}

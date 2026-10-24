import '../failure.dart';
import 'custom_failures.dart';

class CustomFailureMapper {
  const CustomFailureMapper._();

  static Failure fromProductFetchFailure({
    required String productId,
    Object? rawError,
    StackTrace? st,
  }) {
    return FetchProductFailure(
      productId: productId,
      rawError: rawError,
      stackTrace: st,
    );
  }
}

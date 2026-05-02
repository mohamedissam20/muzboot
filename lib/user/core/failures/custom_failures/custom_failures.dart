import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_entity.dart';

class FetchOfferProductFailure extends AppError {
  final OfferProductEntity offerProductEntity;
  FetchOfferProductFailure({required this.offerProductEntity})
    : super(
        message:
            "Failed to fetch offer product ${offerProductEntity.productAddressHeadersEntity.productId}, please try again later.",
        type: "ERROR_WHILE_FETCHING_OFFER_PRODUCT",
        errorCategory: ErrorCategory.system,
      );
}

class FetchOfferFailure extends AppError {
  final List<FetchOfferProductFailure> failedFetchOfferProductFailures;
  FetchOfferFailure({required this.failedFetchOfferProductFailures})
    : super(
        message:
            "Failed to fetch offer products ${failedFetchOfferProductFailures.map((e) => e.offerProductEntity.productAddressHeadersEntity.productId).toList().join("\n")}, please try again later.",
        type: "ERROR_WHILE_FETCHING_OFFER_PRODUCTS",
        errorCategory: ErrorCategory.system,
      );
}

class FetchProductFailure extends AppError {
  final String productId;
  const FetchProductFailure({required this.productId})
    : super(
        message: "Failed to fetch product $productId, please try again later.",
        type: "ERROR_WHILE_FETCHING_PRODUCT",
        errorCategory: ErrorCategory.system,
      );
}

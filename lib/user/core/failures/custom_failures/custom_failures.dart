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

class FetchOfferProductsFailures extends AppError {
  final List<FetchOfferProductFailure> failedFetchOfferProductFailures;
  FetchOfferProductsFailures({required this.failedFetchOfferProductFailures})
    : super(
        message:
            "Failed to fetch offer products ${failedFetchOfferProductFailures.map((e) => e.offerProductEntity.productAddressHeadersEntity.productId).toList().join("\n")}, please try again later.",
        type: "ERROR_WHILE_FETCHING_OFFER_PRODUCTS",
        errorCategory: ErrorCategory.system,
      );
}

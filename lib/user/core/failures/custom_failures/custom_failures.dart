import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_entity.dart';

class FetchOfferProductFailure extends Failure {
  final OfferProductEntity offerProductEntity;

  FetchOfferProductFailure({required this.offerProductEntity,}) : super(message: "Failed to fetch offer product ${offerProductEntity.productAddressHeadersEntity.productId}, please try again later.");
}

class FetchOfferFailure extends Failure {
  final List<FetchOfferProductFailure> failedFetchOfferProductFailures;

  FetchOfferFailure({required this.failedFetchOfferProductFailures}) : super(message: "Failed to fetch offer products ${failedFetchOfferProductFailures.map((e) => e.offerProductEntity.productAddressHeadersEntity.productId).toList().join("\n")}, please try again later.");
}

class FetchProductFailure extends Failure {
  final String productId;

  const FetchProductFailure({required this.productId}) : super(message: "Failed to fetch product $productId, please try again later.");
}

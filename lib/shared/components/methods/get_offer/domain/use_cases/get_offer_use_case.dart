import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/get_offer/domain/repository_abstraction/get_offer_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';

class GetOfferUseCase {
  final GetOfferRepoAbstraction repositoryAbstraction;
  const GetOfferUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, OfferWithRealProductsValues>> call({
    required String? accessToken,
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getOffer(
      accessToken: accessToken,
      offerAddressHeadersEntity: offerAddressHeadersEntity,
      cancelToken: cancelToken,
    );
  }
}

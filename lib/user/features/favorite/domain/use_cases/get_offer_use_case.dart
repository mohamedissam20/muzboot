import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

class GetOfferUseCase {
  final FavoriteRepositoryAbstraction repositoryAbstraction;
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

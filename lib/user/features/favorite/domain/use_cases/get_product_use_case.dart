import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

class GetProductUseCase {
  final FavoriteRepositoryAbstraction repositoryAbstraction;
  const GetProductUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ProductWithRealValues>> call({
    required String? accessToken,
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getProduct(
      accessToken: accessToken,
      productAddressHeadersEntity: productAddressHeadersEntity,
      cancelToken: cancelToken,
    );
  }
}

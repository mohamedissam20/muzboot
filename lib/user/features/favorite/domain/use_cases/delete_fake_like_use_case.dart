import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

import '../repository_abstraction/favorite_repository_abstraction.dart';

class DeleteFakeLikeUseCase {
  final FavoriteRepositoryAbstraction repositoryAbstraction;
  const DeleteFakeLikeUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String userId,
    required ProductAddressHeadersEntity addressHeaders,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.deleteFakeLike(
    userId: userId,
    addressHeaders: addressHeaders,
    cancelToken: cancelToken,
  );
}

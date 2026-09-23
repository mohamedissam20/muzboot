import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

class FavoriteRepositoryImplementation
    implements FavoriteRepositoryAbstraction {
  final FavoriteRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const FavoriteRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> deleteFakeLike({
    required String userId,
    required ProductAddressHeadersEntity addressHeaders,
    required CancelToken cancelToken,
  }) async {

    final eitherResult = await remoteDataSourceAbstraction.deleteFakeLike(
      userId: userId,
      productId: addressHeaders.productId,
      cancelToken: cancelToken,
    );

    return eitherResult.fold(
      (failure) => Left(failure),
      (response) => Right(unit),
    );
  }
}

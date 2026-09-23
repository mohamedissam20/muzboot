import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

abstract class FavoriteRepositoryAbstraction {
  Future<Either<Failure, Unit>> deleteFakeLike({
    required String userId,
    required ProductAddressHeadersEntity addressHeaders,
    required CancelToken cancelToken,
  });
}

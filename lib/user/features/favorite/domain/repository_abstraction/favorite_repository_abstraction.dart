import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';

abstract class FavoriteRepositoryAbstraction {
  Future<Either<Failure, Unit>> deleteFakeLike({
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  });
}

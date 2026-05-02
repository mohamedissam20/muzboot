import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';

abstract class FavoriteRepositoryAbstraction {
  Future<Either<AppError, Unit>> deleteFakeLike({
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  });
}

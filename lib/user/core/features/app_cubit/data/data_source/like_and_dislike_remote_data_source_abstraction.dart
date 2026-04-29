import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

abstract class LikeAndDislikeRemoteDataSourceAbstraction {
  Future<Either<AppError,Unit>> like({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
  Future<Either<AppError,Unit>> unlike({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
}

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../error/app_error.dart';
import '../../../item/domain/entities/abstract_classes/real_values_abstract_class.dart';

abstract class LikeAndDislikeRepositoryAbstraction {
  Future<Either<AppError, Unit>> like({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Unit>> unlike({
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
}

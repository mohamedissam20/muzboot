import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

abstract class LikeAndDislikeRepositoryAbstraction {
  Future<Either<Failure, Unit>> like({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> unlike({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
}

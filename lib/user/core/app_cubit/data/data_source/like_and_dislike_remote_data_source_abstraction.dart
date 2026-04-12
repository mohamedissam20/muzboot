import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

abstract class LikeAndDislikeRemoteDataSourceAbstraction {
  Future<Unit> like({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
  Future<Unit> unlike({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  });
}

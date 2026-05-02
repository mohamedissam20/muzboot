import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_abstraction.dart';

import '../../../../core/error/app_error.dart';

class HomeRemoteDataSourceImplementation
    implements HomeRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  HomeRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, Response>> getBanners({
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.bannersCollection}',
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}',
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> getTopRated({
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.topRatedCollection}',
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }
}

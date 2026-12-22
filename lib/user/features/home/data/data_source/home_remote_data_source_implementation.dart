import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_abstraction.dart';

import '../../../../core/failures/failure.dart';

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
  Future<Either<Failure, Response>> getBanners({
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.bannersCollection}',
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}',
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> getTopRated({
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.topRatedCollection}',
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }
}

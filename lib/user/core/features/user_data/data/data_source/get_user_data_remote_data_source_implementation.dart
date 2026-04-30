import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'get_user_data_remote_data_source_abstraction.dart';

class GetUserDataRemoteDataSourceImplementation
    extends GetUserDataRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  GetUserDataRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, Response>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );
  }
}

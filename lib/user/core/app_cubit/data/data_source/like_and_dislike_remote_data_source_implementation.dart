import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class LikeAndDislikeRemoteDataSourceImplementation
    implements LikeAndDislikeRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const LikeAndDislikeRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> like({
    required String userId,
    required Map<String, dynamic> data,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
      data: data,
      queryParameters: {"documentId": itemId},
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> unlike({
    required String userId,
    required CancelToken cancelToken,
    required String itemId,
  }) async {
    return await dioHelper.delete(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }
}

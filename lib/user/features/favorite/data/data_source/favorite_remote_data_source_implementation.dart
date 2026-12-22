import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';

class FavoriteRemoteDataSourceImplementation
    implements FavoriteRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const FavoriteRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> deleteFakeLike({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.delete(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$productId",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }
}

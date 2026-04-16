import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../failures/failure_mapper.dart';
import '../../../../../user/core/services/remote/server_end_points.dart';
import '../../../../../user/core/services/remote/secure_api_keys.dart';

class DeletesHelper {
  final Dio dio;

  const DeletesHelper({required this.dio});

  Future<Either<Failure, Unit>> deleteImage({
    required String fullPath,
    required CancelToken cancelToken,
    required String accessToken,
  }) async {
    try {
      await dio.delete(
        '${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath',
        options: Options(
          headers: {'Authorization': 'Bearer ${SecureApiKeys.supabaseKey}'},
        ),
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> deleteDocumentAccount({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      await dio.delete(
        'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      await dio.post(
        'https://identitytoolkit.googleapis.com/v1/accounts:delete',
        data: {'idToken': accessToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
        queryParameters: {'key': SecureApiKeys.wepApiKey},
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

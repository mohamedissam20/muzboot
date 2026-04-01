import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/secure/secure_api_keys.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

class DeleteFakeImageHelper {
  final Dio dio;
  DeleteFakeImageHelper({required this.dio});

  Future<Either<Failure, Unit>> deleteFakeImage({
    required String fullPath,
    required CancelToken cancelToken,
    required String accessToken,
  }) async {
    try {
      await dio.delete(
        "${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath",
        options: Options(
          headers: {
            "Authorization": 'Bearer ${SecureApiKeys.supabaseKey}',
          },
        ),
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

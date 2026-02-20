import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class DeleteFakeImageHelper{
  final Dio dio;
  DeleteFakeImageHelper({required this.dio});

  Future<Either<Failure, Unit>> deleteFakeImage({
    required String fullPath,
    required CancelToken cancelToken,
    required String accessToken,
  })
  async {
    try {
      await dio.delete(
        "https://firebasestorage.googleapis.com/v0/b/${ServerEndPoints.projectStorageBucketName}/o",
        options: Options(
          headers: {
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {
          'name': fullPath,
        },
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

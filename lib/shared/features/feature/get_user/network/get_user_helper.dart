import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

class GetUserHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetUserHelper({required this.dio});

  Future<Either<Failure, UserModel>> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
        options: Options(
          headers: {"Authorization": 'Bearer $accessToken'},
        ),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data["fields"];

      return Right(
        UserModel.fromJson(
          fields.map(
            (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
          ),
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

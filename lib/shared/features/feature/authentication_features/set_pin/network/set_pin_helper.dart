import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class SetPinHelper with ToFirestoreValueMixin {
  final Dio dio;
  SetPinHelper({required this.dio});

  Future<Either<Failure, Unit>> setPin({
    required String accessToken,
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        UserModel.pinEndPoint: firestoreValue(pin)
      }
    };

    try {
      await dio.patch(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {
          "updateMask.fieldPaths": UserModel.pinEndPoint
        },
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

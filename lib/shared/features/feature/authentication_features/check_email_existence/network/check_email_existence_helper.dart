import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import '../../../../../../user/core/shared_entities_and_models/user/user/user_model.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

class CheckEmailExistenceHelper {
  final Dio dio;
  CheckEmailExistenceHelper({required this.dio});

  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "structuredQuery": {
        "from": [
          {"collectionId": ServerEndPoints.usersCollection},
        ],
        "where": {
          "fieldFilter": {
            "field": {"fieldPath": UserModel.emailEndPoint},
            "op": "EQUAL",
            "value": {"stringValue": email},
          },
        },
      },
    };

    try {
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
        data: data,
        cancelToken: cancelToken,
      );

      final dataList = result.data as List<dynamic>? ?? [];

      final bool exists = dataList.any((e) {
        return e is Map<String, dynamic> && e.containsKey('document');
      });

      return Right(exists);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

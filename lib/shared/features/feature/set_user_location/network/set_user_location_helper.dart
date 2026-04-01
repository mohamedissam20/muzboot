import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class SetUserLocationFeatureHelper with ToFirestoreValueMixin {
  final Dio dio;
  SetUserLocationFeatureHelper({required this.dio});

  Future<Either<Failure, Unit>> setUserLocation({
    required String accessToken,
    required LocationModel locationModel,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.latEndPoint: firestoreValue(locationModel.lat),
      UserModel.lngEndPoint: firestoreValue(locationModel.lon),
      UserModel.writtenLocationEndPoint: firestoreValue(
        locationModel.displayName,
      ),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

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
          "updateMask.fieldPaths": baseFields.keys.toList()..sort(),
        },
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

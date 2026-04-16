import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';

import '../data/models/location_lat_lng_and_display_name_model.dart';
import '../domain/entities/move_place_entity.dart';

class GoogleMapsHelper with ToFirestoreValueMixin {
  final Dio dio;
  GoogleMapsHelper({required this.dio});

  Future<Either<Failure, String>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://nominatim.openstreetmap.org/reverse",
        queryParameters: {
          'lat': currentLocation.latitude.toString(),
          'lon': currentLocation.longitude.toString(),
          'format': 'json',
        },
        options: Options(
          headers: {'User-Agent': "ShopApp/1.0 (contact: support@shopapp.com)"},
        ),
        cancelToken: cancelToken,
      );

      PlacesAddresses address = PlacesAddresses.fromJson(
        result.data!['address'],
      );

      return Right(
        "${address.road ?? ""}? ${address.village ?? ""}? ${address.state ?? ""}",
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, List<LocationLatLngAndDisplayNameModel>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://nominatim.openstreetmap.org/search",
        queryParameters: {'q': searchText, 'format': 'json'},
        options: Options(
          headers: {'User-Agent': "ShopApp/1.0 (contact: support@shopapp.com)"},
        ),
        cancelToken: cancelToken,
      );

      final List data = result.data;

      final List<LocationLatLngAndDisplayNameModel> locations = data
          .whereType<Map<String, dynamic>>()
          .map(LocationLatLngAndDisplayNameModel.fromJson)
          .toList();

      return Right(locations);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> setUserLocation({
    required String accessToken,
    required LocationLatLngAndDisplayNameModel
    locationLatLngAndDisplayNameModel,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.latEndPoint: firestoreValue(
        locationLatLngAndDisplayNameModel.lat,
      ),
      UserModel.lngEndPoint: firestoreValue(
        locationLatLngAndDisplayNameModel.lon,
      ),
      UserModel.writtenLocationEndPoint: firestoreValue(
        locationLatLngAndDisplayNameModel.displayName,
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

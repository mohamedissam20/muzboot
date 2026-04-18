import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/google_maps/domain/entities/move_place_entity.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../location_services/get_user_current_position_helper.dart';
import '../models/location_lat_lng_and_display_name_model.dart';
import 'google_maps_remote_data_source_abstraction.dart';

class GoogleMapsRemoteDataSourceImplementation
    implements GoogleMapsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final GetUserCurrentPositionHelper getUserCurrentPositionHelper;

  GoogleMapsRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.getUserCurrentPositionHelper,
  });

  @override
  Future<String> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/reverse",
      queryParameters: {
        'lat': currentLocation.latitude.toString(),
        'lon': currentLocation.longitude.toString(),
        'format': 'json',
      },
      options: Options(
        headers: {'User-Agent': "ShopApp/1.0 (contact: support@shopapp.com)"},
      ),
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => throw FailureMapper.toException(failure), (
      response,
    ) {
      PlacesAddresses address = PlacesAddresses.fromJson(
        response.data!['address'],
      );
      return "${address.road ?? ""}? ${address.village ?? ""}? ${address.state ?? ""}";
    });
  }

  @override
  Future<List<LocationLatLngAndDisplayNameModel>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/search",
      queryParameters: {'q': searchText, 'format': 'json'},
      options: Options(
        headers: {'User-Agent': "ShopApp/1.0 (contact: support@shopapp.com)"},
      ),
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => throw FailureMapper.toException(failure), (
      response,
    ) {
      final List data = response.data;

      final List<LocationLatLngAndDisplayNameModel> locations = data
          .whereType<Map<String, dynamic>>()
          .map(LocationLatLngAndDisplayNameModel.fromJson)
          .toList();

      return locations;
    });
  }

  @override
  Future<Unit> setUserLocation({
    required LocationLatLngAndDisplayNameModel
    locationLatLngAndDisplayNameModel,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.latEndPoint: FirestoreMapper.firestoreValue(
        locationLatLngAndDisplayNameModel.lat,
      ),
      UserModel.lngEndPoint: FirestoreMapper.firestoreValue(
        locationLatLngAndDisplayNameModel.lon,
      ),
      UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
        locationLatLngAndDisplayNameModel.displayName,
      ),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final Either<Failure, Response> result = await dioHelper.patch(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: {
        "updateMask.fieldPaths": baseFields.keys.toList()..sort(),
      },
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Position> getUserCurrentPosition() async {
    final Either<Failure, Position> result = await getUserCurrentPositionHelper
        .theMainMethodForGettingUserCurrentPosition();

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Position position) => position,
    );
  }
}

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/location_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'google_maps_remote_data_source_abstraction.dart';

class GoogleMapsRemoteDataSourceImplementation
    implements GoogleMapsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final LocationHelper locationHelper;

  GoogleMapsRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.locationHelper,
  });

  @override
  Future<Either<Failure, Response>> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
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
  }

  @override
  Future<Either<Failure, Response>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url: "https://nominatim.openstreetmap.org/search",
      queryParameters: {'q': searchText, 'format': 'json'},
      options: Options(
        headers: {'User-Agent': "ShopApp/1.0 (contact: support@shopapp.com)"},
      ),
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> setUserLocation({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fields,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.patch(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: {"updateMask.fieldPaths": fields},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Position>> getCurrentPosition() async {
    return await locationHelper.getCurrentUserLocation();
  }
}

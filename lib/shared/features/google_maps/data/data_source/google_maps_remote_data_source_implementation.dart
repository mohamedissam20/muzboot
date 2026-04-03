import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/google_maps/network/google_maps_helper.dart';
import 'package:shopping/shared/features/google_maps/location_services/get_user_current_position_helper.dart';

class GoogleMapsRemoteDataSourceImplementation
    implements GoogleMapsRemoteDataSourceAbstraction {
  final GoogleMapsHelper googleMapsHelper;
  final GetUserCurrentPositionHelper getUserCurrentPositionHelper;

  GoogleMapsRemoteDataSourceImplementation({
    required this.googleMapsHelper,
    required this.getUserCurrentPositionHelper,
  });

  @override
  Future<String> getPlaceName({
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result = await googleMapsHelper.getPlaceName(
      currentLocation: currentLocation,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String placeName) => placeName,
    );
  }

  @override
  Future<List<LocationModel>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<LocationModel>> result = await googleMapsHelper
        .getSearchedPlaces(searchText: searchText, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<LocationModel> locations) => locations,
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

  @override
  Future<Unit> setUserLocation({
    required String accessToken,
    required LocationModel locationModel,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await googleMapsHelper.setUserLocation(
      accessToken: accessToken,
      locationModel: locationModel,
      userId: userId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}

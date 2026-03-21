import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/features/google_maps/data/data_source/google_maps_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../../../../failures/failure_mapper.dart';
import '../../../../services/location_services/get_user_current_position_helper.dart';
import '../../../../network_services/get_place_name_helper.dart';
import '../../../../network_services/get_searched_places_helper.dart';
import '../../../../network_services/set_user_location_helper.dart';

class GoogleMapsRemoteDataSourceImplement
    extends GoogleMapsRemoteDataSourceAbstraction {
  final GetUserCurrentPositionHelper getUserCurrentPositionHelper;
  final GetPlaceNameHelper getPlaceNameHelper;
  final GetSearchedPlacesHelper getSearchedPlacesHelper;
  final SetUserLocationHelper setUserLocationHelper;

  GoogleMapsRemoteDataSourceImplement({
    required this.getUserCurrentPositionHelper,
    required this.getPlaceNameHelper,
    required this.getSearchedPlacesHelper,
    required this.setUserLocationHelper,
  });

  @override
  Future<String> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) async {
    final Either<Failure, String> result = await getPlaceNameHelper
        .getPlaceName(
          currentLocation: latLng,
          cancelToken: currentCancelMoveToken,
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
    final Either<Failure, List<LocationModel>> result =
        await getSearchedPlacesHelper.getSearchedPlaces(
          searchText: searchText,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<LocationModel> locationModels) => locationModels,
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
    final Either<Failure, Unit> result = await setUserLocationHelper
        .setUserLocation(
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

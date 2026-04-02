import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_place_name/data/data_source/get_place_name_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_place_name/network/get_place_name_helper.dart';

class GetPlaceNameRemoteDataSourceImplementation
    implements GetPlaceNameRemoteDataSourceAbstraction {
  final GetPlaceNameFeatureHelper getPlaceNameHelper;

  GetPlaceNameRemoteDataSourceImplementation({
    required this.getPlaceNameHelper,
  });

  @override
  Future<String> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) async {
    final Either<Failure, String> result = await getPlaceNameHelper
        .getPlaceName(
          latLng: latLng,
          currentCancelMoveToken: currentCancelMoveToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String placeName) => placeName,
    );
  }
}

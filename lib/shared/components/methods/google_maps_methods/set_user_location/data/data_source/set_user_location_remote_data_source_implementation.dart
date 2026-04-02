import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/set_user_location/data/data_source/set_user_location_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/set_user_location/network/set_user_location_helper.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';

class SetUserLocationRemoteDataSourceImplementation
    implements SetUserLocationRemoteDataSourceAbstraction {
  final SetUserLocationFeatureHelper setUserLocationHelper;

  SetUserLocationRemoteDataSourceImplementation({
    required this.setUserLocationHelper,
  });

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

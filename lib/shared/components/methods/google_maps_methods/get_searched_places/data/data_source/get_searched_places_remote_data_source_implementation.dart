import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_searched_places/data/data_source/get_searched_places_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_searched_places/network/get_searched_places_helper.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

class GetSearchedPlacesRemoteDataSourceImplementation
    implements GetSearchedPlacesRemoteDataSourceAbstraction {
  final GetSearchedPlacesFeatureHelper getSearchedPlacesHelper;

  GetSearchedPlacesRemoteDataSourceImplementation({
    required this.getSearchedPlacesHelper,
  });

  @override
  Future<List<LocationEntity>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<LocationEntity>> result =
        await getSearchedPlacesHelper.getSearchedPlaces(
          searchText: searchText,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<LocationEntity> locations) => locations,
    );
  }
}

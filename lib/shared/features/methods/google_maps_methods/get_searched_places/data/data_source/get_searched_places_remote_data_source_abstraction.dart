import 'package:dio/dio.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/searched_location_entity.dart';

abstract class GetSearchedPlacesRemoteDataSourceAbstraction {
  Future<List<LocationEntity>> getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  });
}

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/google_maps/data/models/searched_places_model.dart';

class GetSearchedPlacesFeatureHelper {
  final Dio dio;
  GetSearchedPlacesFeatureHelper({required this.dio});

  Future<Either<Failure, List<LocationModel>>> getSearchedPlaces({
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

      final List<LocationModel> locations = data
          .whereType<Map<String, dynamic>>()
          .map(LocationModel.fromJson)
          .toList();

      return Right(locations);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

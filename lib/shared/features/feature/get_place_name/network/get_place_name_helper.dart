import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/google_maps/domain/entities/move_place_entity.dart';

class GetPlaceNameFeatureHelper {
  final Dio dio;
  GetPlaceNameFeatureHelper({required this.dio});

  Future<Either<Failure, String>> getPlaceName({
    required LatLng latLng,
    required CancelToken currentCancelMoveToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://nominatim.openstreetmap.org/reverse",
        queryParameters: {
          'lat': latLng.latitude.toString(),
          'lon': latLng.longitude.toString(),
          'format': 'json',
        },
        options: Options(
          headers: {'User-Agent': "ShopApp/1.0 (contact: support@shopapp.com)"},
        ),
        cancelToken: currentCancelMoveToken,
      );

      PlacesAddresses address = PlacesAddresses.fromJson(
        result.data!['address'],
      );

      return Right(
        "${address.road ?? ""}، ${address.village ?? ""}، ${address.state ?? ""}",
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

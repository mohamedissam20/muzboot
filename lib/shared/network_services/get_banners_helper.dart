import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../../../shared/failures/failure_abstract_class.dart';
import '../../../shared/failures/failure_mapper.dart';
import '../shared_entities_and_models/banner/banner_model.dart';

class GetBannersHelper with FromFirestoreValueMixin{
  final Dio dio;
  GetBannersHelper({required this.dio});


  Future<Either<Failure,List<BannerModel>>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {

    try{
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.bannersCollection}",
        options: accessToken == null ? null : Options(
          headers: {
            "Authorization" : 'Bearer $accessToken'
          },
        ),
        cancelToken: cancelToken,
      );

      List banners = result.data["documents"] ?? [];

      List<BannerModel> finalBanners = banners.map((banner){
        final Map<String,dynamic> docFields = banner['fields']; 
        final Map<String,dynamic> normalMapValues = docFields.map((String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)));
        return BannerModel.fromJson(normalMapValues);
      }).toList();

      return Right(finalBanners);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}
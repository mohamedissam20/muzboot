import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';

class CheckOfferExistenceHelper{
  final Dio dio;
  const CheckOfferExistenceHelper({required this.dio});

  Future<Either<Failure,bool>> checkOfferExistence({required String accessToken,required OfferAddressHeadersModel offerAddressHeaders,required CancelToken cancelToken}) async {
    try {
      await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
            .projectId}/databases/(default)/documents/${ServerEndPoints
            .partitionsCollection}/${offerAddressHeaders.offerPartition}/${ServerEndPoints
            .brandsCollection}/${offerAddressHeaders.offerBrand}/${ServerEndPoints
            .offersCollection}/${offerAddressHeaders.offerId}",
        options: Options(
          headers: {
            "Authorization": 'Bearer $accessToken'
          },
        ),
        cancelToken: cancelToken,
      );

      return Right(true);
    } on DioException catch(e){
      final response = e.response;
      final status = response?.statusCode;
      if (status == 404){
        return Right(false);
      }
      else{
        return Left(FailureMapper.fromException(e));
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
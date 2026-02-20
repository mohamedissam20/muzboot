import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class DeleteFakeLikeHelper{
  final Dio dio;
  DeleteFakeLikeHelper({required this.dio});


  Future<Either<Failure,Unit>> deleteFakeLike({
    required String accessToken,
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  })async{

    String itemId = '';

    if(addressHeaders is ProductAddressHeadersEntity) {
      itemId = addressHeaders.productId;
    }
    else if(addressHeaders is OfferAddressHeadersEntity) {
      itemId = addressHeaders.offerId;
    }

    try{

      await dio.delete(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
        options: Options(
          headers: {
            "Authorization" : 'Bearer $accessToken'
          }
        ),
        cancelToken: cancelToken,
      );

      return Right(unit);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}
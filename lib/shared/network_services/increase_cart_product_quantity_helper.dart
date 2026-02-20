import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import 'firebase_helpers.dart';

class IncreaseCartProductQuantityHelper with ToFirestoreValueMixin{
  final Dio dio;
  const IncreaseCartProductQuantityHelper({required this.dio});


  Future<Either<Failure,Unit>> increaseCartProductQuantity({
    required String accessToken,
    required String cartId,
    required String userId,
    required int totalQuantity,
    required CancelToken cancelToken,
  })async{

    final Map<String,dynamic> data = {
      "fields": {
        CartItem.itemQuantityEndPoint: firestoreValue(totalQuantity)
      }
    };

    try{
      await dio.patch(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
            .projectId}/databases/(default)/documents/${ServerEndPoints
            .usersCollection}/$userId/${ServerEndPoints
            .cartCollection}/$cartId",
        data: data,
        options: Options(
            headers: {
              "Content-Type": "application/json",
              "Authorization" : 'Bearer $accessToken',
            }
        ),
        queryParameters: {
          "updateMask.fieldPaths" : CartItem.itemQuantityEndPoint
        },
        cancelToken: cancelToken,
      );

      return Right(unit);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
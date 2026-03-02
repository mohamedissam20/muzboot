import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class RemoveItemFromCartHelper{
  final Dio dio;
  RemoveItemFromCartHelper({required this.dio});

  Future<Either<Failure,Unit>> removeItemFromCart({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  })async{

    try{
      await dio.delete(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$itemId",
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
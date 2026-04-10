import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import '../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';

class UnlikeHelper {
  final Dio dio;
  UnlikeHelper({required this.dio});

  Future<Either<Failure, Unit>> unlike({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    String itemId = '';

    if (item is ProductEntity) {
      itemId = item.productId!;
    } else if (item is OfferEntity) {
      itemId = item.offerId!;
    }

    try {
      await dio.delete(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

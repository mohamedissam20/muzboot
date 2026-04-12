import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

import '../../features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';

class UnlikeHelper {
  final Dio dio;
  UnlikeHelper({required this.dio});

  Future<Either<Failure, Unit>> unlike({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    String itemId = '';

    if (item is ProductWithRealValues) {
      itemId = item.productEntity.productId!;
    } else if (item is OfferWithRealProductsValues) {
      itemId = item.offerId;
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

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import '../../../../shared/app_constants.dart';
import '../../features/item/data/models/offers_models/offer_model.dart';
import '../../features/item/data/models/product_models/product_model.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';

class LikeHelper with ToFirestoreValueMixin {
  final Dio dio;
  LikeHelper({required this.dio});

  Future<Either<Failure, Unit>> like({
    required String accessToken,
    required String userId,
    required RealValuesAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    Map<String, dynamic> data = {};
    String itemId = '';

    if (item is ProductWithRealValues) {
      itemId = item.productEntity.productId!;
      data = {
        "fields": {
          ProductModel.productPartitionEndPoint: firestoreValue(
            item.productEntity.productPartition,
          ),
          ProductModel.productBrandEndPoint: firestoreValue(item.productEntity.productBrand),
          ProductModel.productIdEndPoint: firestoreValue(item.productEntity.productId),
          ProductModel.productCategoryEndPoint: firestoreValue(
            item.productEntity.productCategory,
          ),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              firestoreValue(false),
        },
      };
    } else if (item is OfferWithRealProductsValues) {
      itemId = item.offerId;
      data = {
        "fields": {
          OfferModel.offerPartitionEndPoint: firestoreValue(
            item.offerPartition,
          ),
          OfferModel.offerBrandEndPoint: firestoreValue(item.offerBrand),
          OfferModel.offerIdEndPoint: firestoreValue(item.offerId),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              firestoreValue(true),
        },
      };
    }

    try {
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
        data: data,
        queryParameters: {"documentId": itemId},
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

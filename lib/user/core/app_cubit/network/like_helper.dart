import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../shared/app_constants.dart';
import '../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../shared/shared_entities_and_models/item/product/product_model.dart';
import '../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';

class LikeHelper with ToFirestoreValueMixin {
  final Dio dio;
  LikeHelper({required this.dio});

  Future<Either<Failure, Unit>> like({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  }) async {
    Map<String, dynamic> data = {};
    String itemId = '';

    if (item is ProductEntity) {
      itemId = item.productId!;
      data = {
        "fields": {
          ProductModel.productPartitionEndPoint: firestoreValue(
            item.productPartition,
          ),
          ProductModel.productBrandEndPoint: firestoreValue(item.productBrand),
          ProductModel.productIdEndPoint: firestoreValue(item.productId),
          ProductModel.productCategoryEndPoint: firestoreValue(
            item.productCategory,
          ),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              firestoreValue(false),
        },
      };
    } else if (item is OfferEntity) {
      itemId = item.offerId!;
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
      print(e);
      return Left(FailureMapper.fromException(e));
    }
  }
}

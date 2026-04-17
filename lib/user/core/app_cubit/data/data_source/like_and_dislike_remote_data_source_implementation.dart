import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../../../../shared/failures/failure_mapper.dart';

class LikeAndDislikeRemoteDataSourceImplementation
    implements LikeAndDislikeRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const LikeAndDislikeRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Unit> like({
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
          ProductModel.productPartitionEndPoint: dioHelper.firestoreValue(
            item.productEntity.productPartition,
          ),
          ProductModel.productBrandEndPoint: dioHelper.firestoreValue(
            item.productEntity.productBrand,
          ),
          ProductModel.productIdEndPoint: dioHelper.firestoreValue(
            item.productEntity.productId,
          ),
          ProductModel.productCategoryEndPoint: dioHelper.firestoreValue(
            item.productEntity.productCategory,
          ),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              dioHelper.firestoreValue(false),
        },
      };
    } else if (item is OfferWithRealProductsValues) {
      itemId = item.offerId;
      data = {
        "fields": {
          OfferModel.offerPartitionEndPoint: dioHelper.firestoreValue(
            item.offerPartition,
          ),
          OfferModel.offerBrandEndPoint: dioHelper.firestoreValue(
            item.offerBrand,
          ),
          OfferModel.offerIdEndPoint: dioHelper.firestoreValue(item.offerId),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              dioHelper.firestoreValue(true),
        },
      };
    }

    final result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
      data: data,
      queryParameters: {"documentId": itemId},
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> unlike({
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

    final result = await dioHelper.delete(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}

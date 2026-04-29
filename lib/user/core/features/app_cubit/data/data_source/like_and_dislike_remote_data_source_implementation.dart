import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../../../failures/failure_mapper.dart';

class LikeAndDislikeRemoteDataSourceImplementation
    implements LikeAndDislikeRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const LikeAndDislikeRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError,Unit>> like({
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
          ProductModel.productPartitionEndPoint: FirestoreMapper.firestoreValue(
            item.productEntity.productPartition,
          ),
          ProductModel.productBrandEndPoint: FirestoreMapper.firestoreValue(
            item.productEntity.productBrand,
          ),
          ProductModel.productIdEndPoint: FirestoreMapper.firestoreValue(
            item.productEntity.productId,
          ),
          ProductModel.productCategoryEndPoint: FirestoreMapper.firestoreValue(
            item.productEntity.productCategory,
          ),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              FirestoreMapper.firestoreValue(false),
        },
      };
    } else if (item is OfferWithRealProductsValues) {
      itemId = item.offerId;
      data = {
        "fields": {
          OfferModel.offerPartitionEndPoint: FirestoreMapper.firestoreValue(
            item.offerPartition,
          ),
          OfferModel.offerBrandEndPoint: FirestoreMapper.firestoreValue(
            item.offerBrand,
          ),
          OfferModel.offerIdEndPoint: FirestoreMapper.firestoreValue(
            item.offerId,
          ),
          AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
              FirestoreMapper.firestoreValue(true),
        },
      };
    }

    final result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
      data: data,
      queryParameters: {"documentId": itemId},
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => Left(FailureMapper.fromObject(failure)),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<AppError,Unit>> unlike({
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

    final result = await dioHelper.deleteAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => Left( FailureMapper.fromObject(failure)),
      (_) => Right(unit),
    );
  }
}
